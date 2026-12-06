import Article3Candidate

/-!
# Échiquier et état initial
FIDE 2.1–2.3. Extraction de RC1 : les règles physiques et institutionnelles ont été retirées. Les coordonnées sont internes ; h1 et a8 sont claires.
-/
namespace Chesslib.M00.ArticleOneTwo
open Chesslib.M00 Chesslib.M00.Article3

def LightSquare (q : Square) : Prop := (q.1.val + q.2.val) % 2 = 0
def File (f : Fin 8) : Set Square := {q | q.2 = f}
def Rank (r : Fin 8) : Set Square := {q | q.1 = r}
def DiagonalAligned (a b : Square) : Prop := BishopGeometry a b
def h1 : Square := (7, 7)
def a8 : Square := (0, 0)
theorem initial_white : initialState.turn = Side.white := rfl
theorem initial_no_double : initialState.previousDouble = none := rfl
theorem initial_rights (c : Color) (w : Wing) : initialState.rights c w := by trivial
theorem h1_light : LightSquare h1 := by unfold LightSquare h1; decide
theorem a8_light : LightSquare a8 := by unfold LightSquare a8; decide
theorem turn_alternates {s t : State} {m : Move} (h : LegalStep s m t) :
    t.turn = other s.turn := h.2.2.2.2.1

/-! ## Qualification mécanique v0.5 : preuves et exemples vérifiés. -/
-- Les décisions finies sur 64 cases nécessitent davantage de ressources
-- de réduction du noyau. Ces options ne désactivent aucune vérification.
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
local instance (b : Material) (c : Color) (s t : Square) : Decidable (PawnForward b c s t) := by unfold PawnForward; infer_instance

/-- Les 64 cases sont examinées : seul e1 contient le roi blanc. -/
theorem initial_king_white_iff : ∀ q : Square, KingAt initialMaterial .white q ↔ q = kingHome .white := by unfold KingAt; decide
/-- Les 64 cases sont examinées : seul e8 contient le roi noir. -/
theorem initial_king_black_iff : ∀ q : Square, KingAt initialMaterial .black q ↔ q = kingHome .black := by unfold KingAt; decide
/-- La position initiale contient exactement un roi de chaque couleur. -/
theorem initial_unique_kings : UniqueKings initialMaterial := by
  intro c
  cases c
  · exact ⟨kingHome .white, rfl, fun q h => (initial_king_white_iff q).mp h⟩
  · exact ⟨kingHome .black, rfl, fun q h => (initial_king_black_iff q).mp h⟩

/-- Correspondance exhaustive case par case de la configuration initiale avec Chess.lean ; aucune hypothèse de fidélité de son générateur de coups. -/
theorem initial_matches_chesslean : ∀ q : Square, initialMaterial q = (game_start.get (toChessCoords q)).map (fun p => ⟨p.2,p.1⟩) := by decide

/-- Pour décider si une case est contrôlée, il suffit d’examiner chaque case source et sa pièce éventuelle. La proposition est équivalente à la définition relationnelle. -/
theorem attacked_iff_source (b : Material) (c : Color) (t : Square) : AttackedBy b c t ↔ ∃ s : Square, match b s with
  | none => False
  | some p => p.color = c ∧ Control b p s t := by
  constructor
  · rintro ⟨s,p,hc,hm⟩
    refine ⟨s, ?_⟩
    rw [hm.1]; exact ⟨hc,hm⟩
  · rintro ⟨s,hs⟩
    cases he : b s with
    | none => simp [he] at hs
    | some p => rw [he] at hs; exact ⟨s,p,hs.1,hs.2⟩
local instance (b : Material) (c : Color) (s t : Square) : Decidable (match b s with | none => False | some p => p.color = c ∧ Control b p s t) := by
  cases b s <;> infer_instance

/-- Le roi blanc initial n’est contrôlé par aucune pièce noire. -/
theorem initial_white_not_attacked : ¬ AttackedBy initialMaterial .black (kingHome .white) := by
  rw [attacked_iff_source]; decide
