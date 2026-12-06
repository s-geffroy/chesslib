import Chesslib.MechanicsQualified

/-! Rejeu de l'oracle des répétitions RC1.1 (v0.14) sous Lean 4.35.0.

Les fichiers Lean générés par `oracle_repetition.py` n'ont pas été archivés et
Python n'est pas exécutable dans cet environnement. Ce harnais lit le corpus figé
`repetition_corpus.json` (FEN, origines et comptes attendus calculés par
python-chess 1.11.2), reconstruit chaque `Input` selon la fonction `lean_input`
du script d'origine (pièces, trait, quatre bits de droits, dernier double pas
déduit de la case en passant de la FEN, origines, drapeau de variante), applique
les compteurs démontrés `countOrthodox` / `count960` comme le script (`scan`), puis
compare (1) aux comptes attendus du corpus et (2) aux lignes de `repetition_raw.txt`. -/
open Lean
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves
open Chesslib.Chess960 Chesslib.RepetitionProofs

def rc11 : System.FilePath := "import_RC1.1/Chesslib_Mechanics_Challenge_RC1/validation"

/-- Identique à l'en-tête généré par `oracle_repetition.py`. -/
def scan (count : List Input → Input → Nat) (past : List Input) : List Input → List Nat
  | [] => []
  | i::is => let p := i::past; count p i :: scan count p is

def kindOf : Char → Option Kind
  | 'p' => some .pawn | 'n' => some .knight | 'b' => some .bishop
  | 'r' => some .rook | 'q' => some .queen | 'k' => some .king | _ => none

def fin8 (n : Nat) : Except String (Fin 8) :=
  if h : n < 8 then pure ⟨n, h⟩ else throw s!"coordonnée {n}"

/-- `sq` du script : rangée FEN `rank` (0 = rangée 1) et colonne `file`. -/
def sqOf (rank file : Nat) : Except String Square := do
  return (← fin8 (7 - rank), ← fin8 file)

def parsePlacement (s : String) : Except String (List (Square × PieceView)) := do
  let rows := s.splitOn "/"
  unless rows.length == 8 do throw s!"placement {s}"
  let mut out : List (Square × PieceView) := []
  for r in [0:8] do
    let mut c := 0
    for ch in (rows[r]!).toList do
      if ch.isDigit then c := c + (ch.toNat - '0'.toNat)
      else
        let some k := kindOf ch.toLower | throw s!"pièce {ch}"
        out := out ++ [((← fin8 r, ← fin8 c), ⟨if ch.isUpper then .white else .black, k⟩)]
        c := c + 1
  return out

def kingFile (ps : List (Square × PieceView)) (c : Color) : Nat :=
  match ps.find? (fun x => x.2 == ⟨c, .king⟩) with
  | some (s, _) => s.2.val
  | none => 0

/-- Bits `has_kingside/queenside_castling_rights` : notation KQkq ou Shredder. -/
def rightsOf (field : String) (ps : List (Square × PieceView)) : Color → Wing → Bool := fun c w =>
  field.toList.any fun ch =>
    let isWhite := ch.isUpper
    let col : Color := if isWhite then .white else .black
    if col != c then false else
    match ch.toLower with
    | 'k' => w == .short
    | 'q' => w == .long
    | l => if 'a' ≤ l ∧ l ≤ 'h' then
        let f := l.toNat - 'a'.toNat
        if f > kingFile ps c then w == .short else w == .long
      else false

/-- `prev` du script : double pas adverse reconstruit autour de la case en passant. -/
def prevOf (ep : String) (white : Bool) : Except String (Option DoubleAdvance) := do
  if ep == "-" then return none
  let cs := ep.toList
  let file := cs[0]!.toNat - 'a'.toNat
  let rank := cs[1]!.toNat - '1'.toNat
  if white then return some ⟨.black, ← sqOf (rank + 1) file, ← sqOf (rank - 1) file⟩
  else return some ⟨.white, ← sqOf (rank - 1) file, ← sqOf (rank + 1) file⟩

def originOf (j : Json) (key : String) : Except String Origin := do
  let a ← j.getObjValAs? (Array Nat) key
  return ⟨← fin8 a[0]!, ← fin8 a[1]!, ← fin8 a[2]!⟩

def mkInput (fen : String) (o : Json) (variant : Bool) : Except String Input := do
  let fields := fen.splitOn " "
  let ps ← parsePlacement fields[0]!
  let white := fields[1]! == "w"
  let ow ← originOf o "true"
  let ob ← originOf o "false"
  return ⟨ofPieces ps, if white then .white else .black, rightsOf fields[2]! ps,
    ← prevOf fields[3]! white, (fun c => match c with | .white => ow | .black => ob), variant⟩

def runAll : IO Unit := do
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile (rc11 / "repetition_corpus.json")))
  let cases ← IO.ofExcept j.getArr?
  let raw := ((← IO.FS.readFile (rc11 / "repetition_raw.txt")).splitOn "\n").map (·.trimAscii.toString)
  let mut okExp := 0
  let mut okRaw := 0
  let mut positions := 0
  let mut bad : Array String := #[]
  for i in [0:cases.size] do
    let t := cases[i]!
    let name ← IO.ofExcept (t.getObjValAs? String "name")
    let v ← IO.ofExcept (t.getObjValAs? Bool "chess960")
    let fens ← IO.ofExcept (t.getObjValAs? (Array String) "fen")
    let origins ← IO.ofExcept (t.getObjValAs? (Array Json) "origins")
    let expected ← IO.ofExcept (t.getObjValAs? (Array Nat) "expected")
    let inputs ← IO.ofExcept ((fens.zip origins).toList.mapM fun (f, o) => mkInput f o v)
    let got := scan (if v then count960 else countOrthodox) [] inputs
    positions := positions + got.length
    if got == expected.toList then okExp := okExp + 1 else bad := bad.push s!"{name} expected={expected} got={got}"
    if raw.contains s!"TRACE {i} {got}" then okRaw := okRaw + 1
  IO.println s!"REPLAY repetition traces={cases.size} positions={positions} match_expected={okExp} match_raw={okRaw} divergences={bad.size}"
  for b in bad.toList.take 5 do IO.println b

set_option maxHeartbeats 0 in
#eval runAll
