import ArticleOneTwoCandidate
import Article5Candidate
namespace Chesslib.M00.TerminalTests
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article5 Chesslib.M00.ArticleOneTwo
set_option maxRecDepth 10000
set_option maxHeartbeats 2000000

local instance (s t : Square) : Decidable (KnightGeometry s t) := by unfold KnightGeometry; infer_instance
local instance (s t : Square) : Decidable (RookGeometry s t) := by unfold RookGeometry; infer_instance
local instance (s t : Square) : Decidable (BishopGeometry s t) := by unfold BishopGeometry; infer_instance
local instance (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance
local instance (f : Int) (s t : Square) : Decidable (PawnControl f s t) := by unfold PawnControl; infer_instance
local instance (a x b : Int) : Decidable (Within a x b) := by unfold Within; infer_instance
local instance (s u t : Square) : Decidable (Between s u t) := by unfold Between; infer_instance
local instance (b : Material) (s t : Square) : Decidable (Clear b s t) := by unfold Clear; infer_instance
local instance (b : Material) (p : PieceView) (s t : Square) : Decidable (Control b p s t) := by
  unfold Control
  cases p.kind <;> infer_instance
local instance decSource (b : Material) (c : Color) (s t : Square) : Decidable (match b s with | none => False | some p => p.color = c ∧ Control b p s t) := by
  cases b s <;> infer_instance

/-- Positions minimales : roi noir a8, roi blanc c6, dame blanche en q. -/
def cornerBoard (q : Square) : Material := put (put (singlePiece (0,0) ⟨.black,.king⟩)
  (2,2) (some ⟨.white,.king⟩)) q (some ⟨.white,.queen⟩)
def cornerState (q : Square) : State := ⟨cornerBoard q,.black,fun _ _ => False,none⟩

/-- Seules trois cases sont géométriquement accessibles au roi a8. -/
theorem corner_targets : ∀ t : Square, KingGeometry (0,0) t → t = (0,1) ∨ t = (1,0) ∨ t = (1,1) := by
  unfold KingGeometry dr dc
  decide

/-- Si chaque déplacement du roi noir est attaqué, aucun coup noir n'est légal. -/
theorem corner_no_move (q : Square)
    (hsrc : ∀ s : Square, (cornerBoard q s).map PieceView.color = some .black → s = (0,0))
    (hk : cornerBoard q (0,0) = some ⟨.black,.king⟩)
    (ha : ∀ t : Square, KingGeometry (0,0) t → AttackedBy (Relocate (cornerBoard q) (0,0) t ⟨.black,.king⟩) .white t) :
    NoLegalMove (cornerState q) := by
  intro m
  rintro ⟨next,h⟩
  have hm := h.2.1
  have hs := h.2.2.2.1
  generalize he : next.board = b at hm hs
  cases hm with
  | ordinary hc hshape hp =>
    rename_i src dst choice p result
    have hsc : (cornerBoard q src).map PieceView.color = some .black := by rw [show cornerBoard q src = some p from hshape.2.1]; exact congrArg some hc
    have heq := hsrc src hsc
    subst src
    have hpiece : p = ⟨.black,.king⟩ := Option.some.inj (hshape.2.1.symm.trans hk)
    subst p
    have hg : KingGeometry (0,0) dst := by
      have hh := hshape.2.2.2
      simp [Control] at hh
      exact hh.2
    have hresult : result = ⟨.black,.king⟩ := by
      unfold PromotionResult at hp; simp at hp; exact hp.2
    subst result
    exact hs.2 dst (relocate_dst _ _ _ _) (ha dst hg)
  | enPassant hsrcp hep =>
    rename_i src dst v
    have hsc : (cornerBoard q src).map PieceView.color = some .black := by rw [show cornerBoard q src = some ⟨.black,.pawn⟩ from hsrcp]; rfl
    have heq := hsrc src hsc
    subst src
    change cornerBoard q (0,0) = some ⟨.black,.pawn⟩ at hsrcp
    rw [hk] at hsrcp
    contradiction
  | castle hr _ _ _ _ _ => exact hr

/-- Mat dame b7, roi c6 contre roi a8. -/
theorem corner_mate : Checkmate (cornerState (1,1)) := by
  refine ⟨?_,?_,?_⟩
  · apply unique_from_locations (wk := (2,2)) (bk := (0,0)) <;> unfold KingAt <;> decide
  · refine ⟨(0,0),by unfold KingAt; decide,?_⟩
    exact ⟨(1,1),⟨.white,.queen⟩,rfl,by decide⟩
  · apply corner_no_move
    · decide
    · decide
    · intro t ht
      rcases corner_targets t ht with h|h|h <;> subst t
      · exact ⟨(1,1),⟨.white,.queen⟩,rfl,by decide⟩
      · exact ⟨(1,1),⟨.white,.queen⟩,rfl,by decide⟩
      · exact ⟨(2,2),⟨.white,.king⟩,rfl,by decide⟩

/-- Pat dame c7, roi c6 contre roi a8. -/
theorem corner_pat : Stalemate (cornerState (1,2)) := by
  have hu : UniqueKings (cornerState (1,2)).board := by
    apply unique_from_locations (wk := (2,2)) (bk := (0,0)) <;> unfold KingAt <;> decide
  refine ⟨hu,?_,?_⟩
  · intro h
    obtain ⟨t,hk,ha⟩ := h
    have he : t = ((0,0) : Square) := by
      have hh : ∀ t : Square, KingAt (cornerState (1,2)).board .black t ↔ t = (0,0) := by unfold KingAt; decide
      exact (hh t).mp hk
    subst t
    have hn : ¬ AttackedBy (cornerBoard (1,2)) .white (0,0) := by
      rintro ⟨src,p,hc,hctrl⟩
      by_cases he : src = (1,2)
      · subst src
        have hp : p = ⟨.white,.queen⟩ := Option.some.inj (hctrl.1.symm.trans (by decide))
        subst p
        exact (by decide : ¬ Control (cornerBoard (1,2)) ⟨.white,.queen⟩ (1,2) (0,0)) hctrl
      by_cases he2 : src = (2,2)
      · subst src
        have hp : p = ⟨.white,.king⟩ := Option.some.inj (hctrl.1.symm.trans (by decide))
        subst p
        exact (by decide : ¬ Control (cornerBoard (1,2)) ⟨.white,.king⟩ (2,2) (0,0)) hctrl
      by_cases he3 : src = (0,0)
      · subst src
        have hp : p = ⟨.black,.king⟩ := Option.some.inj (hctrl.1.symm.trans (by decide))
        subst p
        contradiction
      have hn : cornerBoard (1,2) src = none := by
        unfold cornerBoard singlePiece
        rw [put_other _ _ _ _ he,put_other _ _ _ _ he2,put_other _ _ _ _ he3]
      have hocc := hctrl.1
      rw [hn] at hocc
      contradiction
    exact hn ha
  · apply corner_no_move
    · decide
    · decide
    · intro t ht
      rcases corner_targets t ht with h|h|h <;> subst t
      · exact ⟨(1,2),⟨.white,.queen⟩,rfl,by decide⟩
      · exact ⟨(1,2),⟨.white,.queen⟩,rfl,by decide⟩
      · exact ⟨(2,2),⟨.white,.king⟩,rfl,by decide⟩
/-- Deux rois éloignés : la position est morte bien qu'un mouvement de roi
reste légal dans la relation abstraite. -/
def bareBoard : Material := put (singlePiece (0,0) ⟨.black,.king⟩) (7,7) (some ⟨.white,.king⟩)
def bareState : State := ⟨bareBoard,.white,fun _ _ => False,none⟩

theorem bare_only : KingsOnly bareBoard := by
  intro q p h
  by_cases h1 : q = (7,7)
  · subst q
    have he : p = ⟨.white,.king⟩ := Option.some.inj (h.symm.trans (by decide))
    rw [he]
  by_cases h2 : q = (0,0)
  · subst q
    have he : p = ⟨.black,.king⟩ := Option.some.inj (h.symm.trans (by decide))
    rw [he]
  unfold bareBoard singlePiece at h
  rw [put_other _ _ _ _ h1,put_other _ _ _ _ h2] at h
  contradiction

theorem bare_unique : UniqueKings bareBoard := by
  apply unique_from_locations (wk := (7,7)) (bk := (0,0)) <;> unfold KingAt <;> decide

theorem bare_safe_black : Safe bareBoard .black := by
  apply safe_at_known_king bare_unique (k := (0,0))
  · rfl
  · rintro ⟨q,p,hc,hctrl⟩
    have hk := bare_only q p hctrl.1
    change p.color = .white at hc
    have he : p = ⟨.white,.king⟩ := by cases p; simp_all
    subst p
    obtain ⟨s,hs,hu⟩ := bare_unique .white
    have hq : q = ((7,7) : Square) := (hu q hctrl.1).trans (hu (7,7) (by rfl)).symm
    subst q
    exact (by decide : ¬ Control bareBoard ⟨.white,.king⟩ (7,7) (0,0)) hctrl

theorem bare_dead : DeadPosition bareState := kingsOnly_dead bare_only bare_safe_black

theorem bare_can_move : LegalMove bareState (.ordinary (7,7) (7,6) none) := by
  let b := Relocate bareBoard (7,7) (7,6) ⟨.white,.king⟩
  have hshape : OrdinaryShape bareBoard ⟨.white,.king⟩ (7,7) (7,6) := by
    refine ⟨by decide,rfl,Or.inl rfl,?_⟩
    change Control bareBoard ⟨.white,.king⟩ (7,7) (7,6)
    decide
  have hp : PromotionResult ⟨.white,.king⟩ (7,6) none ⟨.white,.king⟩ := by unfold PromotionResult; simp
  have hu := ordinary_preserves_unique_kings bare_unique hshape hp
  refine ⟨⟨b,.black,fun _ _ => False,none⟩,bare_unique,MaterialStep.ordinary rfl hshape hp,hu,?_,rfl,?_,?_⟩
  · apply safe_at_known_king hu (k := (7,6))
    · exact relocate_dst _ _ _ _
    · rintro ⟨q,p,hc,hctrl⟩
      have hk := material_preserves_kingsOnly bare_only (MaterialStep.ordinary (st := bareState) rfl hshape hp) q p hctrl.1
      change p.color = .black at hc
      have he : p = ⟨.black,.king⟩ := by cases p; simp_all
      subst p
      obtain ⟨s,hs,huniq⟩ := hu .black
      have hq : q = ((0,0) : Square) := (huniq q hctrl.1).trans (huniq (0,0) (by rfl)).symm
      subst q
      exact (by decide : ¬ Control b ⟨.black,.king⟩ (0,0) (7,6)) hctrl
  · intro c w; change False ↔ False ∧ _; simp
  · unfold NextDouble; decide

/-- Le mat possible est non vide : un mat réalisé est un témoin de longueur zéro. -/
example : Chesslib.M00.Article5.MatePossible .white (cornerState (1,1)) := mate_possible_refl ⟨corner_mate,rfl⟩
example : DeadPosition (cornerState (1,2)) := pat_is_dead corner_pat
example : ¬ NoLegalMove bareState := fun h => h _ bare_can_move
end Chesslib.M00.TerminalTests

/-! Audit des théorèmes nommés des tests. -/
#print axioms Chesslib.M00.TerminalTests.corner_targets
#print axioms Chesslib.M00.TerminalTests.corner_no_move
#print axioms Chesslib.M00.TerminalTests.corner_mate
#print axioms Chesslib.M00.TerminalTests.corner_pat
#print axioms Chesslib.M00.TerminalTests.bare_only
#print axioms Chesslib.M00.TerminalTests.bare_unique
#print axioms Chesslib.M00.TerminalTests.bare_safe_black
#print axioms Chesslib.M00.TerminalTests.bare_dead
#print axioms Chesslib.M00.TerminalTests.bare_can_move
