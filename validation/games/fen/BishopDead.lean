import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `bishop_dead.pgn`
    (sha256 4761ddcc33c0dc224bda250b184fdd779c2e133709f1b3fb169d5fd71a72d9b1), python-chess 1.11.2 :
    1 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck FenCheck

def bishopDead : List Move := [
  .ordinary (7,4) (6,4) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem bishopDead_names : bishopDead.map moveName =
    ["e1e2"] := by decide +kernel

/-- Depuis la position FEN (non prouvée atteignable), coups légaux, terminée par une position morte. -/
theorem bishopDead_dead : ∃ i j, fenInput "4k3/8/8/8/8/8/4r3/4K1B1 w - - 0 1" = some i ∧ GameCheck.play i bishopDead = some j ∧
    Reachable i.state j.state ∧ DeadPosition j.state :=
  fen_dead _ bishopDead (by decide +kernel)

#print axioms bishopDead_dead
#print axioms bishopDead_names
