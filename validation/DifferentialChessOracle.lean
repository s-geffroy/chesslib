import Chesslib.MechanicsQualified
open Chesslib.Vendor.Chess

/-! Test différentiel nouveau (hors corpus RC1.1) : coups légaux calculés par
l'énumération démontrée `TransitionProofs.legalMoves` (variante orthodoxe), pour
des positions de référence, à comparer à la sortie de `chess-oracle --fen …`
(python-chess). Les roques sont traduits en notation UCI (e1g1, e1c1, e8g8, e8c8).
La conversion FEN → `Input` reprend celle de `ReplayRepetition.lean`. -/
open Lean
open Chesslib Chesslib.Article3 Chesslib.Oracle Chesslib.OracleMoves
open Chesslib.TransitionProofs

def kindOf : Char → Option Kind
  | 'p' => some .pawn | 'n' => some .knight | 'b' => some .bishop
  | 'r' => some .rook | 'q' => some .queen | 'k' => some .king | _ => none

def fin8 (n : Nat) : Except String (Fin 8) :=
  if h : n < 8 then pure ⟨n, h⟩ else throw s!"coordonnée {n}"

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

def rightsOf (field : String) : Color → Wing → Bool := fun c w =>
  field.toList.any fun ch =>
    (if ch.isUpper then Side.white else Side.black) == c &&
      ((ch.toLower == 'k' && w == .short) || (ch.toLower == 'q' && w == .long))

def prevOf (ep : String) (white : Bool) : Except String (Option DoubleAdvance) := do
  if ep == "-" then return none
  let cs := ep.toList
  let file := cs[0]!.toNat - 'a'.toNat
  let rank := cs[1]!.toNat - '1'.toNat
  if white then return some ⟨.black, ← sqOf (rank + 1) file, ← sqOf (rank - 1) file⟩
  else return some ⟨.white, ← sqOf (rank - 1) file, ← sqOf (rank + 1) file⟩

def mkInput (fen : String) : Except String Input := do
  let f := fen.splitOn " "
  let white := f[1]! == "w"
  return ⟨ofPieces (← parsePlacement f[0]!), if white then .white else .black, rightsOf f[2]!,
    ← prevOf f[3]! white, fun _ => ⟨4,0,7⟩, false⟩

def uci (white : Bool) (m : Move) : String :=
  match m with
  | .castle .short => if white then "e1g1" else "e8g8"
  | .castle .long => if white then "e1c1" else "e8c8"
  | m => moveName m

def fens : List String := [
  "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1",
  "8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1",
  "r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1",
  "rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8",
  "8/8/8/K2pP2r/8/8/8/7k w - d6 0 1",
  "7k/5Q2/6K1/8/8/8/8/8 b - - 0 1",
  "rnbqkbnr/ppp1pppp/8/8/3pP3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 3"]

def main : IO Unit := do
  for fen in fens do
    let i ← IO.ofExcept (mkInput fen)
    let white := (fen.splitOn " ")[1]! == "w"
    let ms := ((legalMoves i).map (uci white)).toArray.qsort (· < ·)
    IO.println s!"FEN {fen}\nLEAN count={ms.size} moves={" ".intercalate ms.toList}"

set_option maxHeartbeats 0 in
#eval main
