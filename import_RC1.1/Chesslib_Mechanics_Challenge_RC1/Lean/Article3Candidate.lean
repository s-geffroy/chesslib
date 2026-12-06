import FoundationsCandidate
import Chess.Basic

/-!
# Mécanique orthodoxe : pièces, déplacements et transitions
Réemploi direct de RC1. FIDE 2023, articles 1–3. Les effets matériels sont séparés des contraintes de légalité. La relation abstraite ne décide pas si une partie déjà terminée peut continuer. Les preuves et la fidélité normative restent à qualifier.
-/
namespace Chesslib.M00.Article3
open Chesslib.M00

/-- Deux couleurs distinctes. Alias du type `Side` de Chess.lean (Apache-2.0),
plutôt qu'une seconde définition des mêmes constructeurs. -/
abbrev Color := _root_.Side
/-- Les six types de pièces orthodoxes. Alias du type `Piece` de Chess.lean.
La représentation bornée des cases et les droits historiques restent propres
au modèle relationnel de RC1. -/
abbrev Kind := _root_.Piece
/-- Les quatre promotions permises ; roi et pion sont exclus. -/
inductive Promotion where
  | queen | rook | bishop | knight
  deriving DecidableEq, Repr
inductive Wing where
  | short | long
  deriving DecidableEq, Repr
structure PieceView where
  color : Color
  kind : Kind
  deriving DecidableEq, Repr
abbrev Material := Board PieceView

/-- Changement de couleur : réutilisation directe de Chess.lean. -/
abbrev other : Color → Color := _root_.Side.other

def forward : Color → Int
  | .white => -1
  | .black => 1

def home : Color → Fin 8
  | .white => 7
  | .black => 0

def pawnHome : Color → Fin 8
  | .white => 6
  | .black => 1

def pawnEnd (c : Color) : Fin 8 := home (other c)
def promoteKind : Promotion → Kind
  | .queen => .queen
  | .rook => .rook
  | .bishop => .bishop
  | .knight => .knight

-- Collinearity and bounding box, with strict exclusion of both endpoints.
/-- Appartenance à un intervalle fermé, indépendamment de son orientation. -/
def Within (a x b : Int) : Prop := (a ≤ x ∧ x ≤ b) ∨ (b ≤ x ∧ x ≤ a)
/-- Case strictement intermédiaire, colinéaire et comprise entre les extrémités. -/
def Between (s u t : Square) : Prop :=
  u ≠ s ∧ u ≠ t ∧ dr s u * dc s t = dc s u * dr s t ∧
  Within (s.1.val : Int) (u.1.val : Int) (t.1.val : Int) ∧
  Within (s.2.val : Int) (u.2.val : Int) (t.2.val : Int)

/-- Toutes les cases strictement intermédiaires sont vides. -/
def Clear (b : Material) (s t : Square) : Prop :=
  ∀ u, Between s u t → b u = none

/-- Contrôle géométrique avec obstacles, indépendant du clouage et de la possibilité légale de jouer. Inclut les cases occupées par une pièce amie ; ne pas confondre avec une capture autorisée. -/
def Control (b : Material) (p : PieceView) (s t : Square) : Prop :=
  b s = some p ∧ (match p.kind with
  | .king => KingGeometry s t
  | .knight => KnightGeometry s t
  | .rook => RookGeometry s t ∧ Clear b s t
  | .bishop => BishopGeometry s t ∧ Clear b s t
  | .queen => (RookGeometry s t ∨ BishopGeometry s t) ∧ Clear b s t
  | .pawn => PawnControl (forward p.color) s t)

-- Control includes empty and friendly-occupied targets; normative capture does not.
/-- Il existe une pièce de la couleur indiquée contrôlant la case. -/
def AttackedBy (b : Material) (c : Color) (t : Square) : Prop :=
  ∃ s p, p.color = c ∧ Control b p s t

def KingAt (b : Material) (c : Color) (s : Square) : Prop := b s = some ⟨c, .king⟩
def UniqueKings (b : Material) : Prop := ∀ c, ∃! s, KingAt b c s
/-- Un unique roi de cette couleur existe et aucune pièce adverse ne contrôle sa case. -/
def Safe (b : Material) (c : Color) : Prop :=
  (∃! s, KingAt b c s) ∧ ∀ s, KingAt b c s → ¬ AttackedBy b (other c) s

