import Article3Candidate
import ArticleOneTwoCandidate

/-!
# Domaine local et accessibilité orthodoxe
FIDE 3.10.3. Une position localement cohérente n’est pas nécessairement atteignable. Les contraintes locales ne remplacent pas la preuve d’une trajectoire depuis l’état initial. Les invariants de ce domaine sont démontrés ci-dessous pour la mécanique orthodoxe (v0.7).
-/
namespace Chesslib.M00.ArticleOneThreeV026
open Chesslib.M00 Chesslib.M00.Article3

-- 3.1.2/3.1.3: an attack on an enemy piece includes the king; Control is wider.
def AttacksEnemy (b : Material) (p : PieceView) (s t : Square) : Prop :=
  Control b p s t ∧ ∃ victim, b t = some victim ∧ victim.color = other p.color

-- 3.7.3.3–5, 3.10.3: necessary material conditions derived from initial inventory
-- and promotion rules; no claim that they suffice for historical legality.
noncomputable def pieceCount (b : Material) (c : Color) (k : Kind) : Nat := by
  classical
  exact (Finset.univ.filter (fun q : Square => b q = some ⟨c,k⟩)).card

def PromotionBudget (b : Material) (c : Color) : Prop :=
  pieceCount b c .pawn + (pieceCount b c .queen - 1) +
    (pieceCount b c .rook - 2) + (pieceCount b c .bishop - 2) +
    (pieceCount b c .knight - 2) ≤ 8

def PawnRankCoherent (b : Material) : Prop :=
  ∀ q c, b q = some ⟨c,.pawn⟩ → q.1 ≠ home .white ∧ q.1 ≠ home .black

-- 3.8.2.1: a home-square occupant is necessary, not proof it never moved.
def RightsCoherent (s : State) : Prop :=
  ∀ c w, s.rights c w → KingAt s.board c (kingHome c) ∧
    s.board (rookHome c w) = some ⟨c,.rook⟩

-- 3.7.3.1–2: verify local shape of last-double metadata, not actual event identity.
def DoubleCoherent (s : State) : Prop :=
  ∀ d, s.previousDouble = some d →
    d.color = other s.turn ∧ d.fromSquare.1 = pawnHome d.color ∧
    dc d.fromSquare d.toSquare = 0 ∧ dr d.fromSquare d.toSquare = 2 * forward d.color ∧
    s.board d.fromSquare = none ∧ s.board d.toSquare = some ⟨d.color,.pawn⟩ ∧
    Clear s.board d.fromSquare d.toSquare

def LocalDomain (s : State) : Prop :=
  (UniqueKings s.board ∧ Safe s.board (other s.turn)) ∧ PawnRankCoherent s.board ∧
    (∀ c, PromotionBudget s.board c) ∧ RightsCoherent s ∧ DoubleCoherent s

-- 3.10.1/2: legality on the explicitly guarded domain; no procedural authorization.
def DomainStep (s : State) (m : Move) (t : State) : Prop :=
  LocalDomain s ∧ LegalStep s m t ∧ LocalDomain t

-- 3.10.3: preserve exact orthodox origin; proving equivalence to normative reachability is open.
def DomainReachable (s : State) : Prop :=
  Relation.ReflTransGen (fun a b => ∃ m, DomainStep a m b) initialState s

theorem domain_step_is_legal {s t : State} {m : Move} (h : DomainStep s m t) : LegalStep s m t := h.2.1

theorem enemy_attack_controls {b : Material} {p : PieceView} {s t : Square}
    (h : AttacksEnemy b p s t) : Control b p s t := h.1

#print axioms domain_step_is_legal
#print axioms enemy_attack_controls
/-! ## Conservation des invariants (v0.7) — FIDE 3.7, 3.8 et 3.10.3. -/

/-- Une modification sans pion ne peut introduire de pion sur une rangée terminale. -/
theorem pawnRank_put_nonpawn {b : Material} (h : PawnRankCoherent b) (s : Square)
    (p : Option PieceView) (hp : ∀ c, p ≠ some ⟨c,.pawn⟩) : PawnRankCoherent (put b s p) := by
  intro q c hq
  by_cases e : q = s
  · subst q; rw [put_same] at hq; exact (hp c hq).elim
  · rw [put_other _ _ _ _ e] at hq; exact h q c hq