/-- Le roi noir initial n’est contrôlé par aucune pièce blanche. -/
theorem initial_black_not_attacked : ¬ AttackedBy initialMaterial .white (kingHome .black) := by
  rw [attacked_iff_source]; decide

/-- Chaque roi est unique et en sécurité dans la position initiale. -/
theorem initial_safe (c : Color) : Safe initialMaterial c := by
  refine ⟨initial_unique_kings c, ?_⟩
  intro s hs
  cases c
  · have he := (initial_king_white_iff s).mp hs
    subst s; exact initial_white_not_attacked
  · have he := (initial_king_black_iff s).mp hs
    subst s; exact initial_black_not_attacked

def singlePiece (q : Square) (p : PieceView) : Material := put (fun _ => none) q (some p)
-- Cas positifs et négatifs sur l'échiquier initial.
-- Tour a1 bloquée par le pion a2.
example : ¬ Control initialMaterial ⟨.white,.rook⟩ (7,0) (5,0) := by decide
-- Fou c1 bloqué par le pion d2.
example : ¬ Control initialMaterial ⟨.white,.bishop⟩ (7,2) (5,4) := by decide
-- Dame d1 bloquée par le pion d2.
example : ¬ Control initialMaterial ⟨.white,.queen⟩ (7,3) (5,3) := by decide
-- Cavalier b1 : saut autorisé vers c3.
example : Control initialMaterial ⟨.white,.knight⟩ (7,1) (5,2) := by decide
-- Cavalier b1 : c2 n’est pas un saut de cavalier.
example : ¬ Control initialMaterial ⟨.white,.knight⟩ (7,1) (6,2) := by decide
-- Pion e2 : contrôle de d3 même vide.
example : Control initialMaterial ⟨.white,.pawn⟩ (6,4) (5,3) := by decide
-- Pion e2 : e3 est une avance et non une attaque.
example : ¬ Control initialMaterial ⟨.white,.pawn⟩ (6,4) (5,4) := by decide
-- Roi e1 : contrôle de e2 (occupée par une pièce amie).
example : Control initialMaterial ⟨.white,.king⟩ (7,4) (6,4) := by decide
-- Roi e1 : e3 est hors de portée.
example : ¬ Control initialMaterial ⟨.white,.king⟩ (7,4) (5,4) := by decide
-- Pion blanc e2 : double pas vers e4.
example : PawnForward initialMaterial .white (6,4) (4,4) := by decide
-- Pion noir e7 : double pas vers e5.
example : PawnForward initialMaterial .black (1,4) (3,4) := by decide
-- Pion e2 : triple pas interdit.
example : ¬ PawnForward initialMaterial .white (6,4) (3,4) := by decide
-- Pion e2 : recul vers e1 interdit.
example : ¬ PawnForward initialMaterial .white (6,4) (7,4) := by decide
-- Échiquiers artificiels : contrôle géométrique, pas prétention d'accessibilité.
-- Tour e4 : ligne horizontale libre vers a4.
example : Control (singlePiece (4,4) ⟨.white,.rook⟩) ⟨.white,.rook⟩ (4,4) (4,0) := by decide
-- Tour e4 : diagonale c6 interdite.
example : ¬ Control (singlePiece (4,4) ⟨.white,.rook⟩) ⟨.white,.rook⟩ (4,4) (2,2) := by decide
-- Fou e4 : diagonale c6 autorisée.
example : Control (singlePiece (4,4) ⟨.white,.bishop⟩) ⟨.white,.bishop⟩ (4,4) (2,2) := by decide
-- Fou e4 : ligne horizontale a4 interdite.
example : ¬ Control (singlePiece (4,4) ⟨.white,.bishop⟩) ⟨.white,.bishop⟩ (4,4) (4,0) := by decide
-- Dame e4 : diagonale c6 autorisée.
example : Control (singlePiece (4,4) ⟨.white,.queen⟩) ⟨.white,.queen⟩ (4,4) (2,2) := by decide
-- Dame e4 : ligne horizontale a4 autorisée.
example : Control (singlePiece (4,4) ⟨.white,.queen⟩) ⟨.white,.queen⟩ (4,4) (4,0) := by decide
-- Dame e4 : déplacement vers d6 interdit.
example : ¬ Control (singlePiece (4,4) ⟨.white,.queen⟩) ⟨.white,.queen⟩ (4,4) (2,3) := by decide
-- Pion e2 : double pas interdit si e3 est occupée.
example : ¬ PawnForward (put initialMaterial (5,4) (some ⟨.black,.knight⟩)) .white (6,4) (4,4) := by decide