def EnemyNonKing (b : Material) (c : Color) (t : Square) : Prop :=
  ∃ p, b t = some p ∧ p.color = other c ∧ p.kind ≠ .king

/-- La destination est vide ou contient une pièce adverse autre que le roi. -/
def Available (b : Material) (c : Color) (t : Square) : Prop :=
  b t = none ∨ EnemyNonKing b c t

/-- Vide la case de départ puis pose la pièce sur la destination. -/
def Relocate (b : Material) (s t : Square) (p : PieceView) : Material :=
  put (put b s none) t (some p)

structure DoubleAdvance where
  color : Color
  fromSquare : Square
  toSquare : Square
  deriving DecidableEq, Repr
/-- Échiquier, trait, droits de roque historiques et dernier double pas de pion. Le compteur et la trajectoire figurent dans un modèle séparé. -/
structure State where
  board : Material
  turn : Color
  rights : Color → Wing → Prop
  previousDouble : Option DoubleAdvance

/-- Coup ordinaire, prise en passant ou roque. La promotion est une donnée du coup ordinaire. -/
inductive Move where
  | ordinary (src dst : Square) (promotion : Option Promotion)
  | enPassant (src dst : Square)
  | castle (wing : Wing)
  deriving DecidableEq, Repr

def kingHome (c : Color) : Square := (home c, 4)
def rookHome (c : Color) (w : Wing) : Square := (home c, match w with | .short => 7 | .long => 0)
def kingTransit (c : Color) (w : Wing) : Square := (home c, match w with | .short => 5 | .long => 3)
def kingTarget (c : Color) (w : Wing) : Square := (home c, match w with | .short => 6 | .long => 2)

/-- Avance sans capture : un pas, ou deux depuis la rangée initiale si le chemin est libre. -/
def PawnForward (b : Material) (c : Color) (s t : Square) : Prop :=
  dc s t = 0 ∧ b t = none ∧
  (dr s t = forward c ∨
    (s.1 = pawnHome c ∧ dr s t = 2 * forward c ∧ Clear b s t))

/-- Vérifie occupation et géométrie, sans vérifier la sécurité finale du roi. -/
def OrdinaryShape (b : Material) (p : PieceView) (s t : Square) : Prop :=
  s ≠ t ∧ b s = some p ∧ Available b p.color t ∧
  (if p.kind = .pawn then PawnForward b p.color s t ∨
    (PawnControl (forward p.color) s t ∧ EnemyNonKing b p.color t)
   else Control b p s t)

/-- Sur la dernière rangée, le pion devient immédiatement une des quatre pièces permises ; sinon aucune promotion. -/
def PromotionResult (p : PieceView) (t : Square) (choice : Option Promotion)
    (result : PieceView) : Prop :=
  if p.kind = .pawn ∧ t.1 = pawnEnd p.color then
    ∃ q, choice = some q ∧ result = ⟨p.color, promoteKind q⟩
  else choice = none ∧ result = p

/-- Le dernier coup doit être un double pas adverse cohérent ; la victime est à côté du pion et la destination diagonale est vide. -/
def EpWitness (st : State) (s t v : Square) : Prop :=
  ∃ d, st.previousDouble = some d ∧ d.color = other st.turn ∧
    d.toSquare = v ∧ d.fromSquare.1 = pawnHome d.color ∧
    dc d.fromSquare v = 0 ∧ dr d.fromSquare v = 2 * forward d.color ∧
    st.board d.fromSquare = none ∧ st.board v = some ⟨d.color, .pawn⟩ ∧
    s.1 = v.1 ∧ (dc s v).natAbs = 1 ∧ t.2 = v.2 ∧
    PawnControl (forward st.turn) s t ∧ st.board t = none

