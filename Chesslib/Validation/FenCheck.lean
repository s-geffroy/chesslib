import Chesslib.Validation.GameSegments
open Chesslib.Vendor.Chess

/-!
# Positions FEN (2026-12-05)

`parseFEN` lit une chaîne FEN (Forsyth–Edwards Notation, six champs : disposition,
trait, droits de roque, case de prise en passant, compteur de demi-coups, numéro de
coup) et produit un instantané `Snap` (variante orthodoxe). La chaîne figure telle
quelle dans les énoncés : la position n'est pas fournie par un outil externe.

Sens retenu des champs (modèle Chesslib) :
* droits de roque `KQkq` : jetons historiques `rights` (une absence de roi ou de tour
  sur sa case est traitée par la relation de coup, pas par l'analyseur) ;
* case de prise en passant `e3` / `e6` : dernier double pas (`previousDouble`) du camp
  qui ne joue pas ; la rangée doit correspondre au trait.

Deux usages :
* (a) relatif à la FEN : depuis cette position, coups légaux, mat, pat, position morte,
  coup illégal, possibilité de mat (`fen_*`). La FEN n'est pas prouvée atteignable ;
* (b) partie justificative : une partie depuis la position initiale, prouvée sous
  `GameHistory`, atteint une position équivalente au sens de la répétition (9.2.3)
  à la FEN, avec le même compteur de demi-coups (`segments_reach`).

`toFEN` réécrit un instantané ; l'aller-retour est vérifié sur des exemples et les
interprétations sont comparées à python-chess (`validation/games/fen_check.py`).
-/
namespace Chesslib.FenCheck
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open GameSegments Oracle RepetitionProofs

/-! ## Lecture -/

def pieceOfChar : Char → Option PieceView
  | 'P' => some ⟨.white, .pawn⟩ | 'N' => some ⟨.white, .knight⟩ | 'B' => some ⟨.white, .bishop⟩
  | 'R' => some ⟨.white, .rook⟩ | 'Q' => some ⟨.white, .queen⟩ | 'K' => some ⟨.white, .king⟩
  | 'p' => some ⟨.black, .pawn⟩ | 'n' => some ⟨.black, .knight⟩ | 'b' => some ⟨.black, .bishop⟩
  | 'r' => some ⟨.black, .rook⟩ | 'q' => some ⟨.black, .queen⟩ | 'k' => some ⟨.black, .king⟩
  | _ => none

def digitVal (c : Char) : Option Nat :=
  if '0' ≤ c ∧ c ≤ '9' then some (c.toNat - '0'.toNat) else none

/-- Découpe une liste de caractères selon un séparateur. -/
def splitOnChar (sep : Char) : List Char → List (List Char)
  | [] => [[]]
  | c :: cs =>
    let r := splitOnChar sep cs
    if c = sep then [] :: r else (c :: r.headD []) :: r.tail

/-- Une rangée FEN (cases de la colonne a à h) ; deux chiffres consécutifs sont refusés
(`afterDigit`), comme le prévoit la notation. -/
def parseRank (afterDigit : Bool) : List Char → Option (List (Option PieceView))
  | [] => some []
  | c :: cs =>
    match digitVal c with
    | some n =>
      if !afterDigit ∧ 1 ≤ n ∧ n ≤ 8 then (parseRank true cs).map (List.replicate n none ++ ·)
      else none
    | none => (pieceOfChar c).bind fun p => (parseRank false cs).map (some p :: ·)

/-- Disposition : huit rangées de huit cases, de la 8e à la 1re (ordre de `allSquares`). -/
def parsePlacement (cs : List Char) : Option (List (Option PieceView)) :=
  let ranks := splitOnChar '/' cs
  if ranks.length = 8 then
    (ranks.mapM (parseRank false)).bind fun rs =>
      if rs.all (·.length = 8) then some rs.flatten else none
  else none

def parseNat (cs : List Char) : Option Nat :=
  if cs = [] then none
  else cs.foldlM (fun acc c => (digitVal c).map (acc * 10 + ·)) 0

def parseTurn : List Char → Option Color
  | ['w'] => some .white
  | ['b'] => some .black
  | _ => none

/-- Droits de roque : `-` ou une partie de `KQkq` (chaque lettre au plus une fois). -/
def parseCastling (cs : List Char) : Option (Bool × Bool × Bool × Bool) :=
  if cs = ['-'] then some (false, false, false, false)
  else if cs ≠ [] ∧ cs.all (fun c => c ∈ ['K', 'Q', 'k', 'q']) ∧ cs.Nodup then
    some (cs.contains 'K', cs.contains 'Q', cs.contains 'k', cs.contains 'q')
  else none

/-- Case de prise en passant → dernier double pas du camp qui ne joue pas. -/
def parseEP (turn : Color) : List Char → Option (Option DoubleAdvance)
  | ['-'] => some none
  | [f, r] =>
    let col := f.toNat - 'a'.toNat
    if 'a' ≤ f ∧ f ≤ 'h' then
      match turn, r with
      | .black, '3' => (fromRaw (6, col)).bind fun s => (fromRaw (4, col)).map fun t => some ⟨.white, s, t⟩
      | .white, '6' => (fromRaw (1, col)).bind fun s => (fromRaw (3, col)).map fun t => some ⟨.black, s, t⟩
      | _, _ => none
    else none
  | _ => none

/-- Lecture d'une FEN : instantané, compteur de demi-coups, numéro de coup. -/
def parseFEN (fen : String) : Option (Snap × Nat × Nat) :=
  match splitOnChar ' ' fen.toList with
  | [pl, tu, ca, ep, hm, fm] =>
    (parsePlacement pl).bind fun cells =>
    (parseTurn tu).bind fun turn =>
    (parseCastling ca).bind fun (ws, wl, bs, bl) =>
    (parseEP turn ep).bind fun prev =>
    (parseNat hm).bind fun half =>
    (parseNat fm).bind fun full =>
    if 1 ≤ full then
      some (⟨ofDigits13 (cells.map code), turn, ws, wl, bs, bl, prev⟩, half, full)
    else none
  | _ => none

/-- Position décrite par une FEN, comme entrée de l'adaptateur calculable. -/
def fenInput (fen : String) : Option Input := (parseFEN fen).map (·.1.toInput)

/-- Compteur de demi-coups d'une FEN. -/
def fenHalf (fen : String) : Option Nat := (parseFEN fen).map (·.2.1)

/-! ## Écriture (aller-retour) -/

def charOfPiece : Option PieceView → Char
  | some ⟨.white, .pawn⟩ => 'P' | some ⟨.white, .knight⟩ => 'N' | some ⟨.white, .bishop⟩ => 'B'
  | some ⟨.white, .rook⟩ => 'R' | some ⟨.white, .queen⟩ => 'Q' | some ⟨.white, .king⟩ => 'K'
  | some ⟨.black, .pawn⟩ => 'p' | some ⟨.black, .knight⟩ => 'n' | some ⟨.black, .bishop⟩ => 'b'
  | some ⟨.black, .rook⟩ => 'r' | some ⟨.black, .queen⟩ => 'q' | some ⟨.black, .king⟩ => 'k'
  | none => '1'

def rankText : Nat → List (Option PieceView) → List Char
  | n, [] => if n = 0 then [] else [Char.ofNat (48 + n)]
  | n, none :: cs => rankText (n + 1) cs
  | n, some p :: cs => (if n = 0 then [] else [Char.ofNat (48 + n)]) ++ charOfPiece (some p) :: rankText 0 cs

def natText (n : Nat) : List Char := (toString n).toList

def toFEN (s : Snap) (half full : Nat) : String :=
  let b := decodeBoard s.code
  let ranks := (List.range 8).map fun r => rankText 0 ((List.range 8).map fun c =>
    (fromRaw (r, c)).bind b)
  let castle := (if s.ws then ['K'] else []) ++ (if s.wl then ['Q'] else []) ++
    (if s.bs then ['k'] else []) ++ (if s.bl then ['q'] else [])
  let ep := match s.prev with
    | none => ['-']
    | some d => [Char.ofNat (97 + d.toSquare.2.val), if d.color = .white then '3' else '6']
  String.ofList ((List.intercalate ['/'] ranks) ++ [' ', if s.turn = .white then 'w' else 'b', ' '] ++
    (if castle = [] then ['-'] else castle) ++ [' '] ++ ep ++ [' '] ++ natText half ++ [' '] ++ natText full)

/-! ## (a) Énoncés relatifs à une FEN -/

theorem fenInput_variant {fen : String} {i : Input} (h : fenInput fen = some i) : i.variant = false := by
  unfold fenInput at h
  cases hp : parseFEN fen with
  | none => simp [hp] at h
  | some x => simp only [hp, Option.map_some, Option.some.injEq] at h; subst h; rfl

private theorem fen_play {fen : String} {ms : List Move} {P : Input → Bool}
    (h : (fenInput fen).any (fun i => (play i ms).any P) = true) :
    ∃ i j, fenInput fen = some i ∧ play i ms = some j ∧ Reachable i.state j.state ∧
      j.variant = false ∧ P j = true := by
  cases hf : fenInput fen with
  | none => simp [hf] at h
  | some i =>
    simp only [hf, Option.any_some] at h
    cases hp : play i ms with
    | none => simp [hp] at h
    | some j =>
      simp only [hp, Option.any_some] at h
      obtain ⟨hr, hv⟩ := play_sound ms i j (fenInput_variant hf) hp
      exact ⟨i, j, rfl, hp, hr, hv, h⟩

/-- Depuis la position FEN, les coups `ms` sont légaux. -/
theorem fen_legal (fen : String) (ms : List Move)
    (h : (fenInput fen).any (fun i => (play i ms).isSome) = true) :
    ∃ i j, fenInput fen = some i ∧ play i ms = some j ∧ Reachable i.state j.state := by
  cases hf : fenInput fen with
  | none => simp [hf] at h
  | some i =>
    simp only [hf, Option.any_some] at h
    cases hp : play i ms with
    | none => simp [hp] at h
    | some j => exact ⟨i, j, rfl, hp, (play_sound ms i j (fenInput_variant hf) hp).1⟩

theorem fen_mate (fen : String) (ms : List Move)
    (h : (fenInput fen).any (fun i => (play i ms).any mateBool) = true) :
    ∃ i j, fenInput fen = some i ∧ play i ms = some j ∧ Reachable i.state j.state ∧
      Checkmate j.state := by
  obtain ⟨i, j, hi, hj, hr, hv, hm⟩ := fen_play h
  exact ⟨i, j, hi, hj, hr, mateBool_sound j hv hm⟩

theorem fen_stalemate (fen : String) (ms : List Move)
    (h : (fenInput fen).any (fun i => (play i ms).any stalemateBool) = true) :
    ∃ i j, fenInput fen = some i ∧ play i ms = some j ∧ Reachable i.state j.state ∧
      Stalemate j.state := by
  obtain ⟨i, j, hi, hj, hr, hv, hm⟩ := fen_play h
  exact ⟨i, j, hi, hj, hr, stalemateBool_sound j hv hm⟩

theorem fen_dead (fen : String) (ms : List Move)
    (h : (fenInput fen).any (fun i => (play i ms).any deadBool) = true) :
    ∃ i j, fenInput fen = some i ∧ play i ms = some j ∧ Reachable i.state j.state ∧
      DeadPosition j.state := by
  obtain ⟨i, j, hi, hj, hr, -, hd⟩ := fen_play h
  exact ⟨i, j, hi, hj, hr, dead_final j hd⟩

/-- Possibilité de mat depuis la FEN, certifiée par une ligne (FIDE 5.2.2 a contrario). -/
theorem fen_matePossible (fen : String) (line : List Move)
    (h : (fenInput fen).any (fun i => (play i line).any mateBool) = true) :
    ∃ i, fenInput fen = some i ∧ ∃ c, Article5.MatePossible c i.state := by
  obtain ⟨i, j, hi, -, hr, hv, hm⟩ := fen_play h
  exact ⟨i, hi, other j.state.turn, j.state, hr, mateBool_sound j hv hm, rfl⟩

/-- Coup illégal après `pre` joué depuis la FEN. -/
theorem fen_illegal (fen : String) (pre : List Move) (m : Move)
    (h : (fenInput fen).any (fun i => (play i pre).any fun j => (step j m).isNone) = true) :
    ∃ i j, fenInput fen = some i ∧ play i pre = some j ∧ Reachable i.state j.state ∧
      ¬ LegalMove j.state m := by
  obtain ⟨i, j, hi, hj, hr, hv, hn⟩ := fen_play h
  exact ⟨i, j, hi, hj, hr, step_none hv (Option.isNone_iff_eq_none.mp hn)⟩

/-! ## (b) Partie justificative -/

/-- La position finale de l'historique est équivalente (répétition) à la FEN, avec le
même compteur de demi-coups. -/
def reachBool (fen : String) (f : Hist) : Bool :=
  match parseFEN fen with
  | some (s, half, _) =>
    decide (baseKey f.cur = baseKey s.toInput) && epEq f.cur s.toInput && decide (f.quiet = half)
  | none => false

theorem reach_sound (fen : String) (f : Hist) (hi : GameHistoryCheck.Inv f) (h : reachBool fen f = true) :
    ∃ i, fenInput fen = some i ∧ RepetitionEquivalent f.cur.state i.state ∧ fenHalf fen = some f.quiet := by
  unfold reachBool at h
  cases hp : parseFEN fen with
  | none => simp [hp] at h
  | some x =>
    obtain ⟨s, half, full⟩ := x
    simp only [hp, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨hb, he⟩, hq⟩ := h
    refine ⟨s.toInput, by simp [fenInput, hp], ?_, by simp [fenHalf, hp, hq]⟩
    have hk : orthodoxKey f.cur = orthodoxKey s.toInput := by
      have := (epEq_iff _ _).mp he
      simp only [baseKey, Prod.mk.injEq] at hb
      simp only [orthodoxKey, Prod.mk.injEq]
      exact ⟨hb.1, hb.2.1, hb.2.2, this⟩
    exact (orthodoxKey_iff _ _ hi.2.1 rfl).mp hk

/-- Partie justificative (découpée) : historique `GameHistory` depuis la position
initiale, atteignant une position équivalente à la FEN (même compteur). -/
theorem segments_reach (fen : String) (segs : List Seg) (wit : List Move)
    (hs : SegsOK initPast 0 segs) (hw : WitnessOK segs wit) (hp : reachBool fen (Final segs) = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      ∃ i, fenInput fen = some i ∧ RepetitionEquivalent f.cur.state i.state ∧ fenHalf fen = some f.quiet :=
  game_history_segments (reachBool fen) _ (fun f hi h => reach_sound fen f hi h) segs wit hs hw hp

/-! ## Contrôles de non-vacuité -/

/-- La FEN de la position initiale décrit exactement la position initiale du modèle. -/
example : fenInput "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" = some startInput := by
  have h : parseFEN "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" =
      some (snap startInput, 0, 1) := by decide +kernel
  simp only [fenInput, h, Option.map_some, toInput_snap startInput rfl rfl]

example : (parseFEN "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1").map
    (fun (s, h, f) => toFEN s h f) =
    some "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1" := by decide +kernel

end Chesslib.FenCheck