/-- Après e2-e4, les droits et le dernier double pas sont explicites. -/
def afterE2E4 : State := ⟨Relocate initialMaterial (6,4) (4,4) ⟨.white,.pawn⟩,
  .black, fun c w => initialState.rights c w ∧ ¬ LeavesHome initialState (.ordinary (6,4) (4,4) none) c w,
  some ⟨.white,(6,4),(4,4)⟩⟩

/-- Le double pas e2-e4 respecte les contraintes matérielles et géométriques du pion. -/
theorem afterE2E4_shape : OrdinaryShape initialMaterial ⟨.white,.pawn⟩ (6,4) (4,4) := by
  refine ⟨by decide, rfl, Or.inl rfl, ?_⟩
  change PawnForward initialMaterial .white (6,4) (4,4) ∨ _
  exact Or.inl (by decide)

/-- e4 n’est pas une rangée de promotion ; le pion reste un pion. -/
theorem afterE2E4_promotion : PromotionResult ⟨.white,.pawn⟩ (4,4) none ⟨.white,.pawn⟩ := by
  unfold PromotionResult; split
  · rename_i h; exact False.elim ((by decide : (4 : Fin 8) ≠ pawnEnd .white) h.2)
  · exact ⟨rfl,rfl⟩

/-- Position de départ : e2-e4 est une vraie transition légale, et pas seulement
un déplacement géométrique. L'état d'arrivée est construit explicitement. -/
theorem initial_e2e4_legal : LegalStep initialState (.ordinary (6,4) (4,4) none) afterE2E4 := by
  have hu := ordinary_preserves_unique_kings initial_unique_kings afterE2E4_shape afterE2E4_promotion
  have hking : KingAt afterE2E4.board .white (kingHome .white) := by unfold KingAt; decide
  have hsafe : ¬ AttackedBy afterE2E4.board .black (kingHome .white) := by rw [attacked_iff_source]; decide
  refine ⟨initial_unique_kings, MaterialStep.ordinary rfl afterE2E4_shape afterE2E4_promotion, hu, ?_, rfl, ?_, ?_⟩
  · refine ⟨hu .white, ?_⟩
    intro q hq
    obtain ⟨k, _, hk⟩ := hu .white
    have he : q = kingHome .white := (hk q hq).trans (hk _ hking).symm
    subst q; exact hsafe
  · intro c w; rfl
  · unfold NextDouble; decide

/-- Position artificielle illustrant le clouage absolu : la tour blanche e2
contrôle d2, mais s'y déplacer laisserait le roi blanc en échec. -/
def pinnedBoard : Material := put (put (put (singlePiece (7,4) ⟨.white,.king⟩)
  (6,4) (some ⟨.white,.rook⟩)) (0,4) (some ⟨.black,.rook⟩)) (0,0) (some ⟨.black,.king⟩)

/-- Une pièce clouée peut contrôler une case (FIDE 3.1.3). -/
theorem pinned_rook_controls : Control pinnedBoard ⟨.white,.rook⟩ (6,4) (6,3) := by decide

/-- Déplacer la tour blanche de e2 à d2 expose le roi blanc à la tour noire. -/
theorem pinned_rook_exposes_king : AttackedBy (Relocate pinnedBoard (6,4) (6,3) ⟨.white,.rook⟩) .black (7,4) := by
  rw [attacked_iff_source]; decide

