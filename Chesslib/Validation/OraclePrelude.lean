import Chesslib.Mechanics
namespace Chesslib.Oracle
open Chesslib Chesslib.Article3 Chesslib.Article2
-- Instances de décidabilité partagées (C1) : `Chesslib.Mechanics.Instances`.
open Chesslib.Instances


def allSquares : List Square := (List.finRange 8).flatMap fun r => (List.finRange 8).map fun c => (r,c)
def ofPieces (ps : List (Square × PieceView)) : Material := fun s => (ps.find? (fun x => x.1 == s)).map Prod.snd
def controlTargets (b : Material) (s : Square) : List Square := match b s with
  | none => []
  | some p => allSquares.filter fun t => decide (Control b p s t)
def squareIndex (s : Square) : Nat := (7-s.1.val)*8+s.2.val
def mask (ss : List Square) : Nat := ss.foldl (fun a t => a + 2 ^ squareIndex t) 0
def kindChar : Kind → Char
  | .pawn => 'p' | .knight => 'n' | .bishop => 'b' | .rook => 'r' | .queen => 'q' | .king => 'k'
-- Port Lean 4.35.0 : `String.mk` (déprécié) remplacé par `String.ofList`, même valeur.
def ranks : List String := Chesslib.Chess960.enumeratedRanks.map (fun l => String.ofList (l.map kindChar))
end Chesslib.Oracle
