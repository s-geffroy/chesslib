import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `en_passant.pgn`
    (sha256 6feae97ffaa3a62f38e8ed6ae6da5b66f4b80e45e346d492059cec6f9db67ac9), python-chess 1.11.2 :
    2 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck FenCheck

def enPassant : List Move := [
  .enPassant (3,4) (2,3),
  .ordinary (0,4) (1,3) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem enPassant_names : enPassant.map moveName =
    ["e5d6", "e8d7"] := by decide +kernel

/-- Depuis la position FEN (non prouvée atteignable), coups légaux. -/
theorem enPassant_legal : ∃ i j, fenInput "4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1" = some i ∧ GameCheck.play i enPassant = some j ∧
    Reachable i.state j.state :=
  fen_legal _ enPassant (by decide +kernel)

#print axioms enPassant_legal
#print axioms enPassant_names