/-- Le droit de contrôler une case ne constitue pas un droit de déplacement.
L'exemple du clouage fournit un contre-exemple formel. -/
theorem pinned_rook_illegal : ¬ LegalMove ⟨pinnedBoard,.white,fun _ _ => False,none⟩ (.ordinary (6,4) (6,3) none) := by
  rintro ⟨next,h⟩
  have hsafe := h.2.2.2.1
  have hmaterial := h.2.1
  generalize he : next.board = b at hmaterial hsafe
  cases hmaterial with
  | ordinary hc hs hp =>
    have hpiece : _ = (⟨.white,.rook⟩ : PieceView) := Option.some.inj (hs.2.1.symm.trans (by rfl))
    subst_vars
    unfold PromotionResult at hp
    simp at hp
    subst_vars
    have hking : KingAt (Relocate pinnedBoard (6,4) (6,3) ⟨.white,.rook⟩) .white (7,4) := by unfold KingAt; decide
    exact hsafe.2 (7,4) hking pinned_rook_exposes_king

/-! ## Qualification v0.6 : coups spéciaux (FIDE 3.7 et 3.8).
Les positions artificielles servent à isoler les règles ; leur accessibilité
historique depuis la position initiale n'est pas revendiquée. -/

/-- Un pion arrivé sur la dernière rangée doit être promu ; les quatre choix
produisent la pièce correspondante, de même couleur. -/
theorem promotion_four_choices (c : Color) (t : Square) (h : t.1 = pawnEnd c)
    (q : Promotion) : PromotionResult ⟨c,.pawn⟩ t (some q) ⟨c,promoteKind q⟩ := by
  unfold PromotionResult
  simp [h]

/-- Il est interdit de conserver un pion sur sa rangée de promotion. -/
theorem promotion_required (c : Color) (t : Square) (h : t.1 = pawnEnd c)
    (r : PieceView) : ¬ PromotionResult ⟨c,.pawn⟩ t none r := by
  unfold PromotionResult
  simp [h]

/-- Une promotion hors de la dernière rangée est interdite. -/
theorem promotion_wrong_rank (c : Color) (t : Square) (h : t.1 ≠ pawnEnd c)
    (q : Promotion) (r : PieceView) : ¬ PromotionResult ⟨c,.pawn⟩ t (some q) r := by
  unfold PromotionResult
  simp [h]

/-- Le pion blanc b7 peut capturer la tour noire a8 en se promouvant. -/
def promotionBoard : Material := put (singlePiece (1,1) ⟨.white,.pawn⟩) (0,0) (some ⟨.black,.rook⟩)

theorem promotion_capture_shape : OrdinaryShape promotionBoard ⟨.white,.pawn⟩ (1,1) (0,0) := by
  have hv : EnemyNonKing promotionBoard .white (0,0) := ⟨⟨.black,.rook⟩,rfl,rfl,by decide⟩
  exact ⟨by decide,rfl,Or.inr hv,Or.inr ⟨by decide,hv⟩⟩

/-- Chaque promotion avec capture possède l'effet matériel attendu. -/
theorem promotion_capture (q : Promotion) :
    MaterialStep ⟨promotionBoard,.white,fun _ _ => False,none⟩ (.ordinary (1,1) (0,0) (some q))
      (Relocate promotionBoard (1,1) (0,0) ⟨.white,promoteKind q⟩) := by
  exact MaterialStep.ordinary rfl promotion_capture_shape (promotion_four_choices .white (0,0) rfl q)

/-- Échiquier minimal : e5 blanc, d5 noir, dernier coup d7–d5. -/
def epBoard : Material := put (put (put (singlePiece (7,4) ⟨.white,.king⟩)
  (0,0) (some ⟨.black,.king⟩)) (3,4) (some ⟨.white,.pawn⟩)) (3,3) (some ⟨.black,.pawn⟩)