-- Only the material effect. No recursion through legality in Control.
/-- Effet du coup sur les pièces seulement. Le roque exige notamment la sécurité initiale et de transit. -/
inductive MaterialStep : State → Move → Material → Prop where
  | ordinary {st s t choice p result} :
      p.color = st.turn → OrdinaryShape st.board p s t →
      PromotionResult p t choice result →
      MaterialStep st (.ordinary s t choice) (Relocate st.board s t result)
  | enPassant {st s t v} :
      st.board s = some ⟨st.turn, .pawn⟩ → EpWitness st s t v →
      MaterialStep st (.enPassant s t)
        (Relocate (put st.board v none) s t ⟨st.turn, .pawn⟩)
  | castle {st w} :
      st.rights st.turn w →
      KingAt st.board st.turn (kingHome st.turn) →
      st.board (rookHome st.turn w) = some ⟨st.turn, .rook⟩ →
      Clear st.board (kingHome st.turn) (rookHome st.turn w) →
      Safe st.board st.turn →
      Safe (Relocate st.board (kingHome st.turn) (kingTransit st.turn w)
        ⟨st.turn, .king⟩) st.turn →
      MaterialStep st (.castle w)
        (Relocate (Relocate st.board (kingHome st.turn) (kingTarget st.turn w)
          ⟨st.turn, .king⟩) (rookHome st.turn w) (kingTransit st.turn w)
          ⟨st.turn, .rook⟩)

-- Rights are never created by returning to a home square, including promoted rooks.
/-- Détecte les événements supprimant un droit de roque orthodoxe. Un droit perdu ne renaît jamais. -/
def LeavesHome (st : State) (m : Move) (c : Color) (w : Wing) : Prop :=
  match m with
  | .ordinary s t _ =>
      (st.turn = c ∧ (s = kingHome c ∨ s = rookHome c w)) ∨ t = rookHome c w
  | .enPassant _ _ => False
  | .castle _ => st.turn = c

/-- Enregistre uniquement le double pas du coup courant ; tout autre coup efface cette possibilité. -/
def NextDouble (st : State) (m : Move) (d : Option DoubleAdvance) : Prop :=
  match m with
  | .ordinary s t _ =>
      if st.board s = some ⟨st.turn, .pawn⟩ ∧ dr s t = 2 * forward st.turn then
        d = some ⟨st.turn, s, t⟩ else d = none
  | _ => d = none

/-- Relation de transition : effet matériel, unicité des rois, sécurité du roi du joueur, changement du trait et mise à jour exacte des droits. -/
def LegalStep (st : State) (m : Move) (next : State) : Prop :=
  UniqueKings st.board ∧ MaterialStep st m next.board ∧
  UniqueKings next.board ∧ Safe next.board st.turn ∧
  next.turn = other st.turn ∧
  (∀ c w, next.rights c w ↔ st.rights c w ∧ ¬ LeavesHome st m c w) ∧
  NextDouble st m next.previousDouble

/-- Un coup est légal s’il existe un état résultant satisfaisant la relation. -/
def LegalMove (st : State) (m : Move) : Prop := ∃ next, LegalStep st m next

/-- Accessibilité par une suite finie de coups abstraits, éventuellement vide. -/
def Reachable (initial : State) (st : State) : Prop :=
  Relation.ReflTransGen (fun a b => ∃ m, LegalStep a m b) initial st

def backRankKind (f : Fin 8) : Kind :=
  match f.val with
  | 0 => .rook
  | 1 => .knight
  | 2 => .bishop
  | 3 => .queen
  | 4 => .king
  | 5 => .bishop
  | 6 => .knight
  | _ => .rook

def initialMaterial (s : Square) : Option PieceView :=
  if s.1 = home .white then some ⟨.white, backRankKind s.2⟩
  else if s.1 = home .black then some ⟨.black, backRankKind s.2⟩
  else if s.1 = pawnHome .white then some ⟨.white, .pawn⟩
  else if s.1 = pawnHome .black then some ⟨.black, .pawn⟩
  else none

/-- Position orthodoxe initiale, trait aux Blancs, quatre droits de roque, aucune prise en passant disponible. -/
def initialState : State := ⟨initialMaterial, .white, fun _ _ => True, none⟩

def OrthodoxReachable (st : State) : Prop := Reachable initialState st

-- Proof obligations: qualification of initial state; invariants for coherent rights and
-- last-double witness; prove equivalence of castling transit guard to FIDE;
-- prove compatibility with upstream types/functions on qualified domain.
theorem rights_monotone {st next : State} {m : Move} (h : LegalStep st m next)
    (c : Color) (w : Wing) : next.rights c w → st.rights c w := by
  intro hr
  exact ((h.2.2.2.2.2.1 c w).mp hr).1

theorem legal_preserves_king_safety {st next : State} {m : Move}
    (h : LegalStep st m next) : Safe next.board st.turn := by
  exact h.2.2.2.1