/-- Poser un pion n'est compatible avec l'invariant que sur une rangée intérieure. -/
theorem pawnRank_put_interior {b : Material} (h : PawnRankCoherent b) (s : Square)
    (p : Option PieceView) (hs : s.1 ≠ home .white ∧ s.1 ≠ home .black) : PawnRankCoherent (put b s p) := by
  intro q c hq
  by_cases e : q = s
  · subst q; exact hs
  · rw [put_other _ _ _ _ e] at hq; exact h q c hq

/-- Un pion qui subsiste après un coup ordinaire est un pion initial non promu. -/
theorem promotion_pawn_unchanged {p r : PieceView} {t : Square} {o : Option Promotion}
    (h : PromotionResult p t o r) (hr : r.kind = .pawn) : r = p ∧ t.1 ≠ pawnEnd p.color := by
  unfold PromotionResult at h
  split at h
  · obtain ⟨q,_,he⟩ := h
    rw [he] at hr
    cases q <;> contradiction
  · rename_i hn
    obtain ⟨_,he⟩ := h
    exact ⟨he, fun ht => hn ⟨by rw [← he]; exact hr,ht⟩⟩

/-- Un déplacement de pion vers l'avant ne peut aboutir sur sa propre rangée de départ des pièces. -/
theorem pawn_no_own_home (c : Color) (s t : Square)
    (h : dr s t = forward c ∨ dr s t = 2 * forward c) : t.1 ≠ home c := by
  intro ht
  have hs := s.1.isLt
  have hv := congrArg Fin.val ht
  cases c <;> simp [home,forward,dr] at h hv <;> omega

/-- Les deux seules amplitudes verticales d'un déplacement ordinaire de pion. -/
theorem pawn_ordinary_delta {b : Material} {p : PieceView} {s t : Square}
    (hp : p.kind = .pawn) (h : OrdinaryShape b p s t) :
    dr s t = forward p.color ∨ dr s t = 2 * forward p.color := by
  have hh := h.2.2.2
  rw [if_pos hp] at hh
  rcases hh with hf | hc
  · rcases hf.2.2 with h1 | h2
    · exact Or.inl h1
    · exact Or.inr h2.2.1
  · exact Or.inl hc.1.1

/-- Les effets matériels d'un coup ordinaire ne laissent aucun pion non promu sur une rangée terminale. -/
theorem ordinary_preserves_pawnRanks {b : Material} {p r : PieceView} {s t : Square} {o : Option Promotion}
    (hb : PawnRankCoherent b) (hm : OrdinaryShape b p s t) (hp : PromotionResult p t o r) :
    PawnRankCoherent (Relocate b s t r) := by
  have hclear := pawnRank_put_nonpawn hb s none (by intro c h; cases h)
  by_cases hr : r.kind = .pawn
  · obtain ⟨he,ht⟩ := promotion_pawn_unchanged hp hr
    have hpk : p.kind = .pawn := by rw [← he]; exact hr
    have hd := pawn_no_own_home p.color s t (pawn_ordinary_delta hpk hm)
    have hi : t.1 ≠ home .white ∧ t.1 ≠ home .black := by
      cases hc : p.color
      · exact ⟨by simpa [hc] using hd, by simpa [pawnEnd,hc,other,Side.other] using ht⟩
      · exact ⟨by simpa [pawnEnd,hc,other,Side.other] using ht, by simpa [hc] using hd⟩
    exact pawnRank_put_interior hclear t (some r) hi
  · exact pawnRank_put_nonpawn hclear t (some r) (by intro c h; exact hr (congrArg PieceView.kind (Option.some.inj h)))

/-- L'en passant se termine sur une rangée intérieure : la victime vient d'avancer de deux cases. -/
theorem ep_target_interior {st : State} {s t v : Square} (he : EpWitness st s t v) :
    t.1 ≠ home .white ∧ t.1 ≠ home .black := by
  rcases he with ⟨d,_,hc,hd,hf,_,hv,_,_,hs,_,_,ht,_⟩
  subst v
  have hh := ht.1
  have hrow := congrArg Fin.val hs
  have hfrom := congrArg Fin.val hf
  cases hturn : st.turn <;> simp [hturn,other,Side.other] at hc <;> rw [hc] at hfrom hv <;>
    simp [pawnHome,forward,dr,hturn] at hfrom hv hh <;>
    constructor <;> intro h <;> have hval := congrArg Fin.val h <;> simp [home] at hval <;> omega