def epState : State := ⟨epBoard,.white,fun _ _ => False,some ⟨.black,(1,3),(3,3)⟩⟩
def epAfter : Material := Relocate (put epBoard (3,3) none) (3,4) (2,3) ⟨.white,.pawn⟩

/-- Le double pas noir est compatible avec la prise en passant e5–d6. -/
theorem ep_example_witness : EpWitness epState (3,4) (2,3) (3,3) := by
  exact ⟨⟨.black,(1,3),(3,3)⟩,rfl,rfl,rfl,rfl,by decide,by decide,rfl,rfl,rfl,by decide,rfl,by decide,rfl⟩

/-- L'en passant vide la case de départ et la case de la victime, distincte
 de la destination, puis place le pion sur la destination. -/
theorem ep_example_effect : MaterialStep epState (.enPassant (3,4) (2,3)) epAfter :=
  MaterialStep.enPassant rfl ep_example_witness
example : epAfter (3,4) = none := by decide
example : epAfter (3,3) = none := by decide
example : epAfter (2,3) = some ⟨.white,.pawn⟩ := by decide

/-- Sans le dernier double pas adverse, aucun témoin d'en passant n'existe. -/
theorem ep_without_double {st : State} (h : st.previousDouble = none) (s t v : Square) : ¬ EpWitness st s t v := by
  rintro ⟨d,hd,_⟩
  rw [h] at hd; contradiction

/-- Si une tour noire occupe e8, le pion blanc e5 masque son attaque.
L'en passant expose e1 : l'effet matériel existe mais le coup est illégal. -/
def epPinnedBoard : Material := put epBoard (0,4) (some ⟨.black,.rook⟩)
def epPinnedState : State := {epState with board := epPinnedBoard}
def epPinnedAfter : Material := Relocate (put epPinnedBoard (3,3) none) (3,4) (2,3) ⟨.white,.pawn⟩
theorem ep_pinned_witness : EpWitness epPinnedState (3,4) (2,3) (3,3) := by
  exact ⟨⟨.black,(1,3),(3,3)⟩,rfl,rfl,rfl,rfl,by decide,by decide,rfl,rfl,rfl,by decide,rfl,by decide,rfl⟩
theorem ep_pinned_attacked : AttackedBy epPinnedAfter .black (7,4) := by
  rw [attacked_iff_source]; decide

theorem ep_pinned_illegal : ¬ LegalMove epPinnedState (.enPassant (3,4) (2,3)) := by
  rintro ⟨next,h⟩
  have hsafe := h.2.2.2.1
  have hmaterial := h.2.1
  generalize he : next.board = b at hmaterial hsafe
  cases hmaterial with
  | enPassant hs hw =>
    obtain ⟨d,hd,_,hv,_⟩ := hw
    have hd' : d = ⟨.black,(1,3),(3,3)⟩ := (Option.some.inj hd).symm
    subst d
    have hv' : _ = ((3,3) : Square) := hv.symm
    subst_vars
    exact hsafe.2 (7,4) (by unfold KingAt; decide : KingAt epPinnedAfter .white (7,4)) ep_pinned_attacked

/-- Dans le roque orthodoxe initial, les pièces interposées empêchent le petit
roque blanc. Le droit historique ne suffit donc pas. -/
theorem initial_short_castle_blocked : ¬ Clear initialMaterial (kingHome .white) (rookHome .white .short) := by decide

/-- Si le joueur n'a plus le droit de roquer, aucun effet matériel de ce
roque ne peut être construit, même si le couloir est libre. -/
theorem castle_without_right {st : State} {w : Wing} (hn : ¬ st.rights st.turn w) : ¬ LegalMove st (.castle w) := by
  rintro ⟨next,h⟩
  have hm := h.2.1
  generalize he : next.board = b at hm
  cases hm with
  | castle hr _ _ _ _ _ => exact hn hr

