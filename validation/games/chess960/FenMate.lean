import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `fen_mate.pgn`
    (sha256 d76e30faeec272e5e57bd13f80d5a2aa24c52f84743bf44580b7236bb1298933), python-chess 1.11.2 :
    Chess960 depuis une FEN, 1 demi-coups. Vérifié par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck Chess960 Fen960Check

def fenMate960 : List Move := [
  .ordinary (5,7) (2,4) none]

theorem fenMate960_names : fenMate960.map moveName =
    ["h3e6"] := by decide +kernel

/-- Depuis la position FEN Chess960 (non prouvée atteignable). -/
theorem fenMate960_mate : ∃ i j, fen960Input "1Q1b2k1/1p4Pb/p1pp4/4p2p/1P1P3P/2B1N2B/2PQ1P2/N1K3R1 w - - 1 26" = some i ∧ GameCheck.play i fenMate960 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ fenMate960 (by decide +kernel)

#print axioms fenMate960_mate
#print axioms fenMate960_names
