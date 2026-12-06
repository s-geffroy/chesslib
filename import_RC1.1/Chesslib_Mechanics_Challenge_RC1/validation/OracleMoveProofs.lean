import OracleMoves
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.OracleMoves

theorem nextDouble_iff (i : Input) (m : Move) (d : Option DoubleAdvance) :
  nextDouble i m = d ↔ NextDouble i.state m d := by
  cases m with
  | ordinary s t q =>
    change (if i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn then some ⟨i.turn,s,t⟩ else none) = d ↔
      (if i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn then d = some ⟨i.turn,s,t⟩ else d = none)
    by_cases h : i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn
    · rw [if_pos h, if_pos h]; exact eq_comm
    · rw [if_neg h, if_neg h]; exact eq_comm
  | enPassant s t => simp [nextDouble,NextDouble,eq_comm]
  | castle w => simp [nextDouble,NextDouble,eq_comm]
#print axioms nextDouble_iff
#print axioms enemy_iff
#print axioms ep_iff
#print axioms promote_iff