/-- La prise en passant et le roque préservent, comme les coups ordinaires, les rangées terminales sans pion. -/
theorem material_preserves_pawnRanks {st : State} {m : Move} {b : Material}
    (hb : PawnRankCoherent st.board) (hm : MaterialStep st m b) : PawnRankCoherent b := by
  cases hm with
  | ordinary _ hs hp => exact ordinary_preserves_pawnRanks hb hs hp
  | @enPassant s t v hs he =>
    apply pawnRank_put_interior
    · apply pawnRank_put_nonpawn
      · apply pawnRank_put_nonpawn hb
        intro c h; cases h
      · intro c h; cases h
    · exact ep_target_interior he
  | castle _ _ _ _ _ _ =>
    apply pawnRank_put_nonpawn
    · apply pawnRank_put_nonpawn
      · apply pawnRank_put_nonpawn
        · apply pawnRank_put_nonpawn hb
          intro c h; cases h
        · intro c h; cases h
      · intro c h; cases h
    · intro c h; cases h

/-- La position initiale satisfait la contrainte des rangées terminales. -/
theorem initial_pawnRanks : PawnRankCoherent initialMaterial := by
  intro q c
  cases c
  · revert q; decide
  · revert q; decide

/-- L'invariant est donc vrai sur toute trajectoire orthodoxe, indépendamment de LocalDomain. -/
theorem reachable_pawnRanks {a b : State} (h : Reachable a b) (ha : PawnRankCoherent a.board) : PawnRankCoherent b.board := by
  induction h with
  | refl => exact ha
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact material_preserves_pawnRanks ih hm.2.1

theorem orthodox_pawnRanks {s : State} (h : OrthodoxReachable s) : PawnRankCoherent s.board :=
  reachable_pawnRanks h initial_pawnRanks

/-- Un double pas issu de la rangée initiale aboutit sur une rangée intérieure. -/
theorem double_target_interior (c : Color) (s t : Square)
    (hs : s.1 = pawnHome c) (hd : dr s t = 2 * forward c) :
    t.1 ≠ home .white ∧ t.1 ≠ home .black := by
  have hrow := congrArg Fin.val hs
  cases c <;> simp [pawnHome,forward,dr] at hrow hd <;>
    constructor <;> intro h <;> have hv := congrArg Fin.val h <;> simp [home] at hv <;> omega

/-- Le double pas ne peut être une capture diagonale ou une avance simple. -/
theorem ordinary_double_shape {b : Material} {p : PieceView} {s t : Square}
    (hp : p.kind = .pawn) (hm : OrdinaryShape b p s t) (hd : dr s t = 2 * forward p.color) :
    s.1 = pawnHome p.color ∧ dc s t = 0 ∧ Clear b s t := by
  have hh := hm.2.2.2
  rw [if_pos hp] at hh
  have hn : dr s t ≠ forward p.color := by
    intro h; rw [h] at hd
    cases hc : p.color <;> simp [forward,hc] at hd
  rcases hh with hf | hc
  · rcases hf.2.2 with h | h
    · exact (hn h).elim
    · exact ⟨h.1,hf.1,h.2.2⟩
  · exact (hn hc.1.1).elim

