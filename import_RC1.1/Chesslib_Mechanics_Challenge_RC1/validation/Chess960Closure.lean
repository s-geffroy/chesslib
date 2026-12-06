import ResidualProofs
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Chess960
namespace Chesslib.M00.ResidualProofs

/-- Dernier bloc de l'énumération existante, isolé pour ses preuves. -/
private def lastCodes (be bo q n1 n2 : Fin 8) : List (List (Fin 8)) :=
  if n1 < n2 then
    match remainingFiles [be,bo,q,n1,n2] with
    | [l,k,r] => [[l,k,r,be,bo,q,n1,n2]]
    | _ => []
  else []

private theorem lastCodes_shape {be bo q n1 n2 : Fin 8} {c : List (Fin 8)}
    (h : c ∈ lastCodes be bo q n1 n2) : ∃ l k r, c = [l,k,r,be,bo,q,n1,n2] ∧ n1 < n2 := by
  unfold lastCodes at h
  split at h
  · rename_i hn
    split at h
    · rename_i l k r _
      exact ⟨l,k,r,by simpa using h,hn⟩
    · simp at h
  · simp at h

private theorem lastCodes_nodup (be bo q n1 n2 : Fin 8) : (lastCodes be bo q n1 n2).Nodup := by
  unfold lastCodes
  split <;> (try split) <;> simp

private def n2Codes (be bo q n1 : Fin 8) := (remainingFiles [be,bo,q,n1]).flatMap (lastCodes be bo q n1)
private def n1Codes (be bo q : Fin 8) := (remainingFiles [be,bo,q]).flatMap (n2Codes be bo q)
private def qCodes (be bo : Fin 8) := (remainingFiles [be,bo]).flatMap (n1Codes be bo)
private def boCodes (be bo : Fin 8) := if bo.val % 2 = 1 then qCodes be bo else []

private theorem remaining_nodup (u : List (Fin 8)) : (remainingFiles u).Nodup := (remainingFiles_sorted u).nodup

private theorem n2Codes_nodup (be bo q n1 : Fin 8) : (n2Codes be bo q n1).Nodup := by
  unfold n2Codes
  apply nodup_flatMap_key (fun c => c.getD 7 0) (remaining_nodup _)
  · intro a _; exact lastCodes_nodup _ _ _ _ _
  · intro a _ c h; obtain ⟨l,k,r,rfl,_⟩ := lastCodes_shape h; rfl

private theorem n1Codes_nodup (be bo q : Fin 8) : (n1Codes be bo q).Nodup := by
  unfold n1Codes
  apply nodup_flatMap_key (fun c => c.getD 6 0) (remaining_nodup _)
  · intro a _; exact n2Codes_nodup _ _ _ _
  · intro a _ c h; obtain ⟨n2,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨l,k,r,rfl,_⟩ := lastCodes_shape h; rfl

private theorem qCodes_nodup (be bo : Fin 8) : (qCodes be bo).Nodup := by
  unfold qCodes
  apply nodup_flatMap_key (fun c => c.getD 5 0) (remaining_nodup _)
  · intro a _; exact n1Codes_nodup _ _ _
  · intro a _ c h; obtain ⟨n1,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨n2,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨l,k,r,rfl,_⟩ := lastCodes_shape h; rfl

private theorem boCodes_shape {be bo : Fin 8} {c : List (Fin 8)} (h : c ∈ boCodes be bo) :
    ∃ l k r q n1 n2, c = [l,k,r,be,bo,q,n1,n2] ∧ bo.val % 2 = 1 ∧ n1 < n2 := by
  unfold boCodes at h
  split at h
  · rename_i hb
    obtain ⟨q,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨n1,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨n2,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨l,k,r,he,hn⟩ := lastCodes_shape h
    exact ⟨l,k,r,q,n1,n2,he,hb,hn⟩
  · simp at h