theorem legal_requires_unique_kings {st next : State} {m : Move}
    (h : LegalStep st m next) : UniqueKings st.board ∧ UniqueKings next.board := by
  exact ⟨h.1, h.2.2.1⟩

#print axioms rights_monotone
#print axioms legal_preserves_king_safety
#print axioms legal_requires_unique_kings

/-! ## Qualification mécanique v0.5 : preuves et exemples vérifiés. -/

/-- Alterner deux fois la couleur restitue la couleur initiale. -/
theorem other_other (c : Color) : other (other c) = c := by cases c <;> rfl
/-- La couleur adverse est différente de la couleur du joueur. -/
theorem other_ne (c : Color) : other c ≠ c := by cases c <;> decide

/-- La destination contient exactement la pièce résultante. -/
theorem relocate_dst (b : Material) (s t : Square) (p : PieceView) : Relocate b s t p t = some p := by
  unfold Relocate; exact put_same _ _ _
/-- Pour deux cases distinctes, la case de départ devient vide. -/
theorem relocate_src (b : Material) (s t : Square) (p : PieceView) (h : s ≠ t) : Relocate b s t p s = none := by
  unfold Relocate; rw [put_other _ _ _ _ h, put_same]
/-- Toutes les cases autres que le départ et l’arrivée sont inchangées. -/
theorem relocate_other (b : Material) (s t u : Square) (p : PieceView) (hs : u ≠ s) (ht : u ≠ t) : Relocate b s t p u = b u := by
  unfold Relocate; rw [put_other _ _ _ _ ht, put_other _ _ _ _ hs]

/-- Une destination autorisée pour un coup ordinaire ne contient aucun roi (FIDE 1.4.1). -/
theorem available_not_king {b : Material} {c : Color} {t : Square} (h : Available b c t) (d : Color) : ¬ KingAt b d t := by
  intro hk
  unfold KingAt at hk
  rcases h with h | ⟨p, hp, _, hn⟩
  · rw [hk] at h; contradiction
  · rw [hk] at hp
    have he := Option.some.inj hp
    cases he
    exact hn rfl

/-- Une promotion ne crée ni ne supprime de roi. -/
theorem promotion_king_iff {p r : PieceView} {t : Square} {choice : Option Promotion} (h : PromotionResult p t choice r) : r.kind = .king ↔ p.kind = .king := by
  unfold PromotionResult at h
  split at h
  · rename_i hp
    rcases h with ⟨q, _, hr⟩
    subst r
    cases q <;> simp [promoteKind, hp.1]
  · rcases h with ⟨_, hr⟩
    subst r; rfl

/-- La pièce résultante conserve la couleur de la pièce d’origine. -/
theorem promotion_color {p r : PieceView} {t : Square} {choice : Option Promotion} (h : PromotionResult p t choice r) : r.color = p.color := by
  unfold PromotionResult at h
  split at h
  · rcases h with ⟨q, _, hr⟩; subst r; rfl
  · rcases h with ⟨_, hr⟩; subst r; rfl

/-- L'effet matériel conserve les rois si la destination est disponible et
si la pièce résultante conserve sa couleur et son statut royal. Ce lemme
commun s'applique aussi au roque, sans imposer la géométrie d'un coup ordinaire. -/
theorem relocation_preserves_unique_kings {b : Material} {p r : PieceView} {s t : Square}
    (hu : UniqueKings b) (hs : s ≠ t) (hsrc : b s = some p)
    (ha : Available b p.color t) (hcolor : r.color = p.color)
    (hkind : r.kind = .king ↔ p.kind = .king) : UniqueKings (Relocate b s t r) := by
  intro c
  obtain ⟨k, hk, huniq⟩ := hu c
  have hnot := available_not_king ha c
  have equivalence : (r = ⟨c,.king⟩) ↔ (p = ⟨c,.king⟩) := by
    constructor <;> intro he
    · have hc : p.color = c := by rw [← hcolor, he]
      have hk : p.kind = .king := hkind.mp (by rw [he])
      cases p; simp_all
    · have hc : r.color = c := by rw [hcolor, he]
      have hk : r.kind = .king := hkind.mpr (by rw [he])
      cases r; simp_all
  by_cases hks : k = s
  · subst k
    have hpk : p = ⟨c,.king⟩ := Option.some.inj (hsrc.symm.trans hk)
    have hrk := equivalence.mpr hpk
    refine ⟨t, ?_, ?_⟩
    · change Relocate b s t r t = some ⟨c,.king⟩; rw [relocate_dst, hrk]
    · intro u hu
      by_cases hut : u = t
      · exact hut
      by_cases hus : u = s
      · subst u; unfold KingAt at hu; rw [relocate_src _ _ _ _ hs] at hu; contradiction
      · unfold KingAt at hu; rw [relocate_other b s t u r hus hut] at hu
        exact False.elim (hus (huniq u hu))
  · have hkt : k ≠ t := fun e => hnot (e ▸ hk)
    refine ⟨k, ?_, ?_⟩
    · change Relocate b s t r k = some ⟨c,.king⟩; rw [relocate_other b s t k r hks hkt]; exact hk
    · intro u hu
      by_cases hut : u = t
      · subst u; unfold KingAt at hu; rw [relocate_dst] at hu
        have hpk := equivalence.mp (Option.some.inj hu)
        have hsk : KingAt b c s := by unfold KingAt; rw [hsrc, hpk]
        exact False.elim (hks (huniq s hsk).symm)
      by_cases hus : u = s
      · subst u; unfold KingAt at hu; rw [relocate_src _ _ _ _ hs] at hu; contradiction
      · unfold KingAt at hu; rw [relocate_other b s t u r hus hut] at hu; exact huniq u hu