/-- Le dernier double pas, lorsqu'il existe dans l'état résultant, décrit le coup réellement joué.
L'ancien champ previousDouble n'est pas requis : il est remplacé ou effacé. -/
theorem legal_preserves_double {st next : State} {m : Move} (h : LegalStep st m next) : DoubleCoherent next := by
  intro d hd
  have hn := h.2.2.2.2.2.2
  have hturn := h.2.2.2.2.1
  rw [hd] at hn
  have hm := h.2.1
  clear h
  generalize hboard : next.board = b at hm ⊢
  clear hboard
  cases hm with
  | @ordinary s t o p r hc hs hp =>
    change (if _ then _ else _) at hn
    split at hn
    · rename_i hdouble
      have hd' := Option.some.inj hn
      subst d
      have he := Option.some.inj (hs.2.1.symm.trans hdouble.1)
      subst p
      have hg := ordinary_double_shape rfl hs hdouble.2
      have hi := double_target_interior _ _ _ hg.1 hdouble.2
      have hnot : ¬ (({color := st.turn, kind := Piece.pawn} : PieceView).kind = .pawn ∧ t.1 = pawnEnd st.turn) := by
        cases hcol : st.turn
        · exact fun hh => hi.2 (by simpa [pawnEnd,hcol,other,Side.other] using hh.2)
        · exact fun hh => hi.1 (by simpa [pawnEnd,hcol,other,Side.other] using hh.2)
      unfold PromotionResult at hp
      rw [if_neg hnot] at hp
      obtain ⟨_,hr⟩ := hp
      subst r
      refine ⟨?_,hg.1,hg.2.1,hdouble.2,relocate_src _ _ _ _ hs.1,relocate_dst _ _ _ _,?_⟩
      · rw [hturn,other_other]
      · intro u hu; rw [relocate_other _ _ _ _ _ hu.1 hu.2.1]; exact hg.2.2 u hu
    · contradiction
  | enPassant _ _ => contradiction
  | castle _ _ _ _ _ _ => contradiction

