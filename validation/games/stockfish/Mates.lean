import Chesslib.MechanicsQualified
/-! Généré par `validation/games/stockfish_mates.py` (Stockfish proposant, Lean vérifiant ; graine 20261205, profondeur 14). -/
open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck FenCheck ForcedMate

/-- Ligne de mat proposée par Stockfish (1 demi-coups) : f4g3 -/
def line0 : List Move := [.ordinary (4,5) (5,6) none]
theorem line0_mate : ∃ i j, fenInput "rnb1k1r1/ppp2ppp/4p3/P2N4/4nqP1/1P3P2/RBPPP2b/3QKBNR b Kq - 5 11" = some i ∧ GameCheck.play i line0 = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ _ (by decide +kernel)
theorem line0_possible : ∃ i, fenInput "rnb1k1r1/ppp2ppp/4p3/P2N4/4nqP1/1P3P2/RBPPP2b/3QKBNR b Kq - 5 11" = some i ∧ ∃ c, Article5.MatePossible c i.state :=
  fen_matePossible _ line0 (by decide +kernel)
#print axioms line0_mate
#print axioms line0_possible

/-- Stratégie de mat forcé en au plus 3 proposée par Stockfish. -/
def strat0 : Strat := .node (.ordinary (4,5) (5,6) none) []
theorem forced0 : ∃ i, fenInput "rnb1k1r1/ppp2ppp/4p3/P2N4/4nqP1/1P3P2/RBPPP2b/3QKBNR b Kq - 5 11" = some i ∧ ForcedMateIn i.turn 3 i.state :=
  fen_forcedMate _ 3 strat0 (by decide +kernel)
theorem forced0_side : (fenInput "rnb1k1r1/ppp2ppp/4p3/P2N4/4nqP1/1P3P2/RBPPP2b/3QKBNR b Kq - 5 11").map (·.turn) = some .black := by decide +kernel
#print axioms forced0

/-- Ligne de mat proposée par Stockfish (1 demi-coups) : b3c2 -/
def line1 : List Move := [.ordinary (5,1) (6,2) none]
theorem line1_mate : ∃ i j, fenInput "r3k3/8/pNp4b/5npp/P1p3b1/1q1p1nP1/2RN1P2/3K3R b q - 1 42" = some i ∧ GameCheck.play i line1 = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ _ (by decide +kernel)
theorem line1_possible : ∃ i, fenInput "r3k3/8/pNp4b/5npp/P1p3b1/1q1p1nP1/2RN1P2/3K3R b q - 1 42" = some i ∧ ∃ c, Article5.MatePossible c i.state :=
  fen_matePossible _ line1 (by decide +kernel)
#print axioms line1_mate
#print axioms line1_possible

/-- Stratégie de mat forcé en au plus 3 proposée par Stockfish. -/
def strat1 : Strat := .node (.ordinary (5,1) (6,2) none) []
theorem forced1 : ∃ i, fenInput "r3k3/8/pNp4b/5npp/P1p3b1/1q1p1nP1/2RN1P2/3K3R b q - 1 42" = some i ∧ ForcedMateIn i.turn 3 i.state :=
  fen_forcedMate _ 3 strat1 (by decide +kernel)
theorem forced1_side : (fenInput "r3k3/8/pNp4b/5npp/P1p3b1/1q1p1nP1/2RN1P2/3K3R b q - 1 42").map (·.turn) = some .black := by decide +kernel
#print axioms forced1

/-- Ligne de mat proposée par Stockfish (3 demi-coups) : e5e6 f5f4 g1h3 -/
def line2 : List Move := [.ordinary (3,4) (2,4) none, .ordinary (3,5) (4,5) none, .ordinary (7,6) (5,7) none]
theorem line2_mate : ∃ i j, fenInput "r1b1r3/p3ppbp/np4p1/3QPkPn/1P1P1B2/P7/R3BP1P/1N2K1NR w K - 1 19" = some i ∧ GameCheck.play i line2 = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ _ (by decide +kernel)
theorem line2_possible : ∃ i, fenInput "r1b1r3/p3ppbp/np4p1/3QPkPn/1P1P1B2/P7/R3BP1P/1N2K1NR w K - 1 19" = some i ∧ ∃ c, Article5.MatePossible c i.state :=
  fen_matePossible _ line2 (by decide +kernel)
#print axioms line2_mate
#print axioms line2_possible

/-- Stratégie de mat forcé en au plus 3 proposée par Stockfish. -/
def strat2 : Strat := .node (.ordinary (3,4) (2,4) none) [(.ordinary (3,5) (4,5) none, .node (.ordinary (7,6) (5,7) none) []), (.ordinary (1,6) (3,4) none, .node (.ordinary (3,3) (3,4) none) [])]
theorem forced2 : ∃ i, fenInput "r1b1r3/p3ppbp/np4p1/3QPkPn/1P1P1B2/P7/R3BP1P/1N2K1NR w K - 1 19" = some i ∧ ForcedMateIn i.turn 3 i.state :=
  fen_forcedMate _ 3 strat2 (by decide +kernel)
theorem forced2_side : (fenInput "r1b1r3/p3ppbp/np4p1/3QPkPn/1P1P1B2/P7/R3BP1P/1N2K1NR w K - 1 19").map (·.turn) = some .white := by decide +kernel
#print axioms forced2

/-- Ligne de mat proposée par Stockfish (3 demi-coups) : g5g2 e2e1 g2f2 -/
def line3 : List Move := [.ordinary (3,6) (6,6) none, .ordinary (6,4) (7,4) none, .ordinary (6,6) (6,5) none]
theorem line3_mate : ∃ i j, fenInput "1nb1k3/rp3n1p/p7/PNbppPq1/RPp2r2/3B4/2PPK1Pp/RNBQ4 b - - 2 24" = some i ∧ GameCheck.play i line3 = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ _ (by decide +kernel)
theorem line3_possible : ∃ i, fenInput "1nb1k3/rp3n1p/p7/PNbppPq1/RPp2r2/3B4/2PPK1Pp/RNBQ4 b - - 2 24" = some i ∧ ∃ c, Article5.MatePossible c i.state :=
  fen_matePossible _ line3 (by decide +kernel)