private theorem bishop_shape {be : Fin 8} {c : List (Fin 8)} (h : c ∈ codesForBishop be) :
    ∃ l k r bo q n1 n2, c = [l,k,r,be,bo,q,n1,n2] ∧ be.val % 2 = 0 ∧ bo.val % 2 = 1 ∧ n1 < n2 := by
  change c ∈ (if be.val % 2 = 0 then (List.finRange 8).flatMap (boCodes be) else []) at h
  split at h
  · rename_i hb
    obtain ⟨bo,_,h⟩ := List.mem_flatMap.mp h
    obtain ⟨l,k,r,q,n1,n2,he,ho,hn⟩ := boCodes_shape h
    exact ⟨l,k,r,bo,q,n1,n2,he,hb,ho,hn⟩
  · simp at h

private theorem codesForBishop_nodup (be : Fin 8) : (codesForBishop be).Nodup := by
  change (if be.val % 2 = 0 then (List.finRange 8).flatMap (boCodes be) else []).Nodup
  split
  · apply nodup_flatMap_key (fun c => c.getD 4 0) (List.nodup_finRange 8)
    · intro a _; unfold boCodes; split; exact qCodes_nodup _ _; simp
    · intro a _ c h; obtain ⟨l,k,r,q,n1,n2,rfl,_,_⟩ := boCodes_shape h; rfl
  · simp

/-- Aucun doublon dans la liste des codes : chaque bloc est identifié par
    la colonne de la pièce choisie, sans calcul des 960 rangées. -/
theorem backRankCodes_nodup : backRankCodes.Nodup := by
  unfold backRankCodes
  apply nodup_flatMap_key (fun c => c.getD 3 0) (List.nodup_finRange 8)
  · intro a _; exact codesForBishop_nodup a
  · intro a _ c h; obtain ⟨l,k,r,bo,q,n1,n2,rfl,_,_,_⟩ := bishop_shape h; rfl

/-- Tout code énuméré est canonique : fous distingués par parité,
    tours et cavaliers ordonnés. -/
theorem backRankCodes_canonical {c : List (Fin 8)} (hc : c ∈ backRankCodes) :
    ∃ l k r be bo q n1 n2, c = [l,k,r,be,bo,q,n1,n2] ∧
      l < k ∧ k < r ∧ be.val % 2 = 0 ∧ bo.val % 2 = 1 ∧ n1 < n2 ∧
      [l,k,r,be,bo,q,n1,n2].Nodup := by
  obtain ⟨be,_,hb⟩ := List.mem_flatMap.mp hc
  obtain ⟨l,k,r,bo,q,n1,n2,rfl,he,ho,hn⟩ := bishop_shape hb
  have hv := (List.all_eq_true.mp all_codes_valid) _ hc
  change decide (l < k ∧ k < r ∧ be.val % 2 ≠ bo.val % 2 ∧ [l,k,r,be,bo,q,n1,n2].Nodup) = true at hv
  obtain ⟨hl,hr,_,hd⟩ := of_decide_eq_true hv
  exact ⟨l,k,r,be,bo,q,n1,n2,rfl,hl,hr,he,ho,hn,hd⟩
end Chesslib.M00.ResidualProofs

namespace Chesslib.M00.ResidualProofs
/-- Les pièces d'une rangée permettent de retrouver les colonnes du code. -/
private theorem rank_roles (l k r be bo q n1 n2 : Fin 8)
    (hn : [l,k,r,be,bo,q,n1,n2].Nodup) (x : Fin 8) :
    let b := rankOfCode [l,k,r,be,bo,q,n1,n2]
    (b x = .rook ↔ x = l ∨ x = r) ∧ (b x = .king ↔ x = k) ∧
    (b x = .bishop ↔ x = be ∨ x = bo) ∧ (b x = .queen ↔ x = q) ∧
    (b x = .knight ↔ x = n1 ∨ x = n2) := by
  have hc := eight_files_cover l k r be bo q n1 n2 hn x
  simp only [List.mem_cons,List.not_mem_nil,or_false] at hc
  simp only [List.nodup_cons,List.mem_cons,List.not_mem_nil,not_false_eq_true,not_or,and_true] at hn
  rcases hc with h|h|h|h|h|h|h|h <;> subst x <;> simp_all [rankOfCode,eq_comm]

