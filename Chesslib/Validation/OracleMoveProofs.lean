import Chesslib.Validation.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.OracleMoves
namespace Chesslib.OracleMoves

theorem nextDouble_iff (i : Input) (m : Move) (d : Option DoubleAdvance) :
  nextDouble i m = d ↔ NextDouble i.state m d := by
  cases m with
  | ordinary s t q =>
    change (if i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn then some ⟨i.turn,s,t⟩ else none) = d ↔
      (if i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn then d = some ⟨i.turn,s,t⟩ else d = none)
    by_cases h : i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn
    · rw [ite_eq_left h, ite_eq_left h]; exact eq_comm
    · rw [ite_eq_right h, ite_eq_right h]; exact eq_comm
  | enPassant s t => simp [nextDouble,NextDouble,eq_comm]
  | castle w => simp [nextDouble,NextDouble,eq_comm]

end Chesslib.OracleMoves