#print axioms line3_mate
#print axioms line3_possible

/-- Stratégie de mat forcé en au plus 3 proposée par Stockfish. -/
def strat3 : Strat := .node (.ordinary (3,6) (6,6) none) [(.ordinary (6,4) (7,4) none, .node (.ordinary (6,6) (6,5) none) [])]
theorem forced3 : ∃ i, fenInput "1nb1k3/rp3n1p/p7/PNbppPq1/RPp2r2/3B4/2PPK1Pp/RNBQ4 b - - 2 24" = some i ∧ ForcedMateIn i.turn 3 i.state :=
  fen_forcedMate _ 3 strat3 (by decide +kernel)
theorem forced3_side : (fenInput "1nb1k3/rp3n1p/p7/PNbppPq1/RPp2r2/3B4/2PPK1Pp/RNBQ4 b - - 2 24").map (·.turn) = some .black := by decide +kernel
#print axioms forced3

/-- Ligne de mat proposée par Stockfish (5 demi-coups) : a8d8 c5d5 d8d5 d2e1 h3h1 -/
def line4 : List Move := [.ordinary (0,0) (0,3) none, .ordinary (3,2) (3,3) none, .ordinary (0,3) (3,3) none, .ordinary (6,3) (7,4) none, .ordinary (5,7) (7,7) none]
theorem line4_mate : ∃ i j, fenInput "r4b2/pp4pk/1n6/2R4p/N6P/7r/RPPKPP2/n1BQ4 b - - 6 27" = some i ∧ GameCheck.play i line4 = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ _ (by decide +kernel)
theorem line4_possible : ∃ i, fenInput "r4b2/pp4pk/1n6/2R4p/N6P/7r/RPPKPP2/n1BQ4 b - - 6 27" = some i ∧ ∃ c, Article5.MatePossible c i.state :=
  fen_matePossible _ line4 (by decide +kernel)
#print axioms line4_mate
#print axioms line4_possible

/-- Stratégie de mat forcé en au plus 3 proposée par Stockfish. -/
def strat4 : Strat := .node (.ordinary (0,0) (0,3) none) [(.ordinary (3,2) (3,3) none, .node (.ordinary (0,3) (3,3) none) [(.ordinary (6,3) (7,4) none, .node (.ordinary (5,7) (7,7) none) [])]), (.ordinary (6,3) (7,4) none, .node (.ordinary (5,7) (7,7) none) [])]
theorem forced4 : ∃ i, fenInput "r4b2/pp4pk/1n6/2R4p/N6P/7r/RPPKPP2/n1BQ4 b - - 6 27" = some i ∧ ForcedMateIn i.turn 3 i.state :=
  fen_forcedMate _ 3 strat4 (by decide +kernel)
theorem forced4_side : (fenInput "r4b2/pp4pk/1n6/2R4p/N6P/7r/RPPKPP2/n1BQ4 b - - 6 27").map (·.turn) = some .black := by decide +kernel
#print axioms forced4

/-- Ligne de mat proposée par Stockfish (5 demi-coups) : h1h7 d7e8 a6c7 e8f8 c1h6 -/
def line5 : List Move := [.ordinary (7,7) (1,7) none, .ordinary (1,3) (0,4) none, .ordinary (2,0) (1,2) none, .ordinary (0,4) (0,5) none, .ordinary (7,2) (2,7) none]
theorem line5_mate : ∃ i j, fenInput "2b5/p2k4/N1p1p3/1pP2p2/P1n5/1PN3P1/K5B1/1RBr1R1Q w - - 0 39" = some i ∧ GameCheck.play i line5 = some j ∧
    Reachable i.state j.state ∧ Checkmate j.state :=
  fen_mate _ _ (by decide +kernel)
theorem line5_possible : ∃ i, fenInput "2b5/p2k4/N1p1p3/1pP2p2/P1n5/1PN3P1/K5B1/1RBr1R1Q w - - 0 39" = some i ∧ ∃ c, Article5.MatePossible c i.state :=
  fen_matePossible _ line5 (by decide +kernel)
#print axioms line5_mate
#print axioms line5_possible

/-- Stratégie de mat forcé en au plus 3 proposée par Stockfish. -/
def strat5 : Strat := .node (.ordinary (7,7) (1,7) none) [(.ordinary (1,3) (0,3) none, .node (.ordinary (7,2) (3,6) none) [(.ordinary (0,3) (0,4) none, .node (.ordinary (1,7) (1,4) none) [])]), (.ordinary (1,3) (0,4) none, .node (.ordinary (2,0) (1,2) none) [(.ordinary (0,4) (0,3) none, .node (.ordinary (7,2) (3,6) none) []), (.ordinary (0,4) (0,5) none, .node (.ordinary (7,2) (2,7) none) [])])]
theorem forced5 : ∃ i, fenInput "2b5/p2k4/N1p1p3/1pP2p2/P1n5/1PN3P1/K5B1/1RBr1R1Q w - - 0 39" = some i ∧ ForcedMateIn i.turn 3 i.state :=
  fen_forcedMate _ 3 strat5 (by decide +kernel)
theorem forced5_side : (fenInput "2b5/p2k4/N1p1p3/1pP2p2/P1n5/1PN3P1/K5B1/1RBr1R1Q w - - 0 39").map (·.turn) = some .white := by decide +kernel
#print axioms forced5

