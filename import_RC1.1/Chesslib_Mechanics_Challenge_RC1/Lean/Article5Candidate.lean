import Article3Candidate

/-!
# Conditions terminales intrinsèques
FIDE 1.4–1.5, 5.1.1, 5.2.1–2. Le mat possible signifie qu’il existe une suite légale menant au mat, non que le joueur dispose d’une stratégie gagnante. Les déclarations et accords humains ont été exclus.
-/
namespace Chesslib.M00.Article5
open Chesslib.M00.Article3

/-- Le roi du joueur au trait est contrôlé par une pièce adverse. -/
def InCheck (s : State) : Prop :=
  ∃ q, KingAt s.board s.turn q ∧ AttackedBy s.board (other s.turn) q

/-- Aucun des coups du type Move ne satisfait la relation de légalité. -/
def NoLegalMove (s : State) : Prop := ∀ m, ¬ LegalMove s m

/-- Le roi au trait est en échec et ne dispose d’aucun coup légal. -/
def Checkmate (s : State) : Prop := UniqueKings s.board ∧ InCheck s ∧ NoLegalMove s

/-- Aucun coup légal sans échec du roi au trait. -/
def Stalemate (s : State) : Prop := UniqueKings s.board ∧ ¬ InCheck s ∧ NoLegalMove s

def Mates (c : Color) (s : State) : Prop := Checkmate s ∧ other s.turn = c

/-- Il existe une trajectoire abstraite menant à un mat par cette couleur. -/
def MatePossible (c : Color) (s : State) : Prop :=
  ∃ t, Reachable s t ∧ Mates c t

/-- Aucune des deux couleurs ne peut mater par une suite légale quelconque. Cela ne se réduit pas à un inventaire de pièces. -/
def DeadPosition (s : State) : Prop :=
  ¬ MatePossible .white s ∧ ¬ MatePossible .black s

-- Generic negative certificate: forward-closed region disjoint from the target.
/-- Ensemble d’états fermé pour tous les coups légaux ; utile pour prouver une impossibilité de mat. -/
def ClosedRegion (P : State → Prop) : Prop :=
  ∀ a b m, P a → LegalStep a m b → P b

theorem closed_reachable {P : State → Prop} (hc : ClosedRegion P)
    {a b : State} (ha : P a) (h : Reachable a b) : P b := by
  induction h with
  | refl => exact ha
  | tail _ hs ih =>
    obtain ⟨m, hm⟩ := hs
    exact hc _ _ m ih hm

theorem certificate_no_mate {P : State → Prop} {s : State} {c : Color}
    (hc : ClosedRegion P) (hs : P s) (hn : ∀ t, P t → ¬ Mates c t) :
    ¬ MatePossible c s := by
  intro h
  obtain ⟨t, ht, hm⟩ := h
  exact hn t (closed_reachable hc hs ht) hm

theorem mate_not_pat {s : State} (hm : Checkmate s) : ¬ Stalemate s := by
  intro hp
  exact hp.2.1 hm.2.1

theorem mate_possible_refl {s : State} {c : Color} (hm : Mates c s) : MatePossible c s := by
  exact ⟨s, Relation.ReflTransGen.refl, hm⟩

theorem dead_excludes_mate {s : State} (hd : DeadPosition s) : ¬ Checkmate s := by
  intro hm
  cases h : other s.turn with
  | white => exact hd.1 (mate_possible_refl ⟨hm, h⟩)
  | black => exact hd.2 (mate_possible_refl ⟨hm, h⟩)

theorem no_vacuous_opponent_branch {s : State} (h : NoLegalMove s) :
    ¬ (∃ m, LegalMove s m) := by
  rintro ⟨m, hm⟩
  exact h m hm

#print axioms closed_reachable
#print axioms certificate_no_mate
#print axioms mate_not_pat
#print axioms mate_possible_refl
#print axioms dead_excludes_mate
#print axioms no_vacuous_opponent_branch
end Chesslib.M00.Article5

namespace Chesslib.M00.Article5
open Chesslib.M00 Chesslib.M00.Article3

/-- Sous l'unicité des rois, échec et absence de sécurité sont équivalents. -/
theorem inCheck_iff_not_safe {s : State} (hu : UniqueKings s.board) :
    InCheck s ↔ ¬ Safe s.board s.turn := by
  classical
  constructor
  · rintro ⟨q,hk,ha⟩ hs
    exact hs.2 q hk ha
  · intro hn
    by_contra hc
    apply hn
    refine ⟨hu _, ?_⟩
    intro q hk ha
    exact hc ⟨q,hk,ha⟩

/-- Si aucun coup légal n'existe, toute trajectoire est vide. -/
theorem no_move_reachable_eq {s t : State} (hn : NoLegalMove s) (h : Reachable s t) : t = s := by
  induction h with
  | refl => rfl
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    subst_vars
    exact False.elim (hn m ⟨_,hm⟩)

/-- Mat et pat partitionnent les états sans coup légal, sous unicité des rois. -/
theorem no_move_iff_mate_or_pat {s : State} (hu : UniqueKings s.board) :
    NoLegalMove s ↔ Checkmate s ∨ Stalemate s := by
  classical
  constructor
  · intro h
    by_cases hc : InCheck s
    · exact Or.inl ⟨hu,hc,h⟩
    · exact Or.inr ⟨hu,hc,h⟩
  · rintro (h|h) <;> exact h.2.2

