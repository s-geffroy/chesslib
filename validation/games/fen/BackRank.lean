import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `back_rank.pgn`
    (sha256 c137556ce4c6983ad042654b4a75c498754fb810b8568e10aa5401ae83dad160), python-chess 1.11.2 :
    1 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck FenCheck

def backRank : List Move := [
  .ordinary (7,3) (0,3) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem backRank_names : backRank.map moveName =
    ["d1d8"] := by decide +kernel

/-- Depuis la position FEN (non prouvée atteignable), coups légaux, terminée par un mat. -/
theorem backRank_mate : ∃ i j, fenInput "6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1" = some i ∧ GameCheck.play i backRank = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ backRank (by decide +kernel)

#print axioms backRank_mate
#print axioms backRank_names
