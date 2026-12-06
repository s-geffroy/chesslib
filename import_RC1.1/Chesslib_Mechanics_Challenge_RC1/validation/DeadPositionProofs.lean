import Chess960Closure

/-! # Certificats terminaux (v0.17)
Le domaine matériel est invariant et aucun mat n'est accessible. Les preuves
réutilisent les effets matériels, les certificats fermés et la géométrie existants.
-/
namespace Chesslib.M00.DeadProofs
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article5 Chesslib.M00.Chess960
set_option maxHeartbeats 4000000
set_option maxRecDepth 10000
set_option linter.unnecessarySeqFocus false

def parity (s : Square) : Nat := (s.1.val + s.2.val) % 2

def Orthogonal (s t : Square) : Prop :=
  ((dr s t).natAbs = 1 ∧ dc s t = 0) ∨ (dr s t = 0 ∧ (dc s t).natAbs = 1)

private theorem bishop_parity {s t : Square} (h : BishopGeometry s t) : parity s = parity t := by
  unfold BishopGeometry dr dc at h
  unfold parity
  omega

private theorem knight_parity {s t : Square} (h : KnightGeometry s t) : parity s ≠ parity t := by
  unfold KnightGeometry dr dc at h
  unfold parity
  omega

private theorem orthogonal_parity {s t : Square} (h : Orthogonal s t) : parity s ≠ parity t := by
  unfold Orthogonal dr dc at h
  unfold parity
  omega

private theorem orthogonal_king {s t : Square} (h : Orthogonal s t) : KingGeometry s t := by
  unfold Orthogonal at h
  refine ⟨?_,?_,?_⟩
  · intro e; subst t; simp [dr,dc] at h
  · rcases h with h|h <;> simp [h.1]
  · rcases h with h|h <;> simp [h.2]

private theorem orthogonal_escape (s k : Square) (hne : s ≠ k) (hfar : ¬ KingGeometry k s) :
    ∃ t : Square, Orthogonal s t ∧ t ≠ k ∧ ¬ KingGeometry k t := by
  have hfar' : (dr k s).natAbs > 1 ∨ (dc k s).natAbs > 1 := by
    unfold KingGeometry at hfar
    by_contra! h
    exact hfar ⟨Ne.symm hne,h.1,h.2⟩
  rcases s with ⟨r,c⟩
  rcases hfar' with hr|hc
  · let t : Square := (r, if c.val = 0 then ⟨1,by decide⟩ else ⟨c.val - 1,by omega⟩)
    have ht : Orthogonal (r,c) t := by
      unfold Orthogonal dr dc t
      split <;> simp_all <;> omega
    refine ⟨t,ht,?_,?_⟩
    · intro e; have he := congrArg Prod.fst e; change r = k.1 at he; simp [dr,he] at hr
    · intro hg; exact (Nat.not_lt_of_ge hg.2.1) hr
  · let t : Square := (if r.val = 0 then ⟨1,by decide⟩ else ⟨r.val - 1,by omega⟩, c)
    have ht : Orthogonal (r,c) t := by
      unfold Orthogonal dr dc t
      split <;> simp_all <;> omega
    refine ⟨t,ht,?_,?_⟩
    · intro e; have he := congrArg Prod.snd e; change c = k.2 at he; simp [dc,he] at hc
    · intro hg; exact (Nat.not_lt_of_ge hg.2.2) hc

/-- Tous les fous évoluent sur une même couleur, et aucune autre pièce non royale. -/
def BishopsOn (b : Material) (z : Nat) : Prop :=
  ∀ s p, b s = some p → p.kind = .king ∨ (p.kind = .bishop ∧ parity s = z)

/-- Au plus un cavalier, aucune autre pièce non royale. -/
def LoneKnight (b : Material) : Prop :=
  (∀ s p, b s = some p → p.kind = .king ∨ p.kind = .knight) ∧
  (∀ s t p q, b s = some p → b t = some q → p.kind = .knight → q.kind = .knight → s = t)

private theorem relocate_lift {b : Material} {s t : Square} {p : PieceView}
    (hs : b s = some p) (hne : s ≠ t) {q : Square} {v : PieceView}
    (hv : Relocate b s t p q = some v) :
    ∃ u, b u = some v ∧ (q = t ∧ u = s ∨ q = u ∧ q ≠ t ∧ q ≠ s) := by
  by_cases ht : q = t
  · subst q; rw [relocate_dst] at hv; cases hv
    exact ⟨s,hs,Or.inl ⟨rfl,rfl⟩⟩
  by_cases hq : q = s
  · subst q; rw [relocate_src _ _ _ _ hne] at hv; contradiction
  rw [relocate_other _ _ _ _ _ hq ht] at hv
  exact ⟨q,hv,Or.inr ⟨rfl,ht,hq⟩⟩

private theorem minor_ordinary_preserves {t : Square} {p r : PieceView}
    {o : Option Promotion} (hp : PromotionResult p t o r)
    (hk : p.kind ≠ .pawn) : r = p := by
  have hh : o = none ∧ r = p := by simpa [PromotionResult,hk] using hp
  exact hh.2