/-- Un pat est une position morte : aucune suite non vide ne part du pat. -/
theorem pat_is_dead {s : State} (h : Stalemate s) : DeadPosition s := by
  constructor <;> rintro ⟨t,ht,hm⟩ <;> have he := no_move_reachable_eq h.2.2 ht <;> subst t <;> exact h.2.1 hm.1.2.1

/-- La possibilité du mat se propage en remontant une trajectoire. -/
theorem mate_possible_predecessor {s t : State} {c : Color} (h : Reachable s t)
    (hm : MatePossible c t) : MatePossible c s := by
  obtain ⟨u,hu,hm⟩ := hm
  exact ⟨u,h.trans hu,hm⟩

/-- Une position morte reste morte le long des trajectoires abstraites. -/
theorem dead_reachable {s t : State} (h : Reachable s t) (hd : DeadPosition s) : DeadPosition t := by
  exact ⟨fun hm => hd.1 (mate_possible_predecessor h hm), fun hm => hd.2 (mate_possible_predecessor h hm)⟩

/-- Le certificat fermé est aussi nécessaire, en prenant l'ensemble des états atteignables.
Cette existence classique ne fournit pas un algorithme de construction du certificat. -/
theorem no_mate_iff_closed_certificate (s : State) (c : Color) :
    ¬ MatePossible c s ↔ ∃ P : State → Prop, ClosedRegion P ∧ P s ∧ (∀ t, P t → ¬ Mates c t) := by
  constructor
  · intro hn
    refine ⟨Reachable s, ?_, Relation.ReflTransGen.refl, ?_⟩
    · intro a b m ha hb
      exact ha.tail ⟨m,hb⟩
    · intro t ht hm
      exact hn ⟨t,ht,hm⟩
  · rintro ⟨P,hc,hs,hn⟩
    exact certificate_no_mate hc hs hn

/-- Les deux rois constituent tout le matériel présent. -/
def KingsOnly (b : Material) : Prop := ∀ q p, b q = some p → p.kind = .king

/-- La géométrie du roi est symétrique. -/
theorem king_geometry_symm {s t : Square} (h : KingGeometry s t) : KingGeometry t s := by
  have hr : dr t s = -dr s t := by unfold dr; omega
  have hc : dc t s = -dc s t := by unfold dc; omega
  exact ⟨Ne.symm h.1, by rw [hr, Int.natAbs_neg]; exact h.2.1, by rw [hc, Int.natAbs_neg]; exact h.2.2⟩

/-- Avec deux rois seuls, la sécurité du roi hors trait exclut un échec du roi au trait. -/
theorem kingsOnly_not_check {s : State} (hb : KingsOnly s.board)
    (hs : Safe s.board (other s.turn)) : ¬ InCheck s := by
  rintro ⟨q,hq,u,p,hc,hctrl⟩
  have hk := hb u p hctrl.1
  have hp : p = ⟨other s.turn,.king⟩ := by cases p; simp_all
  have hu : KingAt s.board (other s.turn) u := by unfold KingAt; rw [← hp]; exact hctrl.1
  have hg : KingGeometry u q := by simpa [hp, Control] using hctrl.2
  apply hs.2 u hu
  refine ⟨q,⟨s.turn,.king⟩, ?_, ?_⟩
  · exact (other_other s.turn).symm
  · exact ⟨hq,king_geometry_symm hg⟩

/-- Un effet matériel orthodoxe ne peut créer une pièce non royale à partir de deux rois seuls. -/
theorem material_preserves_kingsOnly {s : State} {m : Move} {b : Material}
    (hb : KingsOnly s.board) (h : MaterialStep s m b) : KingsOnly b := by
  cases h with
  | ordinary hc hm hp =>
    have hk := hb _ _ hm.2.1
    have hr := (promotion_king_iff hp).mpr hk
    intro q p hq
    rename_i src dst choice piece result
    by_cases hd : q = dst
    · subst q; rw [relocate_dst] at hq; cases hq; exact hr
    by_cases hs : q = src
    · subst q; rw [relocate_src _ _ _ _ hm.1] at hq; contradiction
    rw [relocate_other _ _ _ _ _ hs hd] at hq
    exact hb q p hq
  | enPassant hs he => exact False.elim (by have hh := hb _ _ hs; cases hh)
  | castle hr hk hrook hc hs ht => exact False.elim (by have hh := hb _ _ hrook; cases hh)

/-- Certificat concret, fermé par les coups légaux, pour deux rois seuls.
La sécurité du roi hors trait est une hypothèse nécessaire du domaine local. -/
theorem kingsOnly_dead {s : State} (hb : KingsOnly s.board)
    (hs : Safe s.board (other s.turn)) : DeadPosition s := by
  let P : State → Prop := fun t => KingsOnly t.board ∧ Safe t.board (other t.turn)
  have hc : ClosedRegion P := by
    intro a b m ha h
    refine ⟨material_preserves_kingsOnly ha.1 h.2.1, ?_⟩
    rw [h.2.2.2.2.1, other_other]
    exact legal_preserves_king_safety h
  have hn : ∀ c t, P t → ¬ Mates c t := by
    intro c t ht hm
    exact kingsOnly_not_check ht.1 ht.2 hm.1.2.1
  exact ⟨certificate_no_mate hc ⟨hb,hs⟩ (hn .white),certificate_no_mate hc ⟨hb,hs⟩ (hn .black)⟩
end Chesslib.M00.Article5