/-- Un coup ordinaire conserve exactement un roi par couleur. -/
theorem ordinary_preserves_unique_kings {b : Material} {p r : PieceView} {s t : Square} {choice : Option Promotion}
    (hu : UniqueKings b) (hm : OrdinaryShape b p s t) (hp : PromotionResult p t choice r) : UniqueKings (Relocate b s t r) := by
  exact relocation_preserves_unique_kings hu hm.1 hm.2.1 hm.2.2.1 (promotion_color hp) (promotion_king_iff hp)

/-- Retirer une pièce non royale ne modifie l'emplacement d'aucun roi. -/
theorem remove_nonking_kingAt {b : Material} {v : Square} {p : PieceView}
    (hv : b v = some p) (hn : p.kind ≠ .king) (c : Color) (q : Square) :
    KingAt (put b v none) c q ↔ KingAt b c q := by
  unfold KingAt
  by_cases h : q = v
  · subst q
    rw [put_same, hv]
    constructor
    · intro h; contradiction
    · intro h; exact False.elim (hn (congrArg PieceView.kind (Option.some.inj h)))
  · rw [put_other _ _ _ _ h]

/-- La suppression d'une pièce non royale conserve l'unicité des rois. -/
theorem remove_nonking_preserves_unique_kings {b : Material} {v : Square} {p : PieceView}
    (hu : UniqueKings b) (hv : b v = some p) (hn : p.kind ≠ .king) : UniqueKings (put b v none) := by
  intro c
  obtain ⟨q,hq,huniq⟩ := hu c
  exact ⟨q,(remove_nonking_kingAt hv hn c q).mpr hq,
    fun u h => huniq u ((remove_nonking_kingAt hv hn c u).mp h)⟩

/-- FIDE 3.7.3.1–2 : l'en passant retire un pion adverse sur une troisième
case ; la destination est vide. L'effet conserve les rois indépendamment
 de la sécurité finale du roi du joueur. -/