/-- Un coup qui ne consomme pas un droit conserve les pièces d'origine qui le justifient.
Il s'agit d'une conservation matérielle ; l'historique interdit déjà de recréer un droit perdu. -/
theorem material_preserves_rightHomes {st : State} {m : Move} {b : Material}
    (hm : MaterialStep st m b) (c : Color) (w : Wing)
    (hk : KingAt st.board c (kingHome c)) (hr : st.board (rookHome c w) = some ⟨c,.rook⟩)
    (hn : ¬ LeavesHome st m c w) : KingAt b c (kingHome c) ∧ b (rookHome c w) = some ⟨c,.rook⟩ := by
  cases hm with
  | @ordinary s t o p r hc hs hp =>
    have hsource (q : Square) (k : Kind) (hq : st.board q = some ⟨c,k⟩)
        (hhome : q = kingHome c ∨ q = rookHome c w) : q ≠ s := by
      intro he
      have heq := Option.some.inj (hs.2.1.symm.trans (he ▸ hq))
      have hcol := congrArg PieceView.color heq
      exact hn (Or.inl ⟨hc.symm.trans hcol, he ▸ hhome⟩)
    have hkt : kingHome c ≠ t := by
      intro he
      exact available_not_king hs.2.2.1 c (he ▸ hk)
    have hrt : rookHome c w ≠ t := by
      intro he; exact hn (Or.inr he.symm)
    unfold KingAt at hk ⊢
    exact ⟨by rw [relocate_other _ _ _ _ _ (hsource _ _ hk (Or.inl rfl)) hkt]; exact hk,
      by rw [relocate_other _ _ _ _ _ (hsource _ _ hr (Or.inr rfl)) hrt]; exact hr⟩
  | @enPassant s t v hs he =>
    obtain ⟨d,_,_,_,_,_,_,_,hv,_,_,_,_,ht⟩ := he
    have hkeep (q : Square) (k : Kind) (hq : st.board q = some ⟨c,k⟩) (hnp : k ≠ .pawn) :
        Relocate (put st.board v none) s t ⟨st.turn,.pawn⟩ q = some ⟨c,k⟩ := by
      have hqs : q ≠ s := by
        intro h; subst q; exact hnp (congrArg PieceView.kind (Option.some.inj (hq.symm.trans hs)))
      have hqt : q ≠ t := by intro h; subst q; rw [hq] at ht; contradiction
      have hqv : q ≠ v := by
        intro h; subst q; exact hnp (congrArg PieceView.kind (Option.some.inj (hq.symm.trans hv)))
      rw [relocate_other _ _ _ _ _ hqs hqt, put_other _ _ _ _ hqv]; exact hq
    exact ⟨hkeep _ _ hk (by decide), hkeep _ _ hr (by decide)⟩
  | @castle w' _ _ _ _ _ _ =>
    change ¬ st.turn = c at hn
    have hkeep (q : Square) (hq : q.1 = home c) :
        Relocate (Relocate st.board (kingHome st.turn) (kingTarget st.turn w') ⟨st.turn,.king⟩)
          (rookHome st.turn w') (kingTransit st.turn w') ⟨st.turn,.rook⟩ q = st.board q := by
      have hrow : home c ≠ home st.turn := by
        intro h; cases hc : c <;> cases ht : st.turn <;> simp [hc,ht,home] at h hn
      have hne (a : Square) (ha : a.1 = home st.turn) : q ≠ a := by
        intro h; exact hrow (hq.symm.trans ((congrArg Prod.fst h).trans ha))
      rw [relocate_other _ _ _ _ _ (hne _ rfl) (hne _ rfl), relocate_other _ _ _ _ _ (hne _ rfl) (hne _ rfl)]
    unfold KingAt at hk ⊢
    exact ⟨by rw [hkeep _ rfl]; exact hk, by rw [hkeep _ rfl]; exact hr⟩

/-- Tout droit encore présent après un coup est compatible avec le roi et la tour présents. -/
theorem legal_preserves_rightsCoherent {st next : State} {m : Move}
    (hs : RightsCoherent st) (h : LegalStep st m next) : RightsCoherent next := by
  intro c w hr
  obtain ⟨hold,hn⟩ := (h.2.2.2.2.2.1 c w).mp hr
  obtain ⟨hk,ht⟩ := hs c w hold
  exact material_preserves_rightHomes h.2.1 c w hk ht hn

/-- Les quatre droits de roque initiaux sont matériellement justifiés. -/
theorem initial_rightsCoherent : RightsCoherent initialState := by
  intro c w _
  cases c <;> cases w <;> constructor <;> rfl

/-- Aucun double pas ne précède le premier coup. -/
theorem initial_doubleCoherent : DoubleCoherent initialState := by
  intro d hd
  cases hd

/-- La cohérence des droits est conservée le long de toute trajectoire. -/
theorem reachable_rightsCoherent {a b : State} (h : Reachable a b) (ha : RightsCoherent a) : RightsCoherent b := by
  induction h with
  | refl => exact ha
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact legal_preserves_rightsCoherent ih hm

/-- Le champ du dernier double pas reste cohérent le long de toute trajectoire. -/
theorem reachable_doubleCoherent {a b : State} (h : Reachable a b) (ha : DoubleCoherent a) : DoubleCoherent b := by
  induction h with
  | refl => exact ha
  | tail _ hstep _ =>
    obtain ⟨m,hm⟩ := hstep
    exact legal_preserves_double hm

/-- Partie déjà démontrée du domaine local, sans le budget de promotion.
Les cinq contraintes ci-dessous ne sont pas supposées à l'arrivée. -/
theorem orthodox_reachable_partialDomain {s : State} (h : OrthodoxReachable s) :
    (UniqueKings s.board ∧ Safe s.board (other s.turn)) ∧ PawnRankCoherent s.board ∧
    RightsCoherent s ∧ DoubleCoherent s := by
  refine ⟨?_,orthodox_pawnRanks h,reachable_rightsCoherent h initial_rightsCoherent,
    reachable_doubleCoherent h initial_doubleCoherent⟩
  induction h with
  | refl => exact ⟨ArticleOneTwo.initial_unique_kings, ArticleOneTwo.initial_safe _⟩
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    have hs := legal_preserves_king_safety hm
    have ht := hm.2.2.2.2.1
    refine ⟨material_preserves_unique_kings ih.1 hm.2.1, ?_⟩
    rw [ht,other_other]
    exact hs

/-- Une trajectoire gardée par LocalDomain est toujours une trajectoire légale.
La réciproque exige encore la conservation du budget de promotion. -/
theorem domainReachable_implies_orthodox {s : State} (h : DomainReachable s) : OrthodoxReachable s := by
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact Relation.ReflTransGen.tail ih ⟨m,domain_step_is_legal hm⟩

/-- Le comptage d'une espèce de pièce varie exactement d'une unité si et
seulement si une mise à jour en ajoute ou en retire un exemplaire. -/
theorem pieceCount_put_balance (b : Material) (s : Square) (v : Option PieceView) (c : Color) (k : Kind) :
    pieceCount (put b s v) c k + (if b s = some ⟨c,k⟩ then 1 else 0) =
      pieceCount b c k + (if v = some ⟨c,k⟩ then 1 else 0) := by
  classical
  let f : Finset Square := Finset.univ.filter (fun q => b q = some ⟨c,k⟩)
  let g : Finset Square := Finset.univ.filter (fun q => put b s v q = some ⟨c,k⟩)
  have hmem : ∀ q, q ∈ f ↔ b q = some ⟨c,k⟩ := by intro q; simp [f]
  have hmem' : ∀ q, q ∈ g ↔ put b s v q = some ⟨c,k⟩ := by intro q; simp [g]
  have hcount : pieceCount b c k = f.card := rfl
  have hcount' : pieceCount (put b s v) c k = g.card := rfl
  rw [hcount,hcount']
  by_cases hnew : v = some ⟨c,k⟩
  · have hg : g = insert s (f.erase s) := by
      ext q
      rw [hmem',Finset.mem_insert,Finset.mem_erase,hmem]
      by_cases he : q = s
      · subst q; simp [put_same,hnew]
      · simp [he,put_other _ _ _ _ he]
    rw [hg,Finset.card_insert_of_not_mem (by simp)]
    by_cases hold : b s = some ⟨c,k⟩
    · have hm := (hmem s).mpr hold
      have hp : 0 < f.card := Finset.card_pos.mpr ⟨s,hm⟩
      rw [Finset.card_erase_of_mem hm]
      simp [hold,hnew]; omega
    · have hm : s ∉ f := fun h => hold ((hmem s).mp h)
      have he : f.erase s = f := by ext q; rw [Finset.mem_erase]; exact ⟨And.right,fun h => ⟨fun e => hm (e ▸ h),h⟩⟩
      simp [hold,hnew,he]
  · have hg : g = f.erase s := by
      ext q
      rw [hmem',Finset.mem_erase,hmem]
      by_cases he : q = s
      · subst q; simp [put_same,hnew]
      · simp [he,put_other _ _ _ _ he]
    rw [hg]
    by_cases hold : b s = some ⟨c,k⟩
    · have hm := (hmem s).mpr hold
      have hp : 0 < f.card := Finset.card_pos.mpr ⟨s,hm⟩
      rw [Finset.card_erase_of_mem hm]
      simp [hold,hnew]; omega
    · have hm : s ∉ f := fun h => hold ((hmem s).mp h)
      have he : f.erase s = f := by ext q; rw [Finset.mem_erase]; exact ⟨And.right,fun h => ⟨fun e => hm (e ▸ h),h⟩⟩
      simp [hold,hnew,he]

/-- Comptage exact après déplacement, y compris la capture d'une pièce sur la destination. -/
theorem pieceCount_relocate_balance (b : Material) (s t : Square) (r : PieceView) (hst : s ≠ t) (c : Color) (k : Kind) :
    pieceCount (Relocate b s t r) c k + (if b s = some ⟨c,k⟩ then 1 else 0) + (if b t = some ⟨c,k⟩ then 1 else 0) =
      pieceCount b c k + (if some r = some ⟨c,k⟩ then 1 else 0) := by
  have h1 := pieceCount_put_balance b s none c k
  have h2 := pieceCount_put_balance (put b s none) t (some r) c k
  rw [put_other _ _ _ _ (Ne.symm hst)] at h2
  simp at h1
  unfold Relocate
  omega

/-- La diminution de chacun des cinq effectifs non royaux préserve le budget. -/
theorem promotionBudget_mono_counts {a b : Material} {c : Color}
    (ha : PromotionBudget a c) (h : ∀ k, pieceCount b c k ≤ pieceCount a c k) : PromotionBudget b c := by
  have hp := h .pawn; have hq := h .queen; have hr := h .rook
  have hb := h .bishop; have hn := h .knight
  unfold PromotionBudget at *
  omega

/-- Une case disponible ne contient aucune pièce de la couleur qui joue. -/
theorem available_not_own {b : Material} {c : Color} {t : Square} (h : Available b c t) (k : Kind) : b t ≠ some ⟨c,k⟩ := by
  intro he
  rcases h with hn | ⟨p,hp,hc,_⟩
  · rw [he] at hn; contradiction
  · have hcol := congrArg PieceView.color (Option.some.inj (hp.symm.trans he))
    exact other_ne c (hc.symm.trans hcol)

/-- Déplacer une pièce sans changer sa nature ne peut augmenter aucun effectif,
quelle que soit la couleur comptée. -/
theorem relocate_same_count_le {b : Material} {s t : Square} {p : PieceView}
    (hst : s ≠ t) (hs : b s = some p) (c : Color) (k : Kind) :
    pieceCount (Relocate b s t p) c k ≤ pieceCount b c k := by
  have h := pieceCount_relocate_balance b s t p hst c k
  rw [hs] at h
  omega

/-- Le remplacement d'un pion par une pièce promue consomme un pion et ajoute
au plus une unité au surplus correspondant. Les captures n'augmentent pas le budget adverse. -/
theorem promotion_preserves_budget {b : Material} {s t : Square} {c : Color} {q : Promotion}
    (hst : s ≠ t) (hs : b s = some ⟨c,.pawn⟩) (ht : Available b c t)
    (d : Color) (hb : PromotionBudget b d) :
    PromotionBudget (Relocate b s t ⟨c,promoteKind q⟩) d := by
  by_cases hd : d = c
  · subst d
    have hh (k : Kind) := pieceCount_relocate_balance b s t ⟨c,promoteKind q⟩ hst c k
    have h (k : Kind) := hh k
    simp only [hs,available_not_own ht,if_false, Nat.add_zero,Option.some.injEq,PieceView.mk.injEq,true_and] at h
    have hp := h .pawn; have hq := h .queen; have hr := h .rook
    have hb' := h .bishop; have hn := h .knight
    unfold PromotionBudget at hb ⊢
    cases q <;> simp [promoteKind] at hp hq hr hb' hn ⊢ <;> omega
  · apply promotionBudget_mono_counts hb
    intro k
    have h := pieceCount_relocate_balance b s t ⟨c,promoteKind q⟩ hst d k
    have hne : c ≠ d := Ne.symm hd
    simp [hs,PieceView.mk.injEq,hne] at h
    omega

/-- Un coup ordinaire conserve le budget de promotion, indépendamment de la sécurité du roi. -/
theorem ordinary_preserves_budget {b : Material} {s t : Square} {p r : PieceView} {o : Option Promotion}
    (hm : OrdinaryShape b p s t) (hp : PromotionResult p t o r) (c : Color) (hb : PromotionBudget b c) :
    PromotionBudget (Relocate b s t r) c := by
  unfold PromotionResult at hp
  split at hp
  · rename_i hcond
    obtain ⟨q,_,he⟩ := hp
    subst r
    cases p with
    | mk col kind =>
      have hkind : kind = .pawn := hcond.1
      subst kind
      exact promotion_preserves_budget hm.1 hm.2.1 hm.2.2.1 c hb
  · obtain ⟨_,he⟩ := hp
    subst r
    exact promotionBudget_mono_counts hb (relocate_same_count_le hm.1 hm.2.1 c)

/-- Retirer une pièce ne peut augmenter aucun effectif. -/
theorem remove_count_le (b : Material) (s : Square) (c : Color) (k : Kind) :
    pieceCount (put b s none) c k ≤ pieceCount b c k := by
  have h := pieceCount_put_balance b s none c k
  simp at h
  omega

/-- Chaque effet matériel orthodoxe préserve le budget des deux couleurs. -/
theorem material_preserves_budget {st : State} {m : Move} {b : Material}
    (hm : MaterialStep st m b) (c : Color) (hb : PromotionBudget st.board c) : PromotionBudget b c := by
  cases hm with
  | ordinary _ hs hp => exact ordinary_preserves_budget hs hp c hb
  | @enPassant s t v hs he =>
    rcases he with ⟨d, _, hc, _, _, _, _, _, hv, _, _, _, _, ht⟩
    have hsv : s ≠ v := by
      intro h; subst s
      have hp := Option.some.inj (hs.symm.trans hv)
      exact other_ne _ (hc.symm.trans (congrArg PieceView.color hp).symm)
    have hst : s ≠ t := by intro h; subst t; rw [hs] at ht; contradiction
    have hs' : (put st.board v none) s = some ⟨st.turn,.pawn⟩ := by rw [put_other _ _ _ _ hsv]; exact hs
    exact promotionBudget_mono_counts (promotionBudget_mono_counts hb (remove_count_le _ v c))
      (relocate_same_count_le hst hs' c)
  | @castle w _ hk hr hl _ _ =>
    obtain ⟨h1,h2,h3,h4,_,_,_,_⟩ := castle_geometry _ w
    have hr' := relocate_other st.board (kingHome st.turn) (kingTarget st.turn w) (rookHome st.turn w) ⟨st.turn,.king⟩ h3 h4
    rw [hr] at hr'
    exact promotionBudget_mono_counts (promotionBudget_mono_counts hb (relocate_same_count_le h1 hk c))
      (relocate_same_count_le h2 hr' c)

/-- Inventaire initial : huit pions, une dame, deux tours, deux fous et deux cavaliers.
Les effectifs sont calculés sur les 64 cases par réduction dans le noyau. -/
theorem initial_promotionBudget (c : Color) : PromotionBudget initialMaterial c := by
  cases c <;> unfold PromotionBudget pieceCount <;> decide

/-- Chaque couleur conserve son budget de promotion sur toute trajectoire. -/
theorem reachable_promotionBudget {a b : State} (h : Reachable a b) (c : Color)
    (ha : PromotionBudget a.board c) : PromotionBudget b.board c := by
  induction h with
  | refl => exact ha
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact material_preserves_budget hm.2.1 c ih

/-- La position initiale satisfait toutes les contraintes du domaine local. -/
theorem initial_localDomain : LocalDomain initialState :=
  ⟨⟨ArticleOneTwo.initial_unique_kings, ArticleOneTwo.initial_safe _⟩,
    initial_pawnRanks, initial_promotionBudget, initial_rightsCoherent, initial_doubleCoherent⟩

/-- Invariance de LocalDomain sous les transitions légales orthodoxes.
Le domaine de sortie est une conclusion, et non un filtre supplémentaire. -/
theorem legal_preserves_localDomain {st next : State} {m : Move}
    (hs : LocalDomain st) (h : LegalStep st m next) : LocalDomain next := by
  refine ⟨⟨material_preserves_unique_kings hs.1.1 h.2.1, ?_⟩,
    material_preserves_pawnRanks hs.2.1 h.2.1,
    fun c => material_preserves_budget h.2.1 c (hs.2.2.1 c),
    legal_preserves_rightsCoherent hs.2.2.2.1 h, legal_preserves_double h⟩
  rw [h.2.2.2.2.1,other_other]
  exact legal_preserves_king_safety h

/-- Toute position atteignable depuis l'origine orthodoxe appartient au domaine local. -/
theorem orthodox_reachable_localDomain {s : State} (h : OrthodoxReachable s) : LocalDomain s := by
  induction h with
  | refl => exact initial_localDomain
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact legal_preserves_localDomain ih hm

/-- Sur une position du domaine, le garde de sortie ne restreint pas la légalité. -/
theorem domainStep_iff_legal {s t : State} {m : Move} (hs : LocalDomain s) :
    DomainStep s m t ↔ LegalStep s m t :=
  ⟨domain_step_is_legal,fun h => ⟨hs,h,legal_preserves_localDomain hs h⟩⟩

/-- Les deux définitions d'accessibilité depuis l'origine sont équivalentes.
Attention : ce théorème n'affirme pas que toute position localement cohérente
est atteignable, ni que LegalStep a déjà été certifié conforme à toute la FIDE. -/
theorem domainReachable_iff_orthodox {s : State} : DomainReachable s ↔ OrthodoxReachable s := by
  refine ⟨domainReachable_implies_orthodox,?_⟩
  intro h
  induction h with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    have hs := orthodox_reachable_localDomain (domainReachable_implies_orthodox ih)
    exact Relation.ReflTransGen.tail ih ⟨m,(domainStep_iff_legal hs).mpr hm⟩

end Chesslib.M00.ArticleOneThreeV026

