import Chesslib.MechanicsQualified

/-!
# Using Chesslib from another Lean project

Three typical uses of the library, each checked by the Lean kernel:
1. state a fact about the FIDE relations and prove it with a library theorem;
2. prove a whole game legal and ending in checkmate (`decide +kernel`);
3. reuse a proved result as is.
-/
open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck

namespace Downstream

/-- 1. Relation level: 1.e4 is a legal move in the initial position (FIDE art. 3).
The executable move list is proved complete and sound (`enumerate_orthodox`), so a
kernel computation on it yields a statement about `LegalMove`. -/
theorem e4_legal : LegalMove initialState (.ordinary (6,4) (4,4) none) := by
  rw [← startInput_state]
  exact (enumerate_orthodox startInput rfl _).mp (by decide +kernel)

/-- Fool's mate, 1.f3 e5 2.g4 Qh4#. Squares are `(row, column)`, row 0 = rank 8,
column 0 = file a. -/
def foolsMate : List Move :=
  [.ordinary (6,5) (5,5) none, .ordinary (1,4) (3,4) none,
   .ordinary (6,6) (4,6) none, .ordinary (0,3) (4,7) none]

/-- 2. Game level: the game is legal from the initial position and ends in checkmate
(FIDE art. 5.1.1). -/
theorem foolsMate_checkmate :
    ∃ j, play startInput foolsMate = some j ∧
      Reachable initialState j.state ∧ Checkmate j.state :=
  game_mate foolsMate (by decide +kernel)

/-- 3. Reuse: there are exactly 960 Chess960 starting ranks (FIDE Guidelines II). -/
theorem chess960_count : Chesslib.Chess960Closure.validRankSet.card = 960 :=
  Chesslib.Chess960Closure.validRankSet_card

end Downstream

-- Expected: only `propext`, `Classical.choice`, `Quot.sound` (or a subset).
#print axioms Downstream.e4_legal
#print axioms Downstream.foolsMate_checkmate
#print axioms Downstream.chess960_count