/-- L'unicité du roi permet de vérifier sa sécurité à sa case connue. -/
theorem safe_at_known_king {b : Material} {c : Color} {k : Square}
    (hu : UniqueKings b) (hk : KingAt b c k) (hn : ¬ AttackedBy b (other c) k) : Safe b c := by
  refine ⟨hu c, ?_⟩
  intro q hq
  obtain ⟨u,_,he⟩ := hu c
  have h : q = k := (he q hq).trans (he k hk).symm
  subst q; exact hn

/-- Avec un roi blanc en e1 et un roi noir en a8, établir les deux
équivalences case par case suffit à prouver leur unicité. -/
theorem unique_from_locations {b : Material} {wk bk : Square}
    (hw : ∀ q, KingAt b .white q ↔ q = wk)
    (hb : ∀ q, KingAt b .black q ↔ q = bk) : UniqueKings b := by
  intro c
  cases c
  · exact ⟨wk,(hw wk).mpr rfl,fun q h => (hw q).mp h⟩
  · exact ⟨bk,(hb bk).mpr rfl,fun q h => (hb q).mp h⟩

theorem ep_example_unique : UniqueKings epBoard := by
  apply unique_from_locations (wk := (7,4)) (bk := (0,0)) <;> unfold KingAt <;> decide

/-- e5–d6 constitue une transition légale sur l'échiquier minimal.
La prise efface la possibilité d'en passant pour le coup suivant. -/
theorem ep_example_legal : LegalStep epState (.enPassant (3,4) (2,3))
    ⟨epAfter,.black,fun _ _ => False,none⟩ := by
  have hu := material_preserves_unique_kings ep_example_unique ep_example_effect
  refine ⟨ep_example_unique,ep_example_effect,hu,?_,rfl,?_,rfl⟩
  · apply safe_at_known_king hu (k := (7,4))
    · unfold KingAt; decide
    · rw [attacked_iff_source]; decide
  · intro c w; change False ↔ False ∧ _; simp

/-- Les deux tours blanches occupent leurs cases d'origine. Le roi noir
est placé en b8 pour ne pas se trouver sur une colonne des tours. -/
def castleBoard : Material := put (put (put (singlePiece (7,4) ⟨.white,.king⟩)
  (0,1) (some ⟨.black,.king⟩)) (7,0) (some ⟨.white,.rook⟩)) (7,7) (some ⟨.white,.rook⟩)
def castleState : State := ⟨castleBoard,.white,fun c _ => c = .white,none⟩
def castleAfter (w : Wing) : Material := Relocate (Relocate castleBoard (kingHome .white) (kingTarget .white w) ⟨.white,.king⟩)
  (rookHome .white w) (kingTransit .white w) ⟨.white,.rook⟩

theorem castle_example_unique : UniqueKings castleBoard := by
  apply unique_from_locations (wk := (7,4)) (bk := (0,1)) <;> unfold KingAt <;> decide

/-- Petit et grand roque blancs, sur un échiquier sans obstacles ni attaques.
Les trois cases du roi (départ, transit, arrivée) sont contrôlées séparément. -/
theorem castle_example_material (w : Wing) : MaterialStep castleState (.castle w) (castleAfter w) := by
  have hinit : Safe castleBoard .white := by
    apply safe_at_known_king castle_example_unique (k := (7,4))
    · unfold KingAt; decide
    · rw [attacked_iff_source]; decide
  have htransit : Safe (Relocate castleBoard (kingHome .white) (kingTransit .white w) ⟨.white,.king⟩) .white := by
    have hg := castle_geometry .white w
    have he : castleBoard (kingTransit .white w) = none := by cases w <;> decide
    have hu := relocation_preserves_unique_kings castle_example_unique (Ne.symm hg.2.2.2.2.1) (show KingAt castleBoard .white (kingHome .white) from rfl) (Or.inl he) rfl Iff.rfl
    apply safe_at_known_king hu (k := kingTransit .white w)
    · unfold KingAt; rw [relocate_dst]
    · cases w <;> rw [attacked_iff_source] <;> decide
  apply MaterialStep.castle
  · rfl
  · rfl
  · cases w <;> decide
  · cases w <;> decide
  · exact hinit
  · exact htransit

