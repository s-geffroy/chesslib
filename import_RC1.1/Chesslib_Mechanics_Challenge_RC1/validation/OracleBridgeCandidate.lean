import OracleMoves

/-! Pont v0.13 — théorèmes compilés et audités.
Ces lemmes qualifient les mises à jour des droits de roque.
Ils ne démontrent pas encore la correspondance globale de LegalStep. -/
namespace Chesslib.M00.OracleBridgeCandidate
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.OracleMoves
open Chesslib.M00.Chess960

/-- Les droits calculés en orthodoxe doivent coïncider avec la relation. -/
theorem rights_orthodox (i : Input) (hv : i.variant = false)
    (m : Move) (c : Color) (w : Wing) :
    nextRights i m c w = true ↔ i.state.rights c w ∧ ¬ LeavesHome i.state m c w := by
  simp [nextRights, hv, Input.state]

/-- Les droits Chess960 attachés aux origines sont conservés exactement
quand le coup ordinaire ne touche pas les cases qui les annulent. -/
theorem rights_960_ordinary (i : Input) (hv : i.variant = true)
    (s t : Square) (q : Option Promotion) (c : Color) (w : Wing) :
    nextRights i (.ordinary s t q) c w = true ↔
      i.state.rights c w ∧ s ≠ ks c (i.origin c) ∧
      s ≠ rs c (i.origin c) w ∧ t ≠ rs c (i.origin c) w := by
  simp [nextRights, hv, Input.state]

theorem rights_960_ep (i : Input) (hv : i.variant = true)
    (s t : Square) (c : Color) (w : Wing) :
    nextRights i (.enPassant s t) c w = true ↔ i.state.rights c w := by
  simp [nextRights, hv, Input.state]

theorem rights_960_castle (i : Input) (hv : i.variant = true)
    (wing : Wing) (c : Color) (w : Wing) :
    nextRights i (.castle wing) c w = true ↔ c ≠ i.turn ∧ i.state.rights c w := by
  simp [nextRights, hv, Input.state, and_comm]

/-- La garde supplémentaire de l'adaptateur pour les roques Chess960 est
redondante par rapport à CastleAllowed : réemploi de l'invariant v0.8. -/
theorem castle_allowed_final_guards (p : Chess960.Position) (w : Wing)
    (h : CastleAllowed p w) :
    UniqueKings (CastleBoard p.state.board p.state.turn (p.origin p.state.turn) w) ∧
    Safe (CastleBoard p.state.board p.state.turn (p.origin p.state.turn) w) p.state.turn := by
  exact ⟨castle_board_preserves_kings h.2.2.2.1 h.2.2.2.2.1 h.2.2.2.2.2.1 h.2.2.2.2.2.2.1,
    h.2.2.2.2.2.2.2.2.2⟩

#print axioms rights_orthodox
#print axioms rights_960_ordinary
#print axioms rights_960_ep
#print axioms rights_960_castle
#print axioms castle_allowed_final_guards
end Chesslib.M00.OracleBridgeCandidate