private theorem bishops_material {st : State} {m : Move} {b : Material} {z : Nat}
    (hb : BishopsOn st.board z) (h : MaterialStep st m b) : BishopsOn b z := by
  cases h with
  | ordinary hc hm hp =>
    rename_i src dst choice piece result
    have hk := hb _ _ hm.2.1
    have hn : piece.kind ≠ Piece.pawn := by
      rcases hk with h|h
      · rw [h]; decide
      · rw [h.1]; decide
    have hr := minor_ordinary_preserves hp hn
    subst result
    intro q v hv
    obtain ⟨u,hu,he⟩ := relocate_lift hm.2.1 hm.1 hv
    rcases hb u v hu with hvk|⟨hvb,hpar⟩
    · exact Or.inl hvk
    · refine Or.inr ⟨hvb,?_⟩
      rcases he with ⟨rfl,rfl⟩|⟨rfl,_,_⟩
      · have hvp : v = _ := Option.some.inj (hu.symm.trans hm.2.1)
        subst v
        have hg := hm.2.2.2
        simp [hvb,Control] at hg
        exact (bishop_parity hg.2.1).symm.trans hpar
      · exact hpar
  | enPassant hs _ => rcases hb _ _ hs with h|h <;> simp at h
  | castle _ _ hr _ _ _ => rcases hb _ _ hr with h|h <;> simp at h

