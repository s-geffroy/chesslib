import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `queen_stalemate.pgn`
    (sha256 830aa04b51569fca544732302867af9113cd3046e19bfa6b145c919e8de7757b), python-chess 1.11.2 :
    1 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck FenCheck

def queenStalemate : List Move := [
  .ordinary (7,2) (1,2) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem queenStalemate_names : queenStalemate.map moveName =
    ["c1c7"] := by decide +kernel

/-- Depuis la position FEN (non prouvée atteignable), coups légaux, terminée par un pat. -/
theorem queenStalemate_stalemate : ∃ i j, fenInput "k7/8/1K6/8/8/8/8/2Q5 w - - 0 1" = some i ∧ GameCheck.play i queenStalemate = some j ∧
    Reachable i.state j.state ∧ Stalemate j.state :=
  fen_stalemate _ queenStalemate (by decide +kernel)

#print axioms queenStalemate_stalemate
#print axioms queenStalemate_names