/-- Les deux roques sont des transitions légales ; ils consomment les deux
droits blancs et laissent les Noirs au trait. -/
theorem castle_example_legal (w : Wing) : LegalStep castleState (.castle w)
    ⟨castleAfter w,.black,fun _ _ => False,none⟩ := by
  have hu := material_preserves_unique_kings castle_example_unique (castle_example_material w)
  refine ⟨castle_example_unique,castle_example_material w,hu,?_,rfl,?_,rfl⟩
  · apply safe_at_known_king hu (k := kingTarget .white w)
    · cases w <;> unfold KingAt <;> decide
    · cases w <;> rw [attacked_iff_source] <;> decide
  · intro c v; change False ↔ c = .white ∧ ¬ Side.white = c
    cases c <;> simp

/-- Sur un échiquier contenant les deux rois, les quatre promotions avec
capture sont des coups légaux. Aucun autre type de promotion n'est admis
par le type `Promotion`. -/
def promotionLegalBoard : Material := put (put promotionBoard (7,4) (some ⟨.white,.king⟩)) (0,7) (some ⟨.black,.king⟩)
def promotionLegalState : State := ⟨promotionLegalBoard,.white,fun _ _ => False,none⟩

theorem promotion_capture_legal (q : Promotion) : LegalStep promotionLegalState (.ordinary (1,1) (0,0) (some q))
    ⟨Relocate promotionLegalBoard (1,1) (0,0) ⟨.white,promoteKind q⟩,.black,fun _ _ => False,none⟩ := by
  have hu : UniqueKings promotionLegalBoard := by
    apply unique_from_locations (wk := (7,4)) (bk := (0,7)) <;> unfold KingAt <;> decide
  have hv : EnemyNonKing promotionLegalBoard .white (0,0) := ⟨⟨.black,.rook⟩,rfl,rfl,by decide⟩
  have hm : OrdinaryShape promotionLegalBoard ⟨.white,.pawn⟩ (1,1) (0,0) :=
    ⟨by decide,rfl,Or.inr hv,Or.inr ⟨by decide,hv⟩⟩
  have hmat : MaterialStep promotionLegalState (.ordinary (1,1) (0,0) (some q))
      (Relocate promotionLegalBoard (1,1) (0,0) ⟨.white,promoteKind q⟩) :=
    MaterialStep.ordinary rfl hm (promotion_four_choices .white (0,0) rfl q)
  have hu' := material_preserves_unique_kings hu hmat
  refine ⟨hu,hmat,hu',?_,rfl,?_,?_⟩
  · apply safe_at_known_king hu' (k := (7,4))
    · cases q <;> unfold KingAt <;> decide
    · cases q <;> rw [attacked_iff_source] <;> decide
  · intro c w; change False ↔ False ∧ _; simp
  · cases q <;> unfold NextDouble <;> decide

/-- Une tour noire f8 attaque f1, case traversée par le roi lors du petit
roque blanc. Même si les droits existent et le couloir est vide, le roque
est interdit par FIDE 3.8.2.2. -/
def castleTransitAttackedBoard : Material := put castleBoard (0,5) (some ⟨.black,.rook⟩)
def castleTransitAttackedState : State := {castleState with board := castleTransitAttackedBoard}

theorem castle_transit_attacked : AttackedBy
    (Relocate castleTransitAttackedBoard (7,4) (7,5) ⟨.white,.king⟩) .black (7,5) := by
  rw [attacked_iff_source]; decide

theorem castle_attacked_transit_illegal : ¬ LegalMove castleTransitAttackedState (.castle .short) := by
  rintro ⟨next,h⟩
  have hm := h.2.1
  generalize he : next.board = b at hm
  cases hm with
  | castle _ _ _ _ _ htransit =>
    exact htransit.2 (7,5) (by unfold KingAt; decide) castle_transit_attacked

end Chesslib.M00.ArticleOneTwo