private theorem knight_material {st : State} {m : Move} {b : Material}
    (hb : LoneKnight st.board) (h : MaterialStep st m b) : LoneKnight b := by
  cases h with
  | ordinary hc hm hp =>
    rename_i src dst choice piece result
    have hk := hb.1 _ _ hm.2.1
    have hn : piece.kind ≠ Piece.pawn := by rcases hk with h|h <;> rw [h] <;> decide
    have hr := minor_ordinary_preserves hp hn
    subst result
    refine ⟨?_,?_⟩
    · intro q v hv
      obtain ⟨u,hu,_⟩ := relocate_lift hm.2.1 hm.1 hv
      exact hb.1 u v hu
    · intro a b p q ha hbb hp hq
      obtain ⟨u,hu,heu⟩ := relocate_lift hm.2.1 hm.1 ha
      obtain ⟨v,hv,hev⟩ := relocate_lift hm.2.1 hm.1 hbb
      have he := hb.2 u v p q hu hv hp hq
      rcases heu with ⟨rfl,rfl⟩|⟨rfl,_,hne⟩ <;> rcases hev with ⟨rfl,rfl⟩|⟨rfl,_,hne'⟩
      · rfl
      · exact False.elim (hne' he.symm)
      · exact False.elim (hne he)
      · exact he
  | enPassant hs _ => rcases hb.1 _ _ hs with h|h <;> simp at h
  | castle _ _ hr _ _ _ => rcases hb.1 _ _ hr with h|h <;> simp at h

/-- Construction d'un déplacement du roi vers une case vide sûre. -/
private theorem king_escape {s : State} {q t : Square}
    (hu : UniqueKings s.board) (hq : KingAt s.board s.turn q)
    (hg : KingGeometry q t) (ht : s.board t = none)
    (ha : ¬ AttackedBy (Relocate s.board q t ⟨s.turn,.king⟩) (other s.turn) t) :
    LegalMove s (.ordinary q t none) := by
  let b := Relocate s.board q t ⟨s.turn,.king⟩
  let next : State := ⟨b,other s.turn,fun c w => s.rights c w ∧ ¬ LeavesHome s (.ordinary q t none) c w,none⟩
  have hs : OrdinaryShape s.board ⟨s.turn,.king⟩ q t := by
    exact ⟨hg.1,hq,Or.inl ht,by simpa [Control,hg] using hq⟩
  have hp : PromotionResult ⟨s.turn,.king⟩ t none ⟨s.turn,.king⟩ := by simp [PromotionResult]
  have huniq : UniqueKings b := ordinary_preserves_unique_kings hu hs hp
  have hkt : KingAt b s.turn t := relocate_dst _ _ _ _
  refine ⟨next,hu,MaterialStep.ordinary rfl hs hp,huniq,⟨huniq _,?_⟩,rfl,fun _ _ => Iff.rfl,?_⟩
  · intro u hku
    obtain ⟨v,hv,hvuniq⟩ := huniq s.turn
    have he : u = t := (hvuniq u hku).trans (hvuniq t hkt).symm
    subst u; exact ha
  · simp [NextDouble, next, show s.board q = some ⟨s.turn,.king⟩ from hq]

private theorem kings_far {s : State} {q k : Square}
    (hq : KingAt s.board s.turn q) (hk : KingAt s.board (other s.turn) k)
    (hs : Safe s.board (other s.turn)) : q ≠ k ∧ ¬ KingGeometry k q := by
  refine ⟨?_,?_⟩
  · intro e; subst k; unfold KingAt at hq hk
    have h := congrArg PieceView.color (Option.some.inj (hq.symm.trans hk))
    have hn : s.turn ≠ other s.turn := by cases s.turn <;> decide
    exact hn h
  · intro hg
    apply hs.2 k hk
    exact ⟨q,⟨s.turn,.king⟩,(other_other s.turn).symm,hq,king_geometry_symm hg⟩

private theorem king_location {b : Material} {q u : Square} {p : PieceView} {c : Color}
    (hu : UniqueKings b) (hk : KingAt b c q) (hp : b u = some p) (hc : p.color = c) (hkind : p.kind = .king) : u = q := by
  obtain ⟨v,hv,huniq⟩ := hu c
  have he : p = ⟨c,.king⟩ := by cases p; simp_all
  have hku : KingAt b c u := by unfold KingAt; rw [hp,he]
  exact (huniq u hku).trans (huniq q hk).symm

private theorem bishop_not_mate {s : State} {z : Nat} (hb : BishopsOn s.board z)
    (hs : Safe s.board (other s.turn)) : ¬ Checkmate s := by
  rintro ⟨hu,⟨q,hq,u,p,hc,hctrl⟩,hn⟩
  obtain ⟨k,hk,_⟩ := hu (other s.turn)
  obtain ⟨hne,hfar⟩ := kings_far hq hk hs
  have hp := hb u p hctrl.1
  have hz : parity q = z := by
    rcases hp with h|⟨h,hz⟩
    · have he := king_location hu hk hctrl.1 hc h
      subst u; exact False.elim (hfar (by simpa [Control,h] using hctrl.2))
    · have hg : BishopGeometry u q := (by simpa [h] using hctrl.2 : BishopGeometry u q ∧ Clear s.board u q).1
      exact (bishop_parity hg).symm.trans hz
  obtain ⟨t,ht,htk,htsafe⟩ := orthogonal_escape q k hne hfar
  have htg := orthogonal_king ht
  have hpar : parity t ≠ z := by intro he; exact orthogonal_parity ht (hz.trans he.symm)
  have hempty : s.board t = none := by
    cases he : s.board t with
    | none => rfl
    | some v =>
      rcases hb t v he with hv|⟨_,hv⟩
      · by_cases hcol : v.color = s.turn
        · exact False.elim (htg.1 (king_location hu hq he hcol hv).symm)
        · have hvcol : v.color = other s.turn := by
            revert hcol
            generalize v.color = a
            generalize s.turn = b
            cases a <;> cases b <;> decide
          exact False.elim (htk (king_location hu hk he hvcol hv))
      · exact False.elim (hpar hv)
  apply hn (.ordinary q t none)
  apply king_escape hu hq htg hempty
  rintro ⟨a,v,hvc,hv⟩
  obtain ⟨b,hb',he⟩ := relocate_lift hq htg.1 hv.1
  rcases he with ⟨hat,hbq⟩|⟨hab,_,_⟩
  · subst b; have hve := Option.some.inj (hb'.symm.trans hq)
    subst v; have hh : s.turn ≠ other s.turn := by cases s.turn <;> decide
    exact hh hvc
  · subst b
    rcases hb a v hb' with h|⟨h,hp⟩
    · have he := king_location hu hk hb' hvc h
      subst a; exact htsafe (by simpa [h] using hv.2)
    · have hg : BishopGeometry a t := (by simpa [h] using hv.2 : BishopGeometry a t ∧ Clear (Relocate s.board q t ⟨s.turn,.king⟩) a t).1
      exact hpar ((bishop_parity hg).symm.trans hp)

private theorem knight_not_orthogonal {u q t : Square} (hg : KnightGeometry u q)
    (ht : Orthogonal q t) : t ≠ u := by
  intro e; subst t
  unfold KnightGeometry dr dc at hg
  unfold Orthogonal dr dc at ht
  omega

private theorem knight_not_mate {s : State} (hb : LoneKnight s.board)
    (hs : Safe s.board (other s.turn)) : ¬ Checkmate s := by
  rintro ⟨hu,⟨q,hq,u,p,hc,hctrl⟩,hn⟩
  obtain ⟨k,hk,_⟩ := hu (other s.turn)
  obtain ⟨hne,hfar⟩ := kings_far hq hk hs
  have hp : p.kind = .knight := by
    rcases hb.1 u p hctrl.1 with h|h
    · have he := king_location hu hk hctrl.1 hc h
      subst u; exact False.elim (hfar (by simpa [h] using hctrl.2))
    · exact h
  have hg : KnightGeometry u q := by simpa [hp] using hctrl.2
  obtain ⟨t,ht,htk,htsafe⟩ := orthogonal_escape q k hne hfar
  have htg := orthogonal_king ht
  have htu := knight_not_orthogonal hg ht
  have hpar : parity t = parity u := by
    have h1 := knight_parity hg
    have h2 := orthogonal_parity ht
    have h3 : parity u < 2 := by unfold parity; omega
    have h4 : parity q < 2 := by unfold parity; omega
    have h5 : parity t < 2 := by unfold parity; omega
    omega
  have hempty : s.board t = none := by
    cases he : s.board t with
    | none => rfl
    | some v =>
      rcases hb.1 t v he with hv|hv
      · by_cases hcol : v.color = s.turn
        · exact False.elim (htg.1 (king_location hu hq he hcol hv).symm)
        · have hvcol : v.color = other s.turn := by
            revert hcol
            generalize v.color = a
            generalize s.turn = b
            cases a <;> cases b <;> decide
          exact False.elim (htk (king_location hu hk he hvcol hv))
      · exact False.elim (htu (hb.2 t u v p he hctrl.1 hv hp))
  apply hn (.ordinary q t none)
  apply king_escape hu hq htg hempty
  rintro ⟨a,v,hvc,hv⟩
  obtain ⟨b,hb',he⟩ := relocate_lift hq htg.1 hv.1
  rcases he with ⟨hat,hbq⟩|⟨hab,_,_⟩
  · subst b; have hve := Option.some.inj (hb'.symm.trans hq)
    subst v; have hh : s.turn ≠ other s.turn := by cases s.turn <;> decide
    exact hh hvc
  · subst b
    rcases hb.1 a v hb' with h|h
    · have he := king_location hu hk hb' hvc h
      subst a; exact htsafe (by simpa [h] using hv.2)
    · have he := hb.2 a u v p hb' hctrl.1 h hp
      subst a
      exact knight_parity (by simpa [h] using hv.2) hpar.symm

/-- Certificat orthodoxe : aucun mat n'est possible si le matériel est limité
aux rois et à des fous d'une même couleur de case. Inclut R+F contre R. -/
theorem bishopsOn_dead {s : State} {z : Nat} (hb : BishopsOn s.board z)
    (hs : Safe s.board (other s.turn)) : DeadPosition s := by
  let P : State → Prop := fun t => BishopsOn t.board z ∧ Safe t.board (other t.turn)
  have hc : ClosedRegion P := by
    intro a b m ha h
    refine ⟨bishops_material ha.1 h.2.1, ?_⟩
    rw [h.2.2.2.2.1,other_other]
    exact legal_preserves_king_safety h
  have hn : ∀ c t, P t → ¬ Mates c t := fun _ _ ht hm => bishop_not_mate ht.1 ht.2 hm.1
  exact ⟨certificate_no_mate hc ⟨hb,hs⟩ (hn .white),certificate_no_mate hc ⟨hb,hs⟩ (hn .black)⟩

/-- Certificat orthodoxe : deux rois et au plus un cavalier total. -/
theorem loneKnight_dead {s : State} (hb : LoneKnight s.board)
    (hs : Safe s.board (other s.turn)) : DeadPosition s := by
  let P : State → Prop := fun t => LoneKnight t.board ∧ Safe t.board (other t.turn)
  have hc : ClosedRegion P := by
    intro a b m ha h
    refine ⟨knight_material ha.1 h.2.1, ?_⟩
    rw [h.2.2.2.2.1,other_other]
    exact legal_preserves_king_safety h
  have hn : ∀ c t, P t → ¬ Mates c t := fun _ _ ht hm => knight_not_mate ht.1 ht.2 hm.1
  exact ⟨certificate_no_mate hc ⟨hb,hs⟩ (hn .white),certificate_no_mate hc ⟨hb,hs⟩ (hn .black)⟩

private theorem minor_no_rook {b : Material} (hb : (∃ z, BishopsOn b z) ∨ LoneKnight b)
    (s : Square) (c : Color) : b s ≠ some ⟨c,.rook⟩ := by
  intro h
  rcases hb with ⟨z,hb⟩|hb
  · rcases hb _ _ h with h|h <;> simp at h
  · rcases hb.1 _ _ h with h|h <;> simp at h

private theorem minor_no_pawn {b : Material} (hb : (∃ z, BishopsOn b z) ∨ LoneKnight b)
    (s : Square) (c : Color) : b s ≠ some ⟨c,.pawn⟩ := by
  intro h
  rcases hb with ⟨z,hb⟩|hb
  · rcases hb _ _ h with h|h <;> simp at h
  · rcases hb.1 _ _ h with h|h <;> simp at h

private theorem ordinary_to960 {p : Chess960.Position} {s t : Square} {o : Option Promotion}
    (h : LegalMove p.state (.ordinary s t o)) : LegalMove960 p (.ordinary s t o) := by
  obtain ⟨n,hn⟩ := h
  let q : Chess960.Position := ⟨{n with rights := fun c w => p.state.rights c w ∧ s ≠ ks c (p.origin c) ∧ s ≠ rs c (p.origin c) w ∧ t ≠ rs c (p.origin c) w},p.origin⟩
  exact ⟨q,hn.1,hn.2.1,hn.2.2.1,hn.2.2.2.1,hn.2.2.2.2.1,⟨rfl,fun _ _ => Iff.rfl⟩,hn.2.2.2.2.2.2⟩

private theorem minor960_mate_to_mate {p : Chess960.Position} (hb : (∃ z, BishopsOn p.state.board z) ∨ LoneKnight p.state.board)
    (h : Checkmate960 p) : Checkmate p.state := by
  refine ⟨h.1,(inCheck_iff_not_safe h.1).mpr h.2.1,?_⟩
  intro m hm
  cases m with
  | ordinary s t o => exact h.2.2 _ (ordinary_to960 hm)
  | enPassant s t =>
    obtain ⟨n,hn⟩ := hm
    have he := hn.2.1
    generalize heq : n.board = b at he
    cases he with
    | enPassant hs _ => exact minor_no_pawn hb s p.state.turn hs
  | castle w =>
    obtain ⟨n,hn⟩ := hm
    have he := hn.2.1
    generalize heq : n.board = b at he
    cases he with
    | castle _ _ hr _ _ _ => exact minor_no_rook hb _ _ hr

private theorem minor960_step {p q : Chess960.Position} {m : Move}
    (hb : (∃ z, BishopsOn p.state.board z) ∨ LoneKnight p.state.board)
    (h : LegalStep960 p m q) : MaterialStep p.state m q.state.board ∧ Safe q.state.board (other q.state.turn) := by
  cases m with
  | ordinary s t o =>
    refine ⟨h.2.1,?_⟩
    rw [h.2.2.2.2.1,other_other]; exact h.2.2.2.1
  | enPassant s t =>
    refine ⟨h.2.1,?_⟩
    rw [h.2.2.2.2.1,other_other]; exact h.2.2.2.1
  | castle w => exact False.elim (minor_no_rook hb _ _ h.1.2.2.2.2.2.1)

/-- Le même certificat vaut en Chess960 ; aucun roque n'est possible sans tour. -/
theorem bishopsOn960_dead {p : Chess960.Position} {z : Nat} (hb : BishopsOn p.state.board z)
    (hs : Safe p.state.board (other p.state.turn)) : DeadPosition960 p := by
  let P : Chess960.Position → Prop := fun q => BishopsOn q.state.board z ∧ Safe q.state.board (other q.state.turn)
  have hc : ∀ a b m, P a → LegalStep960 a m b → P b := by
    intro a b m ha h
    have he := minor960_step (Or.inl ⟨z,ha.1⟩) h
    exact ⟨bishops_material ha.1 he.1,he.2⟩
  have hn : ∀ c q, P q → ¬ (Checkmate960 q ∧ other q.state.turn = c) := by
    intro c q hq hm
    exact bishop_not_mate hq.1 hq.2 (minor960_mate_to_mate (Or.inl ⟨z,hq.1⟩) hm.1)
  exact ⟨certificate960_no_mate hc ⟨hb,hs⟩ (hn .white),certificate960_no_mate hc ⟨hb,hs⟩ (hn .black)⟩

/-- Deux rois et au plus un cavalier total : certificat Chess960. -/
theorem loneKnight960_dead {p : Chess960.Position} (hb : LoneKnight p.state.board)
    (hs : Safe p.state.board (other p.state.turn)) : DeadPosition960 p := by
  let P : Chess960.Position → Prop := fun q => LoneKnight q.state.board ∧ Safe q.state.board (other q.state.turn)
  have hc : ∀ a b m, P a → LegalStep960 a m b → P b := by
    intro a b m ha h
    have he := minor960_step (Or.inr ha.1) h
    exact ⟨knight_material ha.1 he.1,he.2⟩
  have hn : ∀ c q, P q → ¬ (Checkmate960 q ∧ other q.state.turn = c) := by
    intro c q hq hm
    exact knight_not_mate hq.1 hq.2 (minor960_mate_to_mate (Or.inr hq.1) hm.1)
  exact ⟨certificate960_no_mate hc ⟨hb,hs⟩ (hn .white),certificate960_no_mate hc ⟨hb,hs⟩ (hn .black)⟩

#print axioms bishopsOn_dead
#print axioms loneKnight_dead
#print axioms bishopsOn960_dead
#print axioms loneKnight960_dead
end Chesslib.M00.DeadProofs

namespace Chesslib.M00.DeadProofs
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article5 Chesslib.M00.Oracle Chesslib.M00.OracleMoves Chesslib.M00.TransitionProofs Chesslib.M00.ArticleOneTwo
set_option maxRecDepth 10000
set_option maxHeartbeats 8000000

local instance (s t : Square) : Decidable (KnightGeometry s t) := by unfold KnightGeometry; infer_instance
local instance (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance

def twoKnightsInput : Input := ⟨ofPieces [((0,0),⟨.black,.king⟩),((1,2),⟨.white,.king⟩),((2,2),⟨.white,.knight⟩),((2,1),⟨.white,.knight⟩)],.black,fun _ _ => false,none,fun _ => ⟨4,0,7⟩,false⟩

/-- Deux cavaliers suffisent à construire un mat, contrairement à un seul.
La position est un contre-exemple synthétique, sans preuve de rétroaccessibilité. -/
theorem two_knights_mate : Checkmate twoKnightsInput.state := by
  refine ⟨?_,?_,?_⟩
  · apply unique_from_locations (wk := (1,2)) (bk := (0,0)) <;> unfold KingAt <;> decide
  · refine ⟨(0,0),rfl,(2,1),⟨.white,.knight⟩,rfl,rfl,?_⟩
    change KnightGeometry (2,1) (0,0); decide
  · intro m
    rintro ⟨next,h⟩
    have hm := h.2.1
    have hs := h.2.2.2.1
    generalize he : next.board = b at hm hs
    cases hm with
    | ordinary hc hshape hp =>
      rename_i src dst choice p result
      have hsc : (twoKnightsInput.board src).map PieceView.color = some .black := by
        rw [show twoKnightsInput.board src = some p from hshape.2.1]; exact congrArg some hc
      have hsrc : ∀ s : Square, (twoKnightsInput.board s).map PieceView.color = some .black → s = (0,0) := by decide
      have heq := hsrc src hsc
      subst src
      have hpiece : p = ⟨.black,.king⟩ := Option.some.inj (hshape.2.1.symm.trans rfl)
      subst p
      have hg : KingGeometry (0,0) dst := by
        have hh := hshape.2.2.2; simp [Control] at hh; exact hh.2
      have hresult : result = ⟨.black,.king⟩ := by unfold PromotionResult at hp; simp at hp; exact hp.2
      subst result
      have ht : ∀ t : Square, KingGeometry (0,0) t → t = (0,1) ∨ t = (1,0) ∨ t = (1,1) := by decide
      apply hs.2 dst (relocate_dst _ _ _ _)
      rcases ht dst hg with rfl|rfl|rfl
      · exact ⟨(1,2),⟨.white,.king⟩,rfl,rfl,by change KingGeometry (1,2) (0,1); decide⟩
      · exact ⟨(2,2),⟨.white,.knight⟩,rfl,rfl,by change KnightGeometry (2,2) (1,0); decide⟩
      · exact ⟨(1,2),⟨.white,.king⟩,rfl,rfl,by change KingGeometry (1,2) (1,1); decide⟩
    | enPassant hsrcp _ =>
      rename_i src dst v
      have hn : ∀ s : Square, twoKnightsInput.board s ≠ some ⟨.black,.pawn⟩ := by decide
      exact hn _ hsrcp
    | castle hr _ _ _ _ _ => exact Bool.noConfusion hr

theorem two_knights_not_dead : ¬ DeadPosition twoKnightsInput.state := fun h => dead_excludes_mate h two_knights_mate
/-- Un demi-coup témoin : Cd5-b6# dans la même configuration minimale. -/
def beforeTwoKnights : State := ⟨ofPieces [((0,0),⟨.black,.king⟩),((1,2),⟨.white,.king⟩),((2,2),⟨.white,.knight⟩),((3,3),⟨.white,.knight⟩)],.white,fun _ _ => False,none⟩

theorem two_knights_mate_step : LegalStep beforeTwoKnights (.ordinary (3,3) (2,1) none) twoKnightsInput.state := by
  have hu : UniqueKings twoKnightsInput.state.board := two_knights_mate.1
  refine ⟨?_,?_,hu,?_,rfl,?_,?_⟩
  · apply unique_from_locations (wk := (1,2)) (bk := (0,0)) <;> unfold KingAt <;> decide
  · have hb : ∀ q : Square, Relocate beforeTwoKnights.board (3,3) (2,1) ⟨.white,.knight⟩ q = twoKnightsInput.state.board q := by decide
    rw [← funext hb]
    apply MaterialStep.ordinary (p := ⟨.white,.knight⟩) rfl
    · refine ⟨by decide,rfl,Or.inl rfl,?_⟩
      change _ ∧ KnightGeometry (3,3) (2,1)
      exact ⟨rfl,by decide⟩
    · simp [PromotionResult]
  · change Safe twoKnightsInput.state.board .white
    apply safe_at_known_king hu (k := (1,2))
    · rfl
    · rintro ⟨q,p,hc,hctrl⟩
      have hsc : (twoKnightsInput.board q).map PieceView.color = some .black := by rw [show twoKnightsInput.board q = some p from hctrl.1]; exact congrArg some hc
      have hsrc : ∀ s : Square, (twoKnightsInput.board s).map PieceView.color = some .black → s = (0,0) := by decide
      have he := hsrc q hsc
      subst q
      have hp : p = ⟨.black,.king⟩ := Option.some.inj (hctrl.1.symm.trans rfl)
      subst p
      have hh : ¬ KingGeometry (0,0) (1,2) := by decide
      exact hh hctrl.2
  · intro c w; change false = true ↔ False ∧ _; simp
  · simp [NextDouble,beforeTwoKnights,twoKnightsInput,Input.state,ofPieces]

theorem two_knights_mate_possible : Article5.MatePossible .white beforeTwoKnights := by
  exact ⟨twoKnightsInput.state,Relation.ReflTransGen.single ⟨_,two_knights_mate_step⟩,two_knights_mate,rfl⟩

#print axioms two_knights_mate_step
#print axioms two_knights_mate_possible
#print axioms two_knights_mate
#print axioms two_knights_not_dead
end Chesslib.M00.DeadProofs
namespace Chesslib.M00.DeadProofs
open Chesslib.M00 Chesslib.M00.Article3 Chesslib.M00.Article5 Chesslib.M00.Oracle Chesslib.M00.OracleMoves Chesslib.M00.ArticleOneTwo
set_option maxRecDepth 10000
set_option maxHeartbeats 8000000
local instance (s t : Square) : Decidable (KnightGeometry s t) := by unfold KnightGeometry; infer_instance
local instance (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance
local instance (s t : Square) : Decidable (RookGeometry s t) := by unfold RookGeometry; infer_instance
local instance (s t : Square) : Decidable (BishopGeometry s t) := by unfold BishopGeometry; infer_instance
local instance (f : Int) (s t : Square) : Decidable (PawnControl f s t) := by unfold PawnControl; infer_instance
local instance (a x b : Int) : Decidable (Within a x b) := by unfold Within; infer_instance
local instance (s u t : Square) : Decidable (Between s u t) := by unfold Between; infer_instance
local instance (b : Material) (s t : Square) : Decidable (Clear b s t) := by unfold Clear; infer_instance
local instance (b : Material) (p : PieceView) (s t : Square) : Decidable (Control b p s t) := by unfold Control; cases p.kind <;> infer_instance
local instance decSource (b : Material) (c : Color) (s t : Square) : Decidable (match b s with | none => False | some p => p.color = c ∧ Control b p s t) := by cases b s <;> infer_instance

-- Les deux rois et les cavaliers sont représentés sans droits de roque.
def branchState (bk : Square) (n : Option Square) (turn : Color) : State :=
  ⟨ofPieces ([((4,0),⟨.white,.king⟩),(bk,⟨.black,.king⟩),((0,2),⟨.white,.knight⟩)] ++
    n.toList.map (fun q => (q,⟨.white,.knight⟩))),turn,fun _ _ => False,none⟩
def branchRoot := branchState (1,0) (some (1,1)) .black
def branchCapture := branchState (1,1) none .white
def branchCooperate := branchState (2,0) (some (1,1)) .white
def branchMate := branchState (2,0) (some (3,2)) .black

private theorem branchRoot_unique : UniqueKings branchRoot.board := by
  apply unique_from_locations (wk := (4,0)) (bk := (1,0)) <;> unfold KingAt <;> decide
private theorem branchCapture_unique : UniqueKings branchCapture.board := by
  apply unique_from_locations (wk := (4,0)) (bk := (1,1)) <;> unfold KingAt <;> decide
private theorem branchCooperate_unique : UniqueKings branchCooperate.board := by
  apply unique_from_locations (wk := (4,0)) (bk := (2,0)) <;> unfold KingAt <;> decide
private theorem branchMate_unique : UniqueKings branchMate.board := by
  apply unique_from_locations (wk := (4,0)) (bk := (2,0)) <;> unfold KingAt <;> decide

private theorem branch_ordinary {a b : State} {src dst : Square} {p : PieceView}
    (hu : UniqueKings a.board) (hn : UniqueKings b.board) (hc : p.color = a.turn)
    (hg : OrdinaryShape a.board p src dst) (hpn : p.kind ≠ .pawn)
    (hb : b.board = Relocate a.board src dst p) (hs : Safe b.board a.turn)
    (ht : b.turn = other a.turn) (hr : ∀ c w, ¬ a.rights c w ∧ ¬ b.rights c w)
    (hd : b.previousDouble = none) : LegalStep a (.ordinary src dst none) b := by
  refine ⟨hu,?_,hn,hs,ht,?_,?_⟩
  · rw [hb]; apply MaterialStep.ordinary hc hg; simp [PromotionResult,hpn]
  · intro c w; constructor
    · intro h; exact False.elim ((hr c w).2 h)
    · intro h; exact False.elim ((hr c w).1 h.1)
  · have hh : a.board src ≠ some ⟨a.turn,.pawn⟩ := by
      intro h; have he := Option.some.inj (hg.2.1.symm.trans h); exact hpn (congrArg PieceView.kind he)
    simp [NextDouble,hh,hd]

theorem branch_capture_legal : LegalStep branchRoot (.ordinary (1,0) (1,1) none) branchCapture := by
  apply branch_ordinary (p := ⟨.black,.king⟩) branchRoot_unique branchCapture_unique rfl
  · refine ⟨by decide,rfl,Or.inr ⟨⟨.white,.knight⟩,rfl,rfl,by decide⟩,?_⟩
    change Control branchRoot.board ⟨.black,.king⟩ (1,0) (1,1); decide
  · decide
  · apply funext; have hh : ∀ s : Square, branchCapture.board s = Relocate branchRoot.board (1,0) (1,1) ⟨.black,.king⟩ s := by decide
    exact hh
  · apply safe_at_known_king branchCapture_unique (k := (1,1))
    · rfl
    · rw [attacked_iff_source]
      let hd : Decidable (∃ s : Square, match branchCapture.board s with | none => False | some p => p.color = other branchRoot.turn ∧ Control branchCapture.board p s (1,1)) := @Fintype.decidableExistsFintype Square _ (fun s => decSource branchCapture.board (other branchRoot.turn) s (1,1)) _
      exact @of_decide_eq_true _ (@instDecidableNot _ hd) rfl
  · rfl
  · intro c w; exact ⟨id,id⟩
  · rfl

theorem branch_cooperate_legal : LegalStep branchRoot (.ordinary (1,0) (2,0) none) branchCooperate := by
  apply branch_ordinary (p := ⟨.black,.king⟩) branchRoot_unique branchCooperate_unique rfl
  · refine ⟨by decide,rfl,Or.inl rfl,?_⟩
    change Control branchRoot.board ⟨.black,.king⟩ (1,0) (2,0); decide
  · decide
  · apply funext; have hh : ∀ s : Square, branchCooperate.board s = Relocate branchRoot.board (1,0) (2,0) ⟨.black,.king⟩ s := by decide
    exact hh
  · apply safe_at_known_king branchCooperate_unique (k := (2,0))
    · rfl
    · rw [attacked_iff_source]
      let hd : Decidable (∃ s : Square, match branchCooperate.board s with | none => False | some p => p.color = other branchRoot.turn ∧ Control branchCooperate.board p s (2,0)) := @Fintype.decidableExistsFintype Square _ (fun s => decSource branchCooperate.board (other branchRoot.turn) s (2,0)) _
      exact @of_decide_eq_true _ (@instDecidableNot _ hd) rfl
  · rfl
  · intro c w; exact ⟨id,id⟩
  · rfl

theorem branch_mate_legal : LegalStep branchCooperate (.ordinary (1,1) (3,2) none) branchMate := by
  apply branch_ordinary (p := ⟨.white,.knight⟩) branchCooperate_unique branchMate_unique rfl
  · refine ⟨by decide,rfl,Or.inl rfl,?_⟩
    change Control branchCooperate.board ⟨.white,.knight⟩ (1,1) (3,2); decide
  · decide
  · apply funext; have hh : ∀ s : Square, branchMate.board s = Relocate branchCooperate.board (1,1) (3,2) ⟨.white,.knight⟩ s := by decide
    exact hh
  · apply safe_at_known_king branchMate_unique (k := (4,0))
    · rfl
    · rw [attacked_iff_source]
      let hd : Decidable (∃ s : Square, match branchMate.board s with | none => False | some p => p.color = other branchCooperate.turn ∧ Control branchMate.board p s (4,0)) := @Fintype.decidableExistsFintype Square _ (fun s => decSource branchMate.board (other branchCooperate.turn) s (4,0)) _
      exact @of_decide_eq_true _ (@instDecidableNot _ hd) rfl
  · rfl
  · intro c w; exact ⟨id,id⟩
  · rfl

/-- Le choix défensif capture un cavalier, laissant une position morte. -/
theorem branch_capture_dead : DeadPosition branchCapture := by
  apply loneKnight_dead
  · refine ⟨?_,?_⟩
    · intro s p hp
      have hh : ∀ s : Square, (branchCapture.board s).map PieceView.kind = some .king ∨ (branchCapture.board s).map PieceView.kind = some .knight ∨ branchCapture.board s = none := by decide
      have he := hh s
      rw [hp] at he
      simpa using he
    · intro s t p q hp hq hpk hqk
      have hh : ∀ s : Square, (branchCapture.board s).map PieceView.kind = some .knight → s = (0,2) := by decide
      have hs := hh s (by rw [hp]; simp [hpk])
      have ht := hh t (by rw [hq]; simp [hqk])
      exact hs.trans ht.symm
  · exact branch_capture_legal.2.2.2.1

/-- Si le roi noir se dirige vers a6, Cc5# est un mat. -/
theorem branch_mate_checkmate : Checkmate branchMate := by
  refine ⟨branchMate_unique,?_,?_⟩
  · refine ⟨(2,0),rfl,(3,2),⟨.white,.knight⟩,rfl,rfl,?_⟩
    change KnightGeometry (3,2) (2,0); decide
  · intro m
    rintro ⟨next,h⟩
    have hm := h.2.1
    have hs := h.2.2.2.1
    generalize he : next.board = b at hm hs
    cases hm with
    | ordinary hc hshape hp =>
      rename_i src dst choice p result
      have hsc : (branchMate.board src).map PieceView.color = some .black := by
        rw [show branchMate.board src = some p from hshape.2.1]; exact congrArg some hc
      have hsrc : ∀ s : Square, (branchMate.board s).map PieceView.color = some .black → s = (2,0) := by decide
      have heq := hsrc src hsc
      subst src
      have hpiece : p = ⟨.black,.king⟩ := Option.some.inj (hshape.2.1.symm.trans rfl)
      subst p
      have hg : KingGeometry (2,0) dst := by
        have hh := hshape.2.2.2; simp [Control] at hh; exact hh.2
      have hresult : result = ⟨.black,.king⟩ := by unfold PromotionResult at hp; simp at hp; exact hp.2
      subst result
      have ht : ∀ t : Square, KingGeometry (2,0) t → t = (1,0) ∨ t = (1,1) ∨ t = (2,1) ∨ t = (3,0) ∨ t = (3,1) := by decide
      apply hs.2 dst (relocate_dst _ _ _ _)
      rcases ht dst hg with rfl|rfl|rfl|rfl|rfl
      · exact ⟨(0,2),⟨.white,.knight⟩,rfl,rfl,by change KnightGeometry (0,2) (1,0); decide⟩
      · exact ⟨(3,2),⟨.white,.knight⟩,rfl,rfl,by change KnightGeometry (3,2) (1,1); decide⟩
      · exact ⟨(0,2),⟨.white,.knight⟩,rfl,rfl,by change KnightGeometry (0,2) (2,1); decide⟩
      · exact ⟨(4,0),⟨.white,.king⟩,rfl,rfl,by change KingGeometry (4,0) (3,0); decide⟩
      · exact ⟨(4,0),⟨.white,.king⟩,rfl,rfl,by change KingGeometry (4,0) (3,1); decide⟩
    | enPassant hsrcp _ =>
      have hn : ∀ s : Square, branchMate.board s ≠ some ⟨.black,.pawn⟩ := by decide
      exact hn _ hsrcp
    | castle hr _ _ _ _ _ => exact hr

/-- Le mat est possible, mais les Noirs au trait possèdent une réponse
qui interdit tout mat futur. Toute stratégie blanche censée garantir le mat
contre toutes les réponses légales échouerait sur cette branche. Aucune
nouvelle définition de stratégie ou de mat forcé n'est introduite ici. -/
theorem possible_with_dead_reply : Article5.MatePossible .white branchRoot ∧
    (∃ m t, LegalStep branchRoot m t ∧ DeadPosition t) := by
  refine ⟨?_,⟨_,_,branch_capture_legal,branch_capture_dead⟩⟩
  exact ⟨branchMate,(Relation.ReflTransGen.single ⟨_,branch_cooperate_legal⟩).tail ⟨_,branch_mate_legal⟩,branch_mate_checkmate,rfl⟩

#print axioms branch_capture_legal
#print axioms branch_cooperate_legal
#print axioms branch_mate_legal
#print axioms branch_capture_dead
#print axioms branch_mate_checkmate
#print axioms possible_with_dead_reply
end Chesslib.M00.DeadProofs
