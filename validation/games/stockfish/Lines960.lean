import Chesslib.MechanicsQualified
/-! Généré par `validation/games/stockfish_mates.py` (Stockfish proposant, Lean vérifiant ; graine 20261205, profondeur 14). -/
open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck FenCheck ForcedMate Chess960 Fen960Check

/-- Ligne de mat proposée par Stockfish (1 demi-coups) : g7g8q -/
def line0 : List Move := [.ordinary (1,6) (0,6) (some .queen)]
theorem line0_mate : ∃ i j, fen960Input "4k3/n2r2P1/2pPK3/1p2p1P1/1p2r3/bP2P3/1R1P4/6B1 w - - 1 36" = some i ∧ GameCheck.play i line0 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ _ (by decide +kernel)
theorem line0_possible : ∃ i, fen960Input "4k3/n2r2P1/2pPK3/1p2p1P1/1p2r3/bP2P3/1R1P4/6B1 w - - 1 36" = some i ∧ ∃ c, MatePossible960 c (position960 i) :=
  fen960_matePossible _ line0 (by decide +kernel)
#print axioms line0_mate
#print axioms line0_possible

/-- Ligne de mat proposée par Stockfish (1 demi-coups) : f5f2 -/
def line1 : List Move := [.ordinary (3,5) (6,5) none]
theorem line1_mate : ∃ i j, fen960Input "Bn4k1/6r1/4Prp1/P2p1q1Q/P1p5/3Pb3/2P2P1P/NN2RK1R b - - 14 40" = some i ∧ GameCheck.play i line1 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ _ (by decide +kernel)
theorem line1_possible : ∃ i, fen960Input "Bn4k1/6r1/4Prp1/P2p1q1Q/P1p5/3Pb3/2P2P1P/NN2RK1R b - - 14 40" = some i ∧ ∃ c, MatePossible960 c (position960 i) :=
  fen960_matePossible _ line1 (by decide +kernel)
#print axioms line1_mate
#print axioms line1_possible

/-- Ligne de mat proposée par Stockfish (3 demi-coups) : g8g6 h5h4 g6h6 -/
def line2 : List Move := [.ordinary (0,6) (2,6) none, .ordinary (3,7) (4,7) none, .ordinary (2,6) (2,7) none]
theorem line2_mate : ∃ i j, fen960Input "3r2qb/pbp1k3/5p1N/1P1pn2K/1PP2P2/4P1P1/3n4/2BRQ1RB b - - 0 31" = some i ∧ GameCheck.play i line2 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ _ (by decide +kernel)
theorem line2_possible : ∃ i, fen960Input "3r2qb/pbp1k3/5p1N/1P1pn2K/1PP2P2/4P1P1/3n4/2BRQ1RB b - - 0 31" = some i ∧ ∃ c, MatePossible960 c (position960 i) :=
  fen960_matePossible _ line2 (by decide +kernel)
#print axioms line2_mate
#print axioms line2_possible

/-- Ligne de mat proposée par Stockfish (3 demi-coups) : h7c7 a5b7 b4b7 -/
def line3 : List Move := [.ordinary (1,7) (1,2) none, .ordinary (3,0) (1,1) none, .ordinary (4,1) (1,1) none]
theorem line3_mate : ∃ i j, fen960Input "r1nr4/k1p4R/3Qp1P1/n1Pp2Np/PR2P1PB/5b2/1P6/1KN5 w - - 0 39" = some i ∧ GameCheck.play i line3 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ _ (by decide +kernel)
theorem line3_possible : ∃ i, fen960Input "r1nr4/k1p4R/3Qp1P1/n1Pp2Np/PR2P1PB/5b2/1P6/1KN5 w - - 0 39" = some i ∧ ∃ c, MatePossible960 c (position960 i) :=
  fen960_matePossible _ line3 (by decide +kernel)
#print axioms line3_mate
#print axioms line3_possible

/-- Ligne de mat proposée par Stockfish (5 demi-coups) : f5f4 d4e5 e2d2 e5d5 e1e4 -/
def line4 : List Move := [.ordinary (3,5) (4,5) none, .ordinary (4,3) (3,4) none, .ordinary (6,4) (6,3) none, .ordinary (3,4) (3,3) none, .ordinary (7,4) (4,4) none]
theorem line4_mate : ∃ i j, fen960Input "2n2nb1/b1p5/p1P3pr/P1P2R2/1P1k3p/6PP/1p2K3/3BQ3 w - - 1 44" = some i ∧ GameCheck.play i line4 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ _ (by decide +kernel)
theorem line4_possible : ∃ i, fen960Input "2n2nb1/b1p5/p1P3pr/P1P2R2/1P1k3p/6PP/1p2K3/3BQ3 w - - 1 44" = some i ∧ ∃ c, MatePossible960 c (position960 i) :=
  fen960_matePossible _ line4 (by decide +kernel)
#print axioms line4_mate
#print axioms line4_possible

/-- Ligne de mat proposée par Stockfish (5 demi-coups) : f2c5 g1b1 b4b3 a3a4 b3a3 -/
def line5 : List Move := [.ordinary (6,5) (3,2) none, .ordinary (7,6) (7,1) none, .ordinary (4,1) (5,1) none, .ordinary (5,0) (4,0) none, .ordinary (5,1) (5,0) none]
theorem line5_mate : ∃ i j, fen960Input "2knb1n1/p3p3/2p1P3/3p2pp/1rp5/K7/P2P1bPN/6RQ b - - 3 25" = some i ∧ GameCheck.play i line5 = some j ∧
    Reachable960 (position960 i) (position960 j) ∧ Checkmate960 (position960 j) :=
  fen960_mate _ _ (by decide +kernel)
theorem line5_possible : ∃ i, fen960Input "2knb1n1/p3p3/2p1P3/3p2pp/1rp5/K7/P2P1bPN/6RQ b - - 3 25" = some i ∧ ∃ c, MatePossible960 c (position960 i) :=
  fen960_matePossible _ line5 (by decide +kernel)
#print axioms line5_mate
#print axioms line5_possible

