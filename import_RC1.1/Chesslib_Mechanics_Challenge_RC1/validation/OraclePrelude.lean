import Mechanics
namespace Chesslib.M00.Oracle
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.ArticleOneTwo
local instance (s t : Square) : Decidable (KnightGeometry s t) := by unfold KnightGeometry; infer_instance
local instance (s t : Square) : Decidable (RookGeometry s t) := by unfold RookGeometry; infer_instance
local instance (s t : Square) : Decidable (BishopGeometry s t) := by unfold BishopGeometry; infer_instance
local instance (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance
local instance (f : Int) (s t : Square) : Decidable (PawnControl f s t) := by unfold PawnControl; infer_instance
local instance (a x b : Int) : Decidable (Within a x b) := by unfold Within; infer_instance
local instance (s u t : Square) : Decidable (Between s u t) := by unfold Between; infer_instance
local instance (b : Material) (s t : Square) : Decidable (Clear b s t) := by unfold Clear; infer_instance
local instance (b : Material) (p : PieceView) (s t : Square) : Decidable (Control b p s t) := by
  unfold Control
  cases p.kind <;> infer_instance
local instance decSource (b : Material) (c : Color) (s t : Square) : Decidable (match b s with | none => False | some p => p.color = c ∧ Control b p s t) := by
  cases b s <;> infer_instance


def allSquares : List Square := (List.finRange 8).flatMap fun r => (List.finRange 8).map fun c => (r,c)
def ofPieces (ps : List (Square × PieceView)) : Material := fun s => (ps.find? (fun x => x.1 == s)).map Prod.snd
def controlTargets (b : Material) (s : Square) : List Square := match b s with
  | none => []
  | some p => allSquares.filter fun t => decide (Control b p s t)
def squareIndex (s : Square) : Nat := (7-s.1.val)*8+s.2.val
def mask (ss : List Square) : Nat := ss.foldl (fun a t => a + 2 ^ squareIndex t) 0
def kindChar : Kind → Char
  | .pawn => 'p' | .knight => 'n' | .bishop => 'b' | .rook => 'r' | .queen => 'q' | .king => 'k'
def ranks : List String := Chesslib.M00.Chess960.enumeratedRanks.map (fun l => String.mk (l.map kindChar))
end Chesslib.M00.Oracle