/-- Injectivité sur les codes canoniques : le roi et la dame sont uniques,
les fous sont distingués par parité et les deux paires par leur ordre. -/
theorem rankOfCode_injective_on {a b : List (Fin 8)}
    (ha : a ∈ backRankCodes) (hb : b ∈ backRankCodes)
    (h : rankOfCode a = rankOfCode b) : a = b := by
  obtain ⟨l,k,r,e,o,q,n,v,rfl,hl,hr,he,ho,hn,hd⟩ := backRankCodes_canonical ha
  obtain ⟨l',k',r',e',o',q',n',v',rfl,hl',hr',he',ho',hn',hd'⟩ := backRankCodes_canonical hb
  have roles := rank_roles l k r e o q n v hd
  have roles' := rank_roles l' k' r' e' o' q' n' v' hd'
  dsimp only at roles roles'
  have hk : k = k' := (roles' k).2.1.mp (h ▸ ((roles k).2.1.mpr rfl))
  have hq : q = q' := (roles' q).2.2.2.1.mp (h ▸ ((roles q).2.2.2.1.mpr rfl))
  have hll := (roles' l).1.mp (h ▸ ((roles l).1.mpr (Or.inl rfl)))
  have hrr := (roles' r).1.mp (h ▸ ((roles r).1.mpr (Or.inr rfl)))
  have hee := (roles' e).2.2.1.mp (h ▸ ((roles e).2.2.1.mpr (Or.inl rfl)))
  have hoo := (roles' o).2.2.1.mp (h ▸ ((roles o).2.2.1.mpr (Or.inr rfl)))
  have hnn := (roles' n).2.2.2.2.mp (h ▸ ((roles n).2.2.2.2.mpr (Or.inl rfl)))
  have hvv := (roles' v).2.2.2.2.mp (h ▸ ((roles v).2.2.2.2.mpr (Or.inr rfl)))
  have hL : l = l' := by rcases hll with hh|hh <;> omega
  have hR : r = r' := by rcases hrr with hh|hh <;> omega
  have hE : e = e' := by rcases hee with hh|hh <;> omega
  have hO : o = o' := by rcases hoo with hh|hh <;> omega
  have hN : n = n' := by rcases hnn with h1|h1 <;> rcases hvv with h2|h2 <;> omega
  have hV : v = v' := by rcases hnn with h1|h1 <;> rcases hvv with h2|h2 <;> omega
  simp [hk,hq,hL,hR,hE,hO,hN,hV]

/-- L'énumération existante est sans doublon, sans calcul quadratique. -/
theorem enumeratedRanks_nodup : enumeratedRanks.Nodup := by
  unfold enumeratedRanks
  apply List.Nodup.map_on _ backRankCodes_nodup
  intro a ha b hb h
  exact rankOfCode_injective_on ha hb (List.ofFn_injective h)

/-- Cardinalité exacte du finset des rangées, vérifiée par le noyau. -/
theorem enumeratedRanks_card : enumeratedRanks.toFinset.card = 960 := by
  rw [List.toFinset_card_of_nodup enumeratedRanks_nodup]
  simp [enumeratedRanks,backRankCodes_length]

end Chesslib.M00.ResidualProofs

open Chesslib.M00.ArticleOneThreeV026
namespace Chesslib.M00.ResidualProofs
/-- Caractérisation matérielle d'une rangée initiale. -/
private theorem init_occ (b : BackRank) (s : Square) (c : Color) (k : Kind) :
    InitialMaterial b s = some ⟨c,k⟩ ↔
    (s.1 = home c ∧ b s.2 = k) ∨ (s.1 = pawnHome c ∧ k = .pawn) := by
  cases c <;> unfold InitialMaterial home pawnHome <;> split_ifs <;> simp_all [eq_comm]

private theorem init_king {b : BackRank} (hb : ValidBackRank b) : UniqueKings (InitialMaterial b) := by
  obtain ⟨code,hc,rfl⟩ := backRankCodes_complete hb
  obtain ⟨l,k,r,e,o,q,n,v,rfl,_,_,_,_,_,hd⟩ := backRankCodes_canonical hc
  intro c
  refine ⟨(home c,k), ?_, ?_⟩
  · apply (init_occ _ _ _ _).mpr
    exact Or.inl ⟨rfl,(rank_roles l k r e o q n v hd k).2.1.mpr rfl⟩
  · intro s hs
    have h := (init_occ _ _ _ _).mp hs
    rcases h with ⟨hrow,hkind⟩|⟨_,hbad⟩
    · exact Prod.ext hrow ((rank_roles l k r e o q n v hd s.2).2.1.mp hkind)
    · contradiction

private theorem init_noPawn {b : BackRank} (hb : ValidBackRank b) (x : Fin 8) : b x ≠ .pawn := by
  obtain ⟨code,hc,rfl⟩ := backRankCodes_complete hb
  obtain ⟨l,k,r,e,o,q,n,v,rfl,_,_,_,_,_,hd⟩ := backRankCodes_canonical hc
  simp only [rankOfCode]
  split_ifs <;> decide

private theorem init_pawnRanks {b : BackRank} (hb : ValidBackRank b) : PawnRankCoherent (InitialMaterial b) := by
  intro s c h
  rcases (init_occ b s c .pawn).mp h with ⟨_,hp⟩|⟨hp,_⟩
  · exact (init_noPawn hb s.2 hp).elim
  · cases c <;> simp_all [pawnHome,home]

end Chesslib.M00.ResidualProofs

namespace Chesslib.M00.ResidualProofs
private theorem count_le_list (b : Material) (c : Color) (k : Kind) (xs : List Square)
    (h : ∀ s, b s = some ⟨c,k⟩ → s ∈ xs) : pieceCount b c k ≤ xs.length := by
  classical
  unfold pieceCount
  exact le_trans (Finset.card_le_card (t := xs.toFinset) (by
    intro s hs; exact List.mem_toFinset.mpr (h s (Finset.mem_filter.mp hs).2))) (List.toFinset_card_le xs)

private theorem init_budget {b : BackRank} (hb : ValidBackRank b) (c : Color) : PromotionBudget (InitialMaterial b) c := by
  obtain ⟨code,hc,rfl⟩ := backRankCodes_complete hb
  obtain ⟨l,k,r,e,o,q,n,v,rfl,_,_,_,_,_,hd⟩ := backRankCodes_canonical hc
  let b := rankOfCode [l,k,r,e,o,q,n,v]
  have roles := rank_roles l k r e o q n v hd
  have hp : pieceCount (InitialMaterial b) c .pawn ≤ 8 := by
    have h := count_le_list (InitialMaterial b) c .pawn ((List.finRange 8).map (fun x => (pawnHome c,x))) (by
      intro s hs
      rcases (init_occ b s c .pawn).mp hs with ⟨_,hk⟩|⟨hr,_⟩
      · exact (init_noPawn hb s.2 hk).elim
      · exact List.mem_map.mpr ⟨s.2,List.mem_finRange _,Prod.ext hr.symm rfl⟩)
    simpa using h
  have hq : pieceCount (InitialMaterial b) c .queen ≤ 1 := by
    apply count_le_list _ _ _ [(home c,q)]
    intro s hs
    rcases (init_occ b s c .queen).mp hs with ⟨hr,hk⟩|⟨_,hbad⟩
    · exact List.mem_singleton.mpr (Prod.ext hr ((roles s.2).2.2.2.1.mp hk))
    · contradiction
  have hr : pieceCount (InitialMaterial b) c .rook ≤ 2 := by
    apply count_le_list _ _ _ [(home c,l),(home c,r)]
    intro s hs
    rcases (init_occ b s c .rook).mp hs with ⟨hr,hk⟩|⟨_,hbad⟩
    · rcases (roles s.2).1.mp hk with h|h
      · exact List.mem_cons.mpr (Or.inl (Prod.ext hr h))
      · exact List.mem_cons.mpr (Or.inr (List.mem_singleton.mpr (Prod.ext hr h)))
    · contradiction
  have he : pieceCount (InitialMaterial b) c .bishop ≤ 2 := by
    apply count_le_list _ _ _ [(home c,e),(home c,o)]
    intro s hs
    rcases (init_occ b s c .bishop).mp hs with ⟨hr,hk⟩|⟨_,hbad⟩
    · rcases (roles s.2).2.2.1.mp hk with h|h
      · exact List.mem_cons.mpr (Or.inl (Prod.ext hr h))
      · exact List.mem_cons.mpr (Or.inr (List.mem_singleton.mpr (Prod.ext hr h)))
    · contradiction
  have hn : pieceCount (InitialMaterial b) c .knight ≤ 2 := by
    apply count_le_list _ _ _ [(home c,n),(home c,v)]
    intro s hs
    rcases (init_occ b s c .knight).mp hs with ⟨hr,hk⟩|⟨_,hbad⟩
    · rcases (roles s.2).2.2.2.2.mp hk with h|h
      · exact List.mem_cons.mpr (Or.inl (Prod.ext hr h))
      · exact List.mem_cons.mpr (Or.inr (List.mem_singleton.mpr (Prod.ext hr h)))
    · contradiction
  change PromotionBudget (InitialMaterial b) c
  unfold PromotionBudget
  omega

private theorem no_short_attack : ∀ x y : Fin 8,
    ¬ KingGeometry (7,x) (0,y) ∧ ¬ KnightGeometry (7,x) (0,y) ∧
    ¬ PawnControl (-1) (7,x) (0,y) ∧ ¬ PawnControl (-1) (6,x) (0,y) := by
  let _ (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance
  let _ (s t : Square) : Decidable (KnightGeometry s t) := by unfold KnightGeometry; infer_instance
  let _ (d : Int) (s t : Square) : Decidable (PawnControl d s t) := by unfold PawnControl; infer_instance
  decide

/-- Pour les seules géométries glissantes entre rangées 7 et 0,
 une case de la rangée 6 bloque nécessairement le rayon. Vérification
 finie sur 64 couples de colonnes, indépendante de la rangée des pièces. -/
private theorem sliding_block : ∀ x y : Fin 8,
    (RookGeometry (7,x) (0,y) ∨ BishopGeometry (7,x) (0,y)) →
    ∃ z : Fin 8, Between (7,x) (6,z) (0,y) := by
  let _ (s t : Square) : Decidable (RookGeometry s t) := by unfold RookGeometry; infer_instance
  let _ (s t : Square) : Decidable (BishopGeometry s t) := by unfold BishopGeometry; infer_instance
  let _ (s u t : Square) : Decidable (Between s u t) := by unfold Between Within; infer_instance
  decide

private theorem init_safe_black {b : BackRank} (hb : ValidBackRank b) : Safe (InitialMaterial b) .black := by
  refine ⟨init_king hb _, ?_⟩
  intro t ht ha
  have ht0 : t.1 = 0 := by
    rcases (init_occ b t .black .king).mp ht with ⟨hr,_⟩|⟨_,hbad⟩
    · exact hr
    · contradiction
  obtain ⟨s,p,hc,hctrl⟩ := ha
  rcases p with ⟨c,k⟩
  change c = .white at hc
  subst c
  have hs := (init_occ b s .white k).mp hctrl.1
  rcases s with ⟨sr,sx⟩; rcases t with ⟨tr,tx⟩
  change tr = 0 at ht0
  subst tr
  rcases hs with ⟨hs,hkind⟩|⟨hs,hkind⟩
  · change sr = 7 at hs; subst sr
    have hshort := no_short_attack sx tx
    have hslide (hg : RookGeometry (7,sx) (0,tx) ∨ BishopGeometry (7,sx) (0,tx))
        (hclear : Clear (InitialMaterial b) (7,sx) (0,tx)) : False := by
      obtain ⟨z,hz⟩ := sliding_block sx tx hg
      have he := hclear (6,z) hz
      simp [InitialMaterial] at he
    cases k
    · exact hshort.2.2.1 hctrl.2
    · exact hshort.2.1 hctrl.2
    · exact hslide (Or.inr hctrl.2.1) hctrl.2.2
    · exact hslide (Or.inl hctrl.2.1) hctrl.2.2
    · exact hslide hctrl.2.1 hctrl.2.2
    · exact hshort.1 hctrl.2
  · change sr = 6 at hs; subst sr; subst k
    exact (no_short_attack sx tx).2.2.2 hctrl.2

/-- Toutes les configurations initiales valides satisfont le domaine local. -/
theorem initial960_localDomain {b : BackRank} {p : Chess960.Position}
    (h : InitialPosition b p) : LocalDomain960 p := by
  refine ⟨?_,?_,?_,?_,?_,initial960_rightsCoherent h,?_⟩
  · rw [h.2.2.1]; exact init_king h.1
  · rw [h.2.2.1,h.2.2.2.1]; exact init_safe_black h.1
  · rw [h.2.2.1]; exact init_pawnRanks h.1
  · rw [h.2.2.1]; exact init_budget h.1
  · intro c; exact ⟨(h.2.1 c).1,(h.2.1 c).2.1⟩
  · intro d hd; rw [h.2.2.2.2.1] at hd; contradiction

/-- Toute position accessible depuis une rangée Chess960 valide est localement cohérente. -/
theorem fromStart960_localDomain {p : Chess960.Position} (h : ReachableFromStart960 p) : LocalDomain960 p := by
  obtain ⟨b,s,hi,hr⟩ := h
  exact reachable960_localDomain hr (initial960_localDomain hi)
end Chesslib.M00.ResidualProofs

namespace Chesslib.M00.ResidualProofs
/-- Ensemble fini des fonctions de rangée valides, et non de leurs seules
représentations en listes. L'égalité des fonctions est utilisée classiquement. -/
noncomputable def validRankSet : Finset BackRank := by
  classical
  exact (backRankCodes.map rankOfCode).toFinset

theorem mem_validRankSet (b : BackRank) : b ∈ validRankSet ↔ ValidBackRank b := by
  classical
  unfold validRankSet
  rw [List.mem_toFinset, List.mem_map]
  exact (validBackRank_iff_enumerated b).symm

/-- Cardinalité de l'ensemble exact des rangées valides. -/
theorem validRankSet_card : validRankSet.card = 960 := by
  classical
  unfold validRankSet
  have h : (backRankCodes.map rankOfCode).Nodup :=
    List.Nodup.map_on (fun _ ha _ hb he => rankOfCode_injective_on ha hb he) backRankCodes_nodup
  rw [List.toFinset_card_of_nodup h,List.length_map,backRankCodes_length]
end Chesslib.M00.ResidualProofs

#print axioms Chesslib.M00.ResidualProofs.backRankCodes_nodup
#print axioms Chesslib.M00.ResidualProofs.backRankCodes_canonical
#print axioms Chesslib.M00.ResidualProofs.rankOfCode_injective_on
#print axioms Chesslib.M00.ResidualProofs.enumeratedRanks_nodup
#print axioms Chesslib.M00.ResidualProofs.enumeratedRanks_card
#print axioms Chesslib.M00.ResidualProofs.initial960_localDomain
#print axioms Chesslib.M00.ResidualProofs.fromStart960_localDomain
#print axioms Chesslib.M00.ResidualProofs.mem_validRankSet
#print axioms Chesslib.M00.ResidualProofs.validRankSet_card
