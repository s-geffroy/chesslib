import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `threefold.pgn`
    (sha256 436a02c9418f6651568016ee414ae11b085378ebfd2035f63047dc5190373bca), python-chess 1.11.2 :
    Chess960, rangée BBQNNRKR (n° 0), 8 demi-coups.
    Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open GameSegments Chess960 Game960Check Game960Segments

/-- Rangée de départ BBQNNRKR : code [5, 6, 7, 0, 1, 2, 3, 4]. -/
theorem threefold960_rank : (List.finRange 8).map (rankOfCode [5, 6, 7, 0, 1, 2, 3, 4]) =
    [.bishop, .bishop, .queen, .knight, .knight, .rook, .king, .rook] := by decide +kernel

def threefold960 : List Move := [
  .ordinary (7,3) (5,2) none,
  .ordinary (0,3) (2,2) none,
  .ordinary (5,2) (7,3) none,
  .ordinary (2,2) (0,3) none,
  .ordinary (7,3) (5,2) none,
  .ordinary (0,3) (2,2) none,
  .ordinary (5,2) (7,3) none,
  .ordinary (2,2) (0,3) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem threefold960_names : threefold960.map moveName =
    ["d1c3", "d8c6", "c3d1", "c6d8", "d1c3", "d8c6", "c3d1", "c6d8"] := by decide +kernel

/-- Ligne témoin de mat depuis l'avant-dernière position (Stockfish (blancs matent), 14 demi-coups). -/
def threefold960_witness : List Move := [
  .ordinary (1,6) (3,6) none,
  .ordinary (6,1) (5,1) none,
  .ordinary (2,2) (4,3) none,
  .ordinary (7,0) (4,3) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (4,3) (7,0) none,
  .ordinary (0,1) (5,6) none,
  .ordinary (6,5) (5,6) none,
  .ordinary (2,2) (3,2) none,
  .ordinary (6,2) (4,2) none,
  .ordinary (3,6) (4,6) none,
  .ordinary (7,2) (5,2) none,
  .ordinary (0,4) (1,6) none,
  .ordinary (5,2) (1,6) none]

/-! Preuve découpée en 1 segment(s) de 40 demi-coups au plus. -/
def threefold960_ms1 : List Move := [
  .ordinary (7,3) (5,2) none,
  .ordinary (0,3) (2,2) none,
  .ordinary (5,2) (7,3) none,
  .ordinary (2,2) (0,3) none,
  .ordinary (7,3) (5,2) none,
  .ordinary (0,3) (2,2) none,
  .ordinary (5,2) (7,3) none,
  .ordinary (2,2) (0,3) none]
def threefold960_new1 : List Snap := [
  ⟨67656570675027549238906059953602972639505204769123903993420139058768114, .white, true, true, true, true, none⟩,
  ⟨67656570675027549238906059953602972639505204769124803636675754717895570, .black, true, true, true, true, none⟩,
  ⟨67655514617000973132847998014873187662268615686868985276324905726992954, .white, true, true, true, true, none⟩,
  ⟨67655514617000973132847998014873187662268615686868085633069290067865498, .black, true, true, true, true, none⟩,
  ⟨67656570675027549238906059953602972639505204769123903993420139058768114, .white, true, true, true, true, none⟩,
  ⟨67656570675027549238906059953602972639505204769124803636675754717895570, .black, true, true, true, true, none⟩,
  ⟨67655514617000973132847998014873187662268615686868985276324905726992954, .white, true, true, true, true, none⟩,
  ⟨67655514617000973132847998014873187662268615686868085633069290067865498, .black, true, true, true, true, none⟩]
def threefold960_segs : List Seg := [(threefold960_ms1, threefold960_new1, 8)]

theorem threefold960_seg1 : segBool960 (originOf [5, 6, 7, 0, 1, 2, 3, 4]) (initPast960 [5, 6, 7, 0, 1, 2, 3, 4]) 0 threefold960_ms1 threefold960_new1 8 = true := by
  decide +kernel

theorem threefold960_segs_ok : SegsOK960 (originOf [5, 6, 7, 0, 1, 2, 3, 4]) (initPast960 [5, 6, 7, 0, 1, 2, 3, 4]) 0 threefold960_segs :=
  SegsOK960_cons threefold960_seg1 (SegsOK960_nil _ _ _)

theorem threefold960_split : threefold960 = chainMoves threefold960_segs := by decide +kernel

theorem threefold960_witness_ok : WitnessOK960 [5, 6, 7, 0, 1, 2, 3, 4] threefold960_segs threefold960_witness := by decide +kernel

theorem threefold960_final : (3 ≤ occ960 (Final960 [5, 6, 7, 0, 1, 2, 3, 4] threefold960_segs) : Bool) = true := by decide +kernel

/-- Historique `GameHistory960` depuis la rangée BBQNNRKR, position finale en triple répétition (9.2). -/
theorem threefold960_history : ∃ f, run960 (h0_960 [5, 6, 7, 0, 1, 2, 3, 4]) threefold960 = some f ∧
    GameHistory960 (rankOfCode [5, 6, 7, 0, 1, 2, 3, 4]) (position960 f.cur) (f.past.map position960) f.quiet ∧
    Threefold960 (f.past.map position960) (position960 f.cur) := by
  rw [threefold960_split]; exact segments960_threefold [5, 6, 7, 0, 1, 2, 3, 4] threefold960_segs threefold960_witness (by decide +kernel) threefold960_segs_ok threefold960_witness_ok threefold960_final

#print axioms threefold960_history
#print axioms threefold960_names
#print axioms threefold960_rank