theorem ep_preserves_unique_kings {st : State} {s t v : Square}
    (hu : UniqueKings st.board) (hs : st.board s = some ⟨st.turn,.pawn⟩)
    (he : EpWitness st s t v) : UniqueKings (Relocate (put st.board v none) s t ⟨st.turn,.pawn⟩) := by
  rcases he with ⟨d, _, hc, _, _, _, _, _, hv, _, _, _, _, ht⟩
  have hsv : s ≠ v := by
    intro h; subst s
    have hp := Option.some.inj (hs.symm.trans hv)
    exact other_ne st.turn (hc.symm.trans (congrArg PieceView.color hp).symm)
  have htv : t ≠ v := by intro h; subst t; rw [hv] at ht; contradiction
  have hst : s ≠ t := by intro h; subst t; rw [hs] at ht; contradiction
  have hu' := remove_nonking_preserves_unique_kings hu hv (by decide : Piece.pawn ≠ Piece.king)
  have hs' : (put st.board v none) s = some ⟨st.turn,.pawn⟩ := by rw [put_other _ _ _ _ hsv]; exact hs
  have ht' : (put st.board v none) t = none := by rw [put_other _ _ _ _ htv]; exact ht
  exact relocation_preserves_unique_kings hu' hst hs' (Or.inl ht') rfl Iff.rfl

/-- Les quatre cases du roque orthodoxe sont distinctes. Les destinations
sont strictement entre le roi et la tour d'origine. -/
theorem castle_geometry (c : Color) (w : Wing) :
    kingHome c ≠ kingTarget c w ∧ rookHome c w ≠ kingTransit c w ∧
    rookHome c w ≠ kingHome c ∧ rookHome c w ≠ kingTarget c w ∧
    kingTransit c w ≠ kingHome c ∧ kingTransit c w ≠ kingTarget c w ∧
    Between (kingHome c) (kingTarget c w) (rookHome c w) ∧
    Between (kingHome c) (kingTransit c w) (rookHome c w) := by
  cases c <;> cases w <;> unfold Between Within <;> decide

/-- FIDE 3.8.2 : le couloir libre assure les deux destinations vides.
La composition des deux déplacements décrit un seul coup de roque. -/
theorem castle_preserves_unique_kings {b : Material} {c : Color} {w : Wing}
    (hu : UniqueKings b) (hk : KingAt b c (kingHome c))
    (hr : b (rookHome c w) = some ⟨c,.rook⟩)
    (hl : Clear b (kingHome c) (rookHome c w)) :
    UniqueKings (Relocate (Relocate b (kingHome c) (kingTarget c w) ⟨c,.king⟩)
      (rookHome c w) (kingTransit c w) ⟨c,.rook⟩) := by
  obtain ⟨h1,h2,h3,h4,h5,h6,h7,h8⟩ := castle_geometry c w
  have hu' := relocation_preserves_unique_kings hu h1 hk (Or.inl (hl _ h7)) rfl Iff.rfl
  have hr' : Relocate b (kingHome c) (kingTarget c w) ⟨c,.king⟩ (rookHome c w) = some ⟨c,.rook⟩ := by
    rw [relocate_other _ _ _ _ _ h3 h4]; exact hr
  have ht' : Relocate b (kingHome c) (kingTarget c w) ⟨c,.king⟩ (kingTransit c w) = none := by
    rw [relocate_other _ _ _ _ _ h5 h6]; exact hl _ h8
  exact relocation_preserves_unique_kings hu' h2 hr' (Or.inl ht') rfl Iff.rfl

/-- Tous les effets matériels orthodoxes conservent les rois, sans supposer
l'unicité après le coup. -/
theorem material_preserves_unique_kings {st : State} {m : Move} {b : Material}
    (hu : UniqueKings st.board) (h : MaterialStep st m b) : UniqueKings b := by
  cases h with
  | ordinary _ hm hp => exact ordinary_preserves_unique_kings hu hm hp
  | enPassant hs he => exact ep_preserves_unique_kings hu hs he
  | castle _ hk hr hl _ _ => exact castle_preserves_unique_kings hu hk hr hl

/-- Tout roque consomme les deux droits de la couleur qui joue. -/
theorem castle_loses_rights {st next : State} {w : Wing}
    (h : LegalStep st (.castle w) next) (w' : Wing) : ¬ next.rights st.turn w' := by
  intro hr
  exact ((h.2.2.2.2.2.1 st.turn w').mp hr).2 rfl

/-- Un droit perdu ne peut réapparaître le long d'une trajectoire légale. -/
theorem reachable_rights_monotone {a b : State} (h : Reachable a b) (c : Color) (w : Wing) :
    b.rights c w → a.rights c w := by
  induction h with
  | refl => exact id
  | tail _ hstep ih =>
    obtain ⟨m, hm⟩ := hstep
    intro hr
    exact ih (rights_monotone hm c w hr)

end Chesslib.M00.Article3

/-! Final documentary trace (not certified).
kingHome: FIDE2023:3.8.2:f02
rookHome: FIDE2023:3.8.2:f02
kingTransit: FIDE2023:3.8.2.2:f02, FIDE2023:3.8.2:f04
kingTarget: FIDE2023:3.8.2:f03
Color: 
PawnForward: FIDE2023:3.7.1:f01, FIDE2023:3.7.1:f02, FIDE2023:3.7.2:f01, FIDE2023:3.7.2:f02
OrdinaryShape: FIDE2023:3.1:f01, FIDE2023:3.7.3:f01, FIDE2023:3.8.1:f01
PromotionResult: FIDE2023:3.7.3.3:f01, FIDE2023:3.7.3.3:f02, FIDE2023:3.7.3.4:f01, FIDE2023:3.7.3.5:f01
EpWitness: FIDE2023:3.7.3.1:f01, FIDE2023:3.7.3.1:f02, FIDE2023:3.7.3.1:f03, FIDE2023:3.7.3.2:f01
MaterialStep: FIDE2023:3.1.1:f01, FIDE2023:3.7.3.1:f03, FIDE2023:3.7.3.3:f01, FIDE2023:3.7.3.5:f01, FIDE2023:3.8.2.2:f01, FIDE2023:3.8.2.2:f02, FIDE2023:3.8.2.2:f04, FIDE2023:3.8.2:f01, FIDE2023:3.8.2:f02, FIDE2023:3.8.2:f03, FIDE2023:3.8.2:f04, FIDE2023:3.8:f01
Kind: FIDE2023:C.1:f01
LeavesHome: FIDE2023:3.8.2.1:f01, FIDE2023:3.8.2.1:f02
NextDouble: FIDE2023:3.7.3.1:f02, FIDE2023:3.7.3.2:f01
Promotion: FIDE2023:3.7.3.3:f02, FIDE2023:3.7.3.4:f01
LegalStep: FIDE2023:1.2:f02, FIDE2023:1.3:f01, FIDE2023:1.4.1:f02, FIDE2023:1.4.1:f03, FIDE2023:3.10.1:f01, FIDE2023:3.7.3.5:f01, FIDE2023:3.8.2.1:f01, FIDE2023:3.8.2.1:f02, FIDE2023:3.8.2.2:f03, FIDE2023:3.9.2:f01, FIDE2023:3.9.2:f02
LegalMove: FIDE2023:3.10.1:f01, FIDE2023:3.10.2:f01
Reachable: 
backRankKind: FIDE2023:2.3:f01
initialMaterial: FIDE2023:2.2:f01, FIDE2023:2.2:f02, FIDE2023:2.2:f03, FIDE2023:2.2:f04, FIDE2023:2.2:f05, FIDE2023:2.2:f06, FIDE2023:2.2:f07, FIDE2023:2.2:f08, FIDE2023:2.3:f01, FIDE2023:C.6:f02
Wing: FIDE2023:C.13.1:f01, FIDE2023:C.13.2:f01
initialState: FIDE2023:1.2:f01, FIDE2023:2.3:f01
OrthodoxReachable: FIDE2023:3.10.3:f01
rights_monotone: FIDE2023:3.8.2.1:f01
legal_preserves_king_safety: 
legal_requires_unique_kings: 
PieceView: 
Material: 
other: 
forward: FIDE2023:3.7.1:f01
home: 
pawnHome: FIDE2023:3.7.2:f01
pawnEnd: 
promoteKind: FIDE2023:3.7.3.3:f02
Within: 
Between: FIDE2023:3.5:f01
Clear: FIDE2023:3.2:f01, FIDE2023:3.3:f01, FIDE2023:3.3:f02, FIDE2023:3.5:f01, FIDE2023:3.7.2:f02, FIDE2023:3.8.2.2:f04
Control: FIDE2023:3.1.2:f01, FIDE2023:3.1.3:f01, FIDE2023:3.4:f01, FIDE2023:3.4:f02, FIDE2023:3.9.1:f02
AttackedBy: FIDE2023:3.1.3:f01, FIDE2023:3.9.1:f01, FIDE2023:3.9.1:f02
KingAt: 
UniqueKings: FIDE2023:2.2:f03
Safe: FIDE2023:1.4.1:f02, FIDE2023:1.4.1:f03, FIDE2023:3.8.2.2:f01, FIDE2023:3.8.2.2:f02, FIDE2023:3.8.2.2:f03, FIDE2023:3.9.2:f01, FIDE2023:3.9.2:f02
EnemyNonKing: FIDE2023:1.4.1:f04, FIDE2023:3.7.3:f01
Available: FIDE2023:1.4.1:f04, FIDE2023:3.1:f01
Relocate: FIDE2023:3.1.1:f01
DoubleAdvance: 
State: 
Move: FIDE2023:3.8.2:f01, FIDE2023:3.8:f01
-/
