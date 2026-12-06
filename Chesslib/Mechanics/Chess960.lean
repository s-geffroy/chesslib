import Chesslib.Mechanics.Article9
import Chesslib.Mechanics.Reachability
import Chesslib.Mechanics.Article2
open Chesslib.Vendor.Chess

/-!
# Variante Chess960
FIDE 2023, directives II. Réemploi de RC1. La rangée initiale et les origines de roque sont fixes pendant une trajectoire. La sécurité de transit et les cas particuliers nécessitent encore qualification par preuve et oracle.
-/
namespace Chesslib.Chess960
open Chesslib Chesslib.Article3

abbrev BackRank := Fin 8 → Kind

/-- Une permutation de huit pièces : le roi est entre les tours, les fous sont de couleurs de cases opposées. -/
def ValidBackRank (b : BackRank) : Prop :=
  ∃ l k r bl bd q n1 n2 : Fin 8,
    l < k ∧ k < r ∧ bl.val % 2 ≠ bd.val % 2 ∧
    [l,k,r,bl,bd,q,n1,n2].Nodup ∧
    b l = .rook ∧ b k = .king ∧ b r = .rook ∧
    b bl = .bishop ∧ b bd = .bishop ∧ b q = .queen ∧
    b n1 = .knight ∧ b n2 = .knight

def InitialMaterial (b : BackRank) : Material := fun s =>
  if s.1 = 7 then some ⟨.white, b s.2⟩
  else if s.1 = 0 then some ⟨.black, b s.2⟩
  else if s.1 = 6 then some ⟨.white, .pawn⟩
  else if s.1 = 1 then some ⟨.black, .pawn⟩ else none

/-- Colonnes historiques du roi et des deux tours initiales. -/
structure Origin where
  king : Fin 8
  left : Fin 8
  right : Fin 8

def OriginMatches (b : BackRank) (o : Origin) : Prop :=
  o.left < o.king ∧ o.king < o.right ∧ b o.king = .king ∧
  b o.left = .rook ∧ b o.right = .rook

def rookFile (o : Origin) : Wing → Fin 8
  | .short => o.right
  | .long => o.left

def ks (c : Color) (o : Origin) : Square := (home c, o.king)
def rs (c : Color) (o : Origin) (w : Wing) : Square := (home c, rookFile o w)
def kt (c : Color) (w : Wing) : Square := kingTarget c w
def rt (c : Color) (w : Wing) : Square := (home c, match w with | .short => 5 | .long => 3)

def Strip (b : Material) (k r : Square) : Material := put (put b k none) r none
/-- Vide les deux origines avant de poser les deux pièces, afin de couvrir les chevauchements de cases. -/
def CastleBoard (b : Material) (c : Color) (o : Origin) (w : Wing) : Material :=
  put (put (Strip b (ks c o) (rs c o w)) (kt c w) (some ⟨c,.king⟩))
    (rt c w) (some ⟨c,.rook⟩)

def OnSegment (a z x : Square) : Prop :=
  x.1 = a.1 ∧ a.1 = z.1 ∧ Within (a.2.val : Int) (x.2.val : Int) (z.2.val : Int)

/-- Les segments parcourus par roi et tour sont vides sauf leurs deux cases initiales. -/
def PathsClear (b : Material) (c : Color) (o : Origin) (w : Wing) : Prop :=
  ∀ x, (OnSegment (ks c o) (kt c w) x ∨ OnSegment (rs c o w) (rt c w) x) →
    x ≠ ks c o → x ≠ rs c o w → b x = none

-- Candidate occupancy convention: remove king for transit, retain rook;
-- check destination on final board. Cross-check against qualified oracle required.
/-- Vérifie les attaques avant, pendant et après le roque selon une convention candidate à qualifier. -/
def KingPathSafe (b : Material) (c : Color) (o : Origin) (w : Wing) : Prop :=
  (∀ x, OnSegment (ks c o) (kt c w) x → x ≠ kt c w →
    ¬ AttackedBy (put b (ks c o) none) (other c) x) ∧
  ¬ AttackedBy b (other c) (ks c o) ∧ Safe (CastleBoard b c o w) c

inductive CastleMode where
  | doubleMove | swap | kingOnly | rookOnly
  deriving DecidableEq, Repr

/-- Classe les quatre formes de roque Chess960, dont permutation des cases du roi et de la tour. -/
def castleMode (c : Color) (o : Origin) (w : Wing) : CastleMode :=
  if rs c o w = rt c w then .kingOnly
  else if ks c o = kt c w then .rookOnly
  else if ks c o = rt c w ∧ rs c o w = kt c w then .swap
  else .doubleMove

-- Rights are historical tokens tied to immutable origins, not inferred from occupancy.
structure Position where
  state : State
  origin : Color → Origin

def InitialPosition (b : BackRank) (p : Position) : Prop :=
  ValidBackRank b ∧ (∀ c, OriginMatches b (p.origin c)) ∧
  p.state.board = InitialMaterial b ∧ p.state.turn = .white ∧
  p.state.previousDouble = none ∧ (∀ c w, p.state.rights c w)

def CastleAllowed (p : Position) (w : Wing) : Prop :=
  let c := p.state.turn
  let o := p.origin c
  o.left < o.king ∧ o.king < o.right ∧
  p.state.rights c w ∧ UniqueKings p.state.board ∧
  p.state.board (ks c o) = some ⟨c,.king⟩ ∧
  p.state.board (rs c o w) = some ⟨c,.rook⟩ ∧
  PathsClear p.state.board c o w ∧ KingPathSafe p.state.board c o w

/-- Transition de roque : origines inchangées, trait inversé, droits du joueur perdus, double pas effacé. -/
def CastleStep (p q : Position) (w : Wing) : Prop :=
  CastleAllowed p w ∧ q.origin = p.origin ∧
  q.state.board = CastleBoard p.state.board p.state.turn (p.origin p.state.turn) w ∧
  q.state.turn = other p.state.turn ∧ q.state.previousDouble = none ∧
  ∀ c v, q.state.rights c v ↔ c ≠ p.state.turn ∧ p.state.rights c v

def RightsAfterOrdinary (p q : Position) (src dst : Square) : Prop :=
  q.origin = p.origin ∧ ∀ c w, q.state.rights c w ↔
    p.state.rights c w ∧ src ≠ ks c (p.origin c) ∧
    src ≠ rs c (p.origin c) w ∧ dst ≠ rs c (p.origin c) w

-- Ces preuves candidates précèdent la définition de la transition Chess960.
theorem castle_consumes_both (p q : Position) (w v : Wing)
    (h : CastleStep p q w) : ¬ q.state.rights p.state.turn v := by
  intro hr
  exact ((h.2.2.2.2.2 _ _).mp hr).1 rfl

theorem no_right_no_castle (p : Position) (w : Wing)
    (h : ¬ p.state.rights p.state.turn w) : ¬ CastleAllowed p w := by
  intro ha
  exact h ha.2.2.1

theorem castle_changes_turn (p q : Position) (w : Wing)
    (h : CastleStep p q w) : q.state.turn = other p.state.turn := h.2.2.2.1

theorem castle_clears_ep (p q : Position) (w : Wing)
    (h : CastleStep p q w) : q.state.previousDouble = none := h.2.2.2.2.1

theorem ordinary_no_new_right (p q : Position) (s t : Square) (c : Color) (w : Wing)
    (h : RightsAfterOrdinary p q s t) (hr : q.state.rights c w) : p.state.rights c w :=
  ((h.2 c w).mp hr).1

/-- Transition Chess960 candidate : réutilise les effets matériels ordinaires et
la prise en passant sans les droits de roque orthodoxes. Le roque utilise ses origines propres.
La cohérence historique et la fidélité des gardes doivent encore être démontrées. -/
def LegalStep960 (p : Position) (m : Move) (q : Position) : Prop :=
  match m with
  | .castle w => CastleStep p q w
  | .ordinary src dst choice =>
      UniqueKings p.state.board ∧ MaterialStep p.state (.ordinary src dst choice) q.state.board ∧
      UniqueKings q.state.board ∧ Safe q.state.board p.state.turn ∧
      q.state.turn = other p.state.turn ∧ RightsAfterOrdinary p q src dst ∧
      NextDouble p.state m q.state.previousDouble
  | .enPassant src dst =>
      UniqueKings p.state.board ∧ MaterialStep p.state (.enPassant src dst) q.state.board ∧
      UniqueKings q.state.board ∧ Safe q.state.board p.state.turn ∧
      q.state.turn = other p.state.turn ∧ q.origin = p.origin ∧
      (∀ c w, q.state.rights c w ↔ p.state.rights c w) ∧ q.state.previousDouble = none

def LegalMove960 (p : Position) (m : Move) : Prop := ∃ q, LegalStep960 p m q
def Reachable960 (p q : Position) : Prop :=
  Relation.ReflTransGen (fun a b => ∃ m, LegalStep960 a m b) p q
def Checkmate960 (p : Position) : Prop :=
  UniqueKings p.state.board ∧ ¬ Safe p.state.board p.state.turn ∧ ∀ m, ¬ LegalMove960 p m
def Stalemate960 (p : Position) : Prop :=
  UniqueKings p.state.board ∧ Safe p.state.board p.state.turn ∧ ∀ m, ¬ LegalMove960 p m
def MatePossible960 (c : Color) (p : Position) : Prop :=
  ∃ q, Reachable960 p q ∧ Checkmate960 q ∧ other q.state.turn = c
def DeadPosition960 (p : Position) : Prop :=
  ¬ MatePossible960 .white p ∧ ¬ MatePossible960 .black p

/-! ## Domaine et historique Chess960
Les définitions suivantes étendent les notions orthodoxes sans recopier
les règles relatives aux pions, aux captures ni au compteur des demi-coups.
La trajectoire abstraite ignore les fins automatiques ; l'historique de jeu
mécanique, défini plus bas, les respecte. -/

/-- Un droit de roque ne peut subsister sans le roi et la tour aux origines
correspondantes. C'est une condition locale nécessaire, pas une preuve
que les pièces n'ont jamais bougé. -/
def RightsCoherent960 (p : Position) : Prop :=
  ∀ c w, p.state.rights c w →
    KingAt p.state.board c (ks c (p.origin c)) ∧
    p.state.board (rs c (p.origin c) w) = some ⟨c, .rook⟩

/-- Contraintes nécessaires héritées de RC1, adaptées aux origines de roque
Chess960. Elles ne suffisent pas à caractériser l'accessibilité historique. -/
def LocalDomain960 (p : Position) : Prop :=
  UniqueKings p.state.board ∧ Safe p.state.board (other p.state.turn) ∧
  Chesslib.Reachability.PawnRankCoherent p.state.board ∧
  (∀ c, Chesslib.Reachability.PromotionBudget p.state.board c) ∧
  (∀ c, (p.origin c).left < (p.origin c).king ∧ (p.origin c).king < (p.origin c).right) ∧
  RightsCoherent960 p ∧ Chesslib.Reachability.DoubleCoherent p.state

/-- Accessibilité abstraite depuis une configuration initiale Chess960 valide.
FIDE 3.10.3 et directives II. Les origines du roque sont fixées initialement. -/
def ReachableFromStart960 (p : Position) : Prop :=
  ∃ b start, InitialPosition b start ∧ Reachable960 start p

/-- Les droits de roque sont identiques et, pour chaque droit conservé,
les cases historiques du roi et de la tour sont les mêmes.
Dans une même trajectoire, les origines sont invariantes. -/
def SameRights960 (p q : Position) : Prop :=
  Chesslib.Article9.SameRights p.state q.state ∧
  ∀ c w, p.state.rights c w →
    ks c (p.origin c) = ks c (q.origin c) ∧
    rs c (p.origin c) w = rs c (q.origin c) w

/-- Même ensemble de prises en passant légales, et non seulement
même case enregistrée par un format de notation. -/
def SameEP960 (p q : Position) : Prop :=
  ∀ src dst, LegalMove960 p (.enPassant src dst) ↔
    LegalMove960 q (.enPassant src dst)

/-- Identité pour la répétition : disposition, trait et possibilités
historiques de roque et de prise en passant (FIDE 9.2.3).
L'équivalence avec le texte normatif doit encore être démontrée. -/
def RepetitionEquivalent960 (p q : Position) : Prop :=
  p.state.board = q.state.board ∧ p.state.turn = q.state.turn ∧
  SameRights960 p q ∧ SameEP960 p q

theorem repetition960_refl (p : Position) : RepetitionEquivalent960 p p := by
  exact ⟨rfl, rfl, ⟨fun _ _ => Iff.rfl, fun _ _ _ => ⟨rfl, rfl⟩⟩,
    fun _ _ => Iff.rfl⟩

/-- Nombre d'occurrences, position actuelle comprise si elle figure dans
l'historique. Ce comptage classique ne fournit pas encore une décision
exécutable certifiée. -/
noncomputable def occurrences960 (past : List Position) (p : Position) : Nat := by
  classical
  exact (past.filter (fun q => decide (RepetitionEquivalent960 q p))).length

/-- Historique mécanique abstrait, du plus récent au plus ancien.
Le compteur est réutilisé depuis l'article 9 orthodoxe : mêmes effets
sur les demi-coups pour les pions, captures et roques. -/
inductive ValidHistory960 (b : BackRank) : Position → List Position → Nat → Prop where
  | initial {p : Position} : InitialPosition b p → ValidHistory960 b p [p] 0
  | push {p q : Position} {past : List Position} {n : Nat} {m : Move} :
      ValidHistory960 b p past n → LegalStep960 p m q →
      ValidHistory960 b q (q :: past) (Chesslib.Article9.nextQuiet p.state m n)

/-- Seuils de répétition ou de demi-coups. Une demande de nulle n'est
pas ici un événement institutionnel. -/
def Threefold960 (past : List Position) (p : Position) : Prop := 3 ≤ occurrences960 past p
def Fivefold960 (past : List Position) (p : Position) : Prop := 5 ≤ occurrences960 past p

def AutomaticDrawGround960 (past : List Position) (p : Position) (n : Nat) : Prop :=
  ¬ Checkmate960 p ∧ (Fivefold960 past p ∨ Chesslib.Article9.SeventyFiveMoveGround n)

/-- Conditions de nulle disponibles par un coup annoncé, FIDE 9.2.1.1
et 9.3.1. Le coup doit être légal ; il n'est pas exécuté par ce prédicat. -/
def ProspectiveThreefold960 (past : List Position) (p : Position) (m : Move) : Prop :=
  ∃ q, LegalStep960 p m q ∧ Threefold960 (q :: past) q

def ProspectiveFifty960 (p : Position) (m : Move) (n : Nat) : Prop :=
  (∃ q, LegalStep960 p m q) ∧
  Chesslib.Article9.FiftyMoveGround (Chesslib.Article9.nextQuiet p.state m n)

/-- Fin imposée par les règles intrinsèques du jeu. Les fins obtenues par
abandon, accord, drapeau ou décision d'arbitre restent hors périmètre. -/
def MechanicalStop960 (past : List Position) (p : Position) (n : Nat) : Prop :=
  Checkmate960 p ∨ Stalemate960 p ∨ DeadPosition960 p ∨ AutomaticDrawGround960 past p n

/-- Historique qui ne se prolonge pas après une fin intrinsèque.
Distinct de ValidHistory960, qui sert à raisonner sur les trajectoires abstraites. -/
inductive GameHistory960 (b : BackRank) : Position → List Position → Nat → Prop where
  | initial {p : Position} : InitialPosition b p → GameHistory960 b p [p] 0
  | push {p q : Position} {past : List Position} {n : Nat} {m : Move} :
      GameHistory960 b p past n → ¬ MechanicalStop960 past p n → LegalStep960 p m q →
      GameHistory960 b q (q :: past) (Chesslib.Article9.nextQuiet p.state m n)



open Chesslib.Reachability

/-- Les destinations du roque sont distinctes, quelle que soit la couleur. -/
theorem castle_targets_ne (c : Color) (w : Wing) : kt c w ≠ rt c w := by
  cases c <;> cases w <;> decide

/-- L'origine du roi et celle de la tour concernée sont distinctes. -/
theorem castle_sources_ne {c : Color} {o : Origin} {w : Wing}
    (hl : o.left < o.king) (hr : o.king < o.right) : ks c o ≠ rs c o w := by
  intro h
  have he := congrArg Prod.snd h
  cases w
  · exact (ne_of_lt hr) he
  · exact (ne_of_gt hl) he

/-- Tout point terminal appartient à son segment, y compris un segment réduit à une case. -/
theorem segment_end (a z : Square) (h : a.1 = z.1) : OnSegment a z z := by
  refine ⟨h.symm, h, ?_⟩
  unfold Within
  omega

/-- Les destinations sont vides après retrait des deux pièces qui roquent. -/
theorem strip_empty {b : Material} {c : Color} {o : Origin} {w : Wing}
    (hp : PathsClear b c o w) (x : Square)
    (hx : OnSegment (ks c o) (kt c w) x ∨ OnSegment (rs c o w) (rt c w) x) :
    Strip b (ks c o) (rs c o w) x = none := by
  unfold Strip
  by_cases hr : x = rs c o w
  · subst x; rw [put_same]
  rw [put_other _ _ _ _ hr]
  by_cases hk : x = ks c o
  · subst x; rw [put_same]
  rw [put_other _ _ _ _ hk]
  exact hp x hx hk hr

/-- Les deux destinations finales contiennent les pièces attendues, même si
elles coïncident avec des origines (transposition ou déplacement unique). -/
theorem castle_board_targets (b : Material) (c : Color) (o : Origin) (w : Wing) :
    CastleBoard b c o w (kt c w) = some ⟨c,.king⟩ ∧
    CastleBoard b c o w (rt c w) = some ⟨c,.rook⟩ := by
  unfold CastleBoard
  exact ⟨by rw [put_other _ _ _ _ (castle_targets_ne c w),put_same], by rw [put_same]⟩

/-- Le roque n'affecte aucune case extérieure aux deux origines et destinations. -/
theorem castle_board_other (b : Material) (c : Color) (o : Origin) (w : Wing) (x : Square)
    (hk : x ≠ ks c o) (hr : x ≠ rs c o w) (ht : x ≠ kt c w) (hu : x ≠ rt c w) :
    CastleBoard b c o w x = b x := by
  unfold CastleBoard Strip
  rw [put_other _ _ _ _ hu,put_other _ _ _ _ ht,put_other _ _ _ _ hr,put_other _ _ _ _ hk]

/-- Caractérisation de la présence d'un roi sur l'échiquier après le roque.
Les deux origines sont retirées avant la pose, ce qui évite de perdre une
pièce quand les cases se chevauchent. -/
theorem castle_board_preserves_kings {b : Material} {c : Color} {o : Origin} {w : Wing}
    (hu : UniqueKings b) (hk : KingAt b c (ks c o))
    (hr : b (rs c o w) = some ⟨c,.rook⟩) (hp : PathsClear b c o w) :
    UniqueKings (CastleBoard b c o w) := by
  have htarget := castle_board_targets b c o w
  have hno (x : Square) (hx : x = kt c w ∨ x = rt c w) (d : Color) (hd : d ≠ c) : ¬ KingAt b d x := by
    intro h
    by_cases hks : x = ks c o
    · subst x; unfold KingAt at h hk; rw [hk] at h
      exact hd (congrArg PieceView.color (Option.some.inj h)).symm
    by_cases hrs : x = rs c o w
    · subst x; unfold KingAt at h; rw [hr] at h; exact Piece.noConfusion (congrArg PieceView.kind (Option.some.inj h))
    have hseg : OnSegment (ks c o) (kt c w) x ∨ OnSegment (rs c o w) (rt c w) x := by
      rcases hx with he|he
      · subst x; exact Or.inl (segment_end _ _ rfl)
      · subst x; exact Or.inr (segment_end _ _ rfl)
    unfold KingAt at h; rw [hp x hseg hks hrs] at h; contradiction
  intro d
  obtain ⟨z,hz,huniq⟩ := hu d
  by_cases hd : d = c
  · subst d
    refine ⟨kt c w, htarget.1, ?_⟩
    intro x hx
    by_cases ht : x = kt c w
    · exact ht
    by_cases hrt : x = rt c w
    · subst x; unfold KingAt at hx; rw [htarget.2] at hx; exact False.elim (Piece.noConfusion (congrArg PieceView.kind (Option.some.inj hx)))
    by_cases hks : x = ks c o
    · subst x; unfold KingAt CastleBoard at hx
      rw [put_other _ _ _ _ hrt,put_other _ _ _ _ ht] at hx
      unfold Strip at hx
      by_cases he : ks c o = rs c o w
      · rw [he,put_same] at hx; contradiction
      · rw [put_other _ _ _ _ he,put_same] at hx; contradiction
    by_cases hrs : x = rs c o w
    · subst x; unfold KingAt CastleBoard Strip at hx
      rw [put_other _ _ _ _ hrt,put_other _ _ _ _ ht,put_same] at hx; contradiction
    unfold KingAt at hx
    rw [castle_board_other _ _ _ _ _ hks hrs ht hrt] at hx
    exact False.elim (hks ((huniq x hx).trans (huniq _ hk).symm))
  · have hzs : z ≠ ks c o := by
      intro he; subst z; unfold KingAt at hz hk; rw [hk] at hz
      exact hd (congrArg PieceView.color (Option.some.inj hz)).symm
    have hzr : z ≠ rs c o w := by intro he; subst z; unfold KingAt at hz; rw [hr] at hz; exact Piece.noConfusion (congrArg PieceView.kind (Option.some.inj hz))
    have hzt : z ≠ kt c w := fun he => hno z (Or.inl he) d hd hz
    have hzu : z ≠ rt c w := fun he => hno z (Or.inr he) d hd hz
    refine ⟨z, ?_, ?_⟩
    · change KingAt (CastleBoard b c o w) d z; unfold KingAt; rw [castle_board_other _ _ _ _ _ hzs hzr hzt hzu]; exact hz
    · intro x hx
      have hxt : x ≠ kt c w := by
        intro he; subst x; unfold KingAt at hx; rw [htarget.1] at hx
        exact hd (congrArg PieceView.color (Option.some.inj hx)).symm
      have hxu : x ≠ rt c w := by intro he; subst x; unfold KingAt at hx; rw [htarget.2] at hx; exact False.elim (Piece.noConfusion (congrArg PieceView.kind (Option.some.inj hx)))
      have hxs : x ≠ ks c o := by
        intro he; subst x; unfold KingAt CastleBoard at hx
        rw [put_other _ _ _ _ hxu,put_other _ _ _ _ hxt] at hx
        unfold Strip at hx
        by_cases he : ks c o = rs c o w
        · rw [he,put_same] at hx; contradiction
        · rw [put_other _ _ _ _ he,put_same] at hx; contradiction
      have hxr : x ≠ rs c o w := by
        intro he; subst x; unfold KingAt CastleBoard Strip at hx
        rw [put_other _ _ _ _ hxu,put_other _ _ _ _ hxt,put_same] at hx; contradiction
      unfold KingAt at hx
      rw [castle_board_other _ _ _ _ _ hxs hxr hxt hxu] at hx
      exact huniq x hx

/-- Toutes les transitions conservent les origines historiques. -/
theorem legal960_origin {p q : Position} {m : Move} (h : LegalStep960 p m q) : q.origin = p.origin := by
  cases m with
  | ordinary s t o => exact h.2.2.2.2.2.1.1
  | enPassant s t => exact h.2.2.2.2.2.1
  | castle w => exact h.2.1

/-- Un droit de roque Chess960 n'est jamais recréé. -/
theorem legal960_rights_monotone {p q : Position} {m : Move} (h : LegalStep960 p m q) (c : Color) (w : Wing) :
    q.state.rights c w → p.state.rights c w := by
  cases m with
  | ordinary s t o => exact fun hr => ((h.2.2.2.2.2.1.2 c w).mp hr).1
  | enPassant s t => exact (h.2.2.2.2.2.2.1 c w).mp
  | castle v => exact fun hr => ((h.2.2.2.2.2 c w).mp hr).2

/-- L'origine est constante tout au long d'une trajectoire. -/
theorem reachable960_origin {p q : Position} (h : Reachable960 p q) : q.origin = p.origin := by
  induction h with
  | refl => rfl
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact (legal960_origin hm).trans ih

/-- La perte d'un droit est irréversible sur une trajectoire entière. -/
theorem reachable960_rights_monotone {p q : Position} (h : Reachable960 p q) (c : Color) (w : Wing) :
    q.state.rights c w → p.state.rights c w := by
  induction h with
  | refl => exact id
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact fun hr => ih (legal960_rights_monotone hm c w hr)


/-- Le roque ne modifie jamais la rangée d'origine adverse. -/
theorem castle_board_other_home (b : Material) (c d : Color) (o : Origin) (w : Wing)
    (h : d ≠ c) (x : Square) (hx : x.1 = home d) : CastleBoard b c o w x = b x := by
  have hrow : home d ≠ home c := by
    cases d <;> cases c <;> simp_all [home]
  have hne (a : Square) (ha : a.1 = home c) : x ≠ a := by
    intro he; exact hrow (hx.symm.trans ((congrArg Prod.fst he).trans ha))
  exact castle_board_other b c o w x (hne _ rfl) (hne _ rfl) (hne _ rfl) (hne _ rfl)

/-- Les pièces à l'origine de tout droit conservé sont inchangées.
La conservation repose sur les effets matériels, pas sur un filtre de sortie. -/
theorem legal960_rightsCoherent {p q : Position} {m : Move}
    (hc : RightsCoherent960 p) (h : LegalStep960 p m q) : RightsCoherent960 q := by
  intro c w hr
  have ho := legal960_origin h
  obtain ⟨hk,ht⟩ := hc c w (legal960_rights_monotone h c w hr)
  rw [ho]
  cases m with
  | ordinary src dst choice =>
    have hn := (h.2.2.2.2.2.1.2 c w).mp hr
    have hm := h.2.1
    generalize hb : q.state.board = b at hm ⊢
    clear hb
    cases hm with
    | ordinary _ hs hp =>
      have hkt : ks c (p.origin c) ≠ dst := by
        intro he; exact available_not_king hs.2.2.1 c (he ▸ hk)
      unfold KingAt at hk ⊢
      exact ⟨by rw [relocate_other _ _ _ _ _ (Ne.symm hn.2.1) hkt]; exact hk,
        by rw [relocate_other _ _ _ _ _ (Ne.symm hn.2.2.1) (Ne.symm hn.2.2.2)]; exact ht⟩
  | enPassant src dst =>
    have hm := h.2.1
    generalize hb : q.state.board = b at hm ⊢
    clear hb
    cases hm with
    | @enPassant s t v hs he =>
      obtain ⟨d,_,_,_,_,_,_,_,hv,_,_,_,_,hdst⟩ := he
      have hkeep (x : Square) (k : Kind) (hx : p.state.board x = some ⟨c,k⟩) (hn : k ≠ .pawn) :
          Relocate (put p.state.board v none) src dst ⟨p.state.turn,.pawn⟩ x = some ⟨c,k⟩ := by
        have hxs : x ≠ src := by
          intro e; subst x; exact hn (congrArg PieceView.kind (Option.some.inj (hx.symm.trans hs)))
        have hxt : x ≠ dst := by intro e; subst x; rw [hx] at hdst; contradiction
        have hxv : x ≠ v := by
          intro e; subst x; exact hn (congrArg PieceView.kind (Option.some.inj (hx.symm.trans hv)))
        rw [relocate_other _ _ _ _ _ hxs hxt,put_other _ _ _ _ hxv]; exact hx
      exact ⟨hkeep _ _ hk (by decide), hkeep _ _ ht (by decide)⟩
  | castle v =>
    have hn := ((h.2.2.2.2.2 c w).mp hr).1
    unfold KingAt at hk ⊢
    rw [h.2.2.1]
    exact ⟨by rw [castle_board_other_home _ _ _ _ _ hn _ rfl]; exact hk,
      by rw [castle_board_other_home _ _ _ _ _ hn _ rfl]; exact ht⟩

/-- Les origines admissibles restent ordonnées le long d'une trajectoire. -/
theorem reachable960_ordered_origins {p q : Position} (h : Reachable960 p q)
    (hp : ∀ c, (p.origin c).left < (p.origin c).king ∧ (p.origin c).king < (p.origin c).right) :
    ∀ c, (q.origin c).left < (q.origin c).king ∧ (q.origin c).king < (q.origin c).right := by
  rw [reachable960_origin h]; exact hp

/-- Les droits de toute position initiale valide sont matériellement cohérents. -/
theorem initial960_rightsCoherent {b : BackRank} {p : Position} (h : InitialPosition b p) : RightsCoherent960 p := by
  intro c w _
  have hm := h.2.1 c
  unfold KingAt
  rw [h.2.2.1]
  have hk := hm.2.2.1
  have hl := hm.2.2.2.1
  have hr := hm.2.2.2.2
  cases c <;> cases w <;> simp [InitialMaterial,ks,rs,home,rookFile,hk,hl,hr]

/-- La cohérence matérielle des droits est un invariant de l'accessibilité Chess960. -/
theorem reachable960_rightsCoherent {p q : Position} (h : Reachable960 p q)
    (hp : RightsCoherent960 p) : RightsCoherent960 q := by
  induction h with
  | refl => exact hp
  | tail _ hstep ih =>
    obtain ⟨m,hm⟩ := hstep
    exact legal960_rightsCoherent ih hm

theorem fromStart960_rightsCoherent {p : Position} (h : ReachableFromStart960 p) : RightsCoherent960 p := by
  obtain ⟨b,s,hi,hr⟩ := h
  exact reachable960_rightsCoherent hr (initial960_rightsCoherent hi)

open Chesslib Chesslib.Article3 Chesslib.Article2

/-- Exemples minimaux des quatre formes prévues par FIDE II.3.2.
Les origines sont compatibles avec le roi entre les tours ; l'accessibilité
historique des échiquiers artificiels n'est pas affirmée. -/
def testOrigin : CastleMode → Origin
  | .doubleMove => ⟨4,0,7⟩
  | .swap => ⟨5,0,6⟩
  | .kingOnly => ⟨4,0,5⟩
  | .rookOnly => ⟨6,0,7⟩

def testBoard960 (mode : CastleMode) : Material :=
  put (put (put (singlePiece (7,(testOrigin mode).king) ⟨.white,.king⟩)
    (0,1) (some ⟨.black,.king⟩)) (7,0) (some ⟨.white,.rook⟩))
    (7,(testOrigin mode).right) (some ⟨.white,.rook⟩)

def testPosition960 (mode : CastleMode) : Position :=
  ⟨⟨testBoard960 mode,.white,fun c _ => c = .white,none⟩, fun _ => testOrigin mode⟩

def testAfter960 (mode : CastleMode) : Position :=
  ⟨⟨CastleBoard (testBoard960 mode) .white (testOrigin mode) .short,.black,fun _ _ => False,none⟩,
    fun _ => testOrigin mode⟩

/-- Le classificateur reconnaît effectivement les quatre formes de roque. -/
theorem test_castle_mode (mode : CastleMode) : castleMode .white (testOrigin mode) .short = mode := by
  cases mode <;> decide

theorem test960_unique (mode : CastleMode) : UniqueKings (testBoard960 mode) := by
  apply unique_from_locations (wk := (7,(testOrigin mode).king)) (bk := (0,1))
  all_goals cases mode <;> unfold KingAt <;> decide

/-- Sur un échiquier dont la seule pièce noire est le roi b8, aucune case
sur la première rangée n'est contrôlée par les Noirs. -/
theorem black_king_far {b : Material} (hk : b (0,1) = some ⟨.black,.king⟩)
    (honly : ∀ s : Square, s ≠ (0,1) → (b s).map PieceView.color ≠ some .black)
    (t : Square) (ht : t.1 = 7) : ¬ AttackedBy b .black t := by
  rintro ⟨s,p,hc,hs,hgeo⟩
  have hloc : s = (0,1) := by
    by_contra hn
    exact honly s hn (by rw [hs]; simp [hc])
  subst s
  have hp := Option.some.inj (hs.symm.trans hk)
  subst p
  change KingGeometry (0,1) t at hgeo
  have hd := hgeo.2.1
  unfold dr at hd
  rw [ht] at hd
  exact (by decide : ¬ (Int.natAbs ((7 : Int) - 0) ≤ 1)) hd

/-- Quatre transitions légales complètes, pas seulement quatre effets matériels.
Les attaques initiales, de transit et finales sont contrôlées séparément. -/
theorem test960_castle_allowed (mode : CastleMode) : CastleAllowed (testPosition960 mode) .short := by
  refine ⟨?_,?_,rfl,test960_unique mode,?_,?_,?_,?_⟩
  · cases mode <;> decide
  · cases mode <;> decide
  · cases mode <;> decide
  · cases mode <;> decide
  · cases mode <;> unfold PathsClear OnSegment Within <;> decide
  · refine ⟨?_,?_,?_⟩
    · intro x hx _
      apply black_king_far (t := x)
      · cases mode <;> decide
      · cases mode <;> decide
      · exact hx.1
    · apply black_king_far
      · cases mode <;> decide
      · cases mode <;> decide
      · rfl
    · apply safe_at_known_king (castle_board_preserves_kings (test960_unique mode)
        (by cases mode <;> unfold KingAt <;> decide) (by cases mode <;> decide)
        (by cases mode <;> unfold PathsClear OnSegment Within <;> decide)) (k := kt .white .short)
      · exact (castle_board_targets _ _ _ _).1
      · apply black_king_far
        · cases mode <;> decide
        · cases mode <;> decide
        · rfl

theorem test960_castle_legal (mode : CastleMode) : LegalStep960 (testPosition960 mode) (.castle .short) (testAfter960 mode) := by
  refine ⟨test960_castle_allowed mode,rfl,rfl,rfl,rfl,?_⟩
  intro c w
  change False ↔ c ≠ Side.white ∧ c = Side.white
  cases c <;> simp

/-- Les pièces ne sont ni créées ni capturées lors d'un roque, même lorsque
les origines et destinations se chevauchent. Le comptage réutilise Mathlib
et le lemme de bilan de la v0.7. -/
theorem castle_board_count {b : Material} {c : Color} {o : Origin} {w : Wing}
    (hl : o.left < o.king) (hr : o.king < o.right)
    (hk : KingAt b c (ks c o)) (ht : b (rs c o w) = some ⟨c,.rook⟩)
    (hp : PathsClear b c o w) (d : Color) (k : Kind) :
    pieceCount (CastleBoard b c o w) d k = pieceCount b d k := by
  have hne := castle_sources_ne (c := c) (w := w) hl hr
  have hs : put b (ks c o) none (rs c o w) = some ⟨c,.rook⟩ := by
    rw [put_other _ _ _ _ (Ne.symm hne)]; exact ht
  have hkt := strip_empty hp (kt c w) (Or.inl (segment_end _ _ rfl))
  have hrt := strip_empty hp (rt c w) (Or.inr (segment_end _ _ rfl))
  have hrt' : put (Strip b (ks c o) (rs c o w)) (kt c w) (some ⟨c,.king⟩) (rt c w) = none := by
    rw [put_other _ _ _ _ (Ne.symm (castle_targets_ne c w))]; exact hrt
  have h1 := pieceCount_put_balance b (ks c o) none d k
  have h2 := pieceCount_put_balance (put b (ks c o) none) (rs c o w) none d k
  have h3 := pieceCount_put_balance (Strip b (ks c o) (rs c o w)) (kt c w) (some ⟨c,.king⟩) d k
  have h4 := pieceCount_put_balance (put (Strip b (ks c o) (rs c o w)) (kt c w) (some ⟨c,.king⟩)) (rt c w) (some ⟨c,.rook⟩) d k
  unfold KingAt at hk
  rw [hk] at h1
  rw [hs] at h2
  rw [hkt] at h3
  rw [hrt'] at h4
  simp only [reduceCtorEq, ite_false, Nat.add_zero] at h1 h2 h3 h4
  unfold Strip at h3 h4
  unfold CastleBoard Strip
  omega

/-- Les roques conservent le budget de promotion des deux couleurs. -/
theorem castle_board_preserves_budget {b : Material} {c : Color} {o : Origin} {w : Wing}
    (hl : o.left < o.king) (hr : o.king < o.right)
    (hk : KingAt b c (ks c o)) (ht : b (rs c o w) = some ⟨c,.rook⟩)
    (hp : PathsClear b c o w) (d : Color) (hb : PromotionBudget b d) :
    PromotionBudget (CastleBoard b c o w) d := by
  exact promotionBudget_mono_counts hb (fun k => le_of_eq (castle_board_count hl hr hk ht hp d k))

/-- Une rangée valide détermine au moins un état initial avec ses origines
historiques, le trait blanc et les quatre droits disponibles. -/
theorem validBackRank_has_initial {b : BackRank} (h : ValidBackRank b) : ∃ p, InitialPosition b p := by
  have hh := h
  obtain ⟨l,k,r,bl,bd,q,n1,n2,hl,hr,_,_,hlr,hk,hrr,_,_,_,_,_⟩ := h
  let p : Position := ⟨⟨InitialMaterial b,.white,fun _ _ => True,none⟩,fun _ => ⟨k,l,r⟩⟩
  exact ⟨p,hh,fun _ => ⟨hl,hr,hk,hlr,hrr⟩,rfl,rfl,rfl,fun _ _ => trivial⟩


/-- Colonnes libres, dans l'ordre de a vers h. -/
def remainingFiles (used : List (Fin 8)) : List (Fin 8) :=
  (List.finRange 8).filter (fun x => decide (x ∉ used))

/-- Énumération canonique : fou pair, fou impair, dame, paire ordonnée de
cavaliers. Les trois colonnes restantes reçoivent tour, roi, tour.
Chaque rangée est représentée par ses huit pièces de a vers h. -/
def codesForBishop (be : Fin 8) : List (List (Fin 8)) :=
    if be.val % 2 = 0 then
      (List.finRange 8).flatMap fun bo =>
        if bo.val % 2 = 1 then
          (remainingFiles [be,bo]).flatMap fun q =>
            (remainingFiles [be,bo,q]).flatMap fun n1 =>
              (remainingFiles [be,bo,q,n1]).flatMap fun n2 =>
                if n1 < n2 then
                  match remainingFiles [be,bo,q,n1,n2] with
                  | [l,k,r] => [[l,k,r,be,bo,q,n1,n2]]
                  | _ => []
                else []
        else []
    else []

/-- Énumération de toutes les colonnes possibles du premier fou. -/
def backRankCodes : List (List (Fin 8)) := (List.finRange 8).flatMap codesForBishop

def rankOfCode : List (Fin 8) → BackRank
  | [l,k,r,be,bo,q,_n1,_n2] => fun x =>
      if x = l ∨ x = r then .rook
      else if x = k then .king
      else if x = be ∨ x = bo then .bishop
      else if x = q then .queen
      else .knight
  | _ => fun _ => .pawn

def enumeratedRanks : List (List Kind) := backRankCodes.map (fun c => List.ofFn (rankOfCode c))

-- C3 (2026-12-04) : budget fini au lieu de `maxHeartbeats 0` (illimité). Mesure sous
-- Lean 4.35.0 : échec à 20 000 et succès à 50 000 (`backRankCodes_length`) ; échec à
-- 50 000 et succès à 75 000 (`codesForBishop_valid`). 400 000 laisse une marge > 5x.
set_option maxRecDepth 100000 in
set_option maxHeartbeats 400000 in
/-- Comptage de l'énumération, par réduction dans le noyau. -/
theorem backRankCodes_length : backRankCodes.length = 960 := by decide

/-- Test exhaustif des 960 codes : ordre, parité et huit colonnes distinctes. -/
def codeValid : List (Fin 8) → Bool
  | [l,k,r,be,bo,q,n1,n2] => decide (l < k ∧ k < r ∧ be.val % 2 ≠ bo.val % 2 ∧
      [l,k,r,be,bo,q,n1,n2].Nodup)
  | _ => false

-- C3 : budget fini, voir la mesure ci-dessus.
set_option maxRecDepth 100000 in
set_option maxHeartbeats 400000 in
theorem codesForBishop_valid (e : Fin 8) : (codesForBishop e).all codeValid = true := by
  have h : e = 0 ∨ e = 1 ∨ e = 2 ∨ e = 3 ∨ e = 4 ∨ e = 5 ∨ e = 6 ∨ e = 7 := by omega
  rcases h with h|h|h|h|h|h|h|h <;> subst e <;> decide

/-- La vérification est décomposée par colonne du premier fou. -/
theorem all_codes_valid : backRankCodes.all codeValid = true := by
  apply List.all_eq_true.mpr
  intro code hc
  obtain ⟨e,_,he⟩ := List.mem_flatMap.mp hc
  exact (List.all_eq_true.mp (codesForBishop_valid e)) code he

/-- Tout code qui satisfait le test représente une rangée autorisée. -/
theorem rankOfCode_valid (code : List (Fin 8)) (h : codeValid code = true) :
    ValidBackRank (rankOfCode code) := by
  unfold codeValid at h
  split at h
  · rename_i l k r be bo q n1 n2
    have hv := of_decide_eq_true h
    obtain ⟨hl,hr,hb,hn⟩ := hv
    refine ⟨l,k,r,be,bo,q,n1,n2,hl,hr,hb,hn,?_,?_,?_,?_,?_,?_,?_,?_⟩
    all_goals simp only [List.nodup_cons, List.mem_cons, List.not_mem_nil, not_false_eq_true, not_or, and_true] at hn
    all_goals simp_all [rankOfCode, eq_comm]
  · contradiction

/-- Toute rangée énumérée est valide au sens relationnel. -/
theorem enumeratedRanks_sound {code : List (Fin 8)} (h : code ∈ backRankCodes) :
    ValidBackRank (rankOfCode code) :=
  rankOfCode_valid code ((List.all_eq_true.mp all_codes_valid) code h)



/-- Les huit colonnes distinctes d'un témoin épuisent Fin 8. -/
theorem eight_files_cover (l k r be bo q n1 n2 : Fin 8)
    (hn : [l,k,r,be,bo,q,n1,n2].Nodup) (x : Fin 8) : x ∈ [l,k,r,be,bo,q,n1,n2] := by
  have hc : ([l,k,r,be,bo,q,n1,n2] : List (Fin 8)).toFinset.card = Fintype.card (Fin 8) := by
    rw [List.toFinset_card_of_nodup hn]; simp
  apply List.mem_toFinset.mp
  rw [Finset.eq_univ_of_card _ hc]
  exact Finset.mem_univ x

/-- L'ordre de la liste restante est strict, de a vers h. -/
theorem remainingFiles_sorted (used : List (Fin 8)) : (remainingFiles used).Pairwise (· < ·) := by
  apply List.Pairwise.filter
  decide

theorem mem_remainingFiles (used : List (Fin 8)) (x : Fin 8) : x ∈ remainingFiles used ↔ x ∉ used := by
  simp [remainingFiles, List.mem_finRange]

/-- Une fois fous, dame et cavaliers placés, les trois colonnes restantes
sont exactement les origines ordonnées tour-roi-tour. -/
theorem remainingFiles_rooks_king (l k r be bo q n1 n2 : Fin 8)
    (hl : l < k) (hr : k < r) (hn : [l,k,r,be,bo,q,n1,n2].Nodup) :
    remainingFiles [be,bo,q,n1,n2] = [l,k,r] := by
  have hsorted := remainingFiles_sorted [be,bo,q,n1,n2]
  have hs2 : [l,k,r].Pairwise (· < ·) := by simp [List.pairwise_cons,hl,hr,lt_trans hl hr]
  have hnd1 : (remainingFiles [be,bo,q,n1,n2]).Nodup := hsorted.nodup
  have hnd2 : [l,k,r].Nodup := hs2.nodup
  apply List.Perm.eq_of_pairwise (le := (· < ·)) (fun a b _ _ hab hba => False.elim ((lt_asymm hab) hba)) hsorted hs2
  apply (List.perm_ext_iff_of_nodup hnd1 hnd2).mpr
  intro x
  rw [mem_remainingFiles]
  have hcov := eight_files_cover l k r be bo q n1 n2 hn x
  simp only [List.nodup_cons, List.mem_cons, List.not_mem_nil, not_false_eq_true, not_or, and_true] at hn
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hcov ⊢
  aesop

/-- Tout témoin canonique apparaît dans l'énumération. -/
theorem canonical_code_mem (l k r be bo q n1 n2 : Fin 8)
    (hl : l < k) (hr : k < r) (he : be.val % 2 = 0) (ho : bo.val % 2 = 1)
    (hn12 : n1 < n2) (hn : [l,k,r,be,bo,q,n1,n2].Nodup) :
    [l,k,r,be,bo,q,n1,n2] ∈ backRankCodes := by
  have hrem := remainingFiles_rooks_king l k r be bo q n1 n2 hl hr hn
  simp only [List.nodup_cons, List.mem_cons, List.not_mem_nil, not_false_eq_true, not_or, and_true] at hn
  unfold backRankCodes
  apply List.mem_flatMap.mpr
  refine ⟨be,List.mem_finRange _,?_⟩
  unfold codesForBishop
  rw [ite_eq_left he]
  apply List.mem_flatMap.mpr
  refine ⟨bo,List.mem_finRange _,?_⟩
  rw [ite_eq_left ho]
  apply List.mem_flatMap.mpr
  refine ⟨q,(mem_remainingFiles _ _).mpr ?_,?_⟩
  · simp_all [eq_comm]
  apply List.mem_flatMap.mpr
  refine ⟨n1,(mem_remainingFiles _ _).mpr ?_,?_⟩
  · simp_all [eq_comm]
  apply List.mem_flatMap.mpr
  refine ⟨n2,(mem_remainingFiles _ _).mpr ?_,?_⟩
  · simp_all [eq_comm]
  rw [ite_eq_left hn12,hrem]
  simp

/-- Une rangée est entièrement déterminée par les huit pièces du témoin. -/
theorem witness_rank_eq {b : BackRank} (l k r be bo q n1 n2 : Fin 8)
    (hn : [l,k,r,be,bo,q,n1,n2].Nodup)
    (h1 : b l = .rook) (h2 : b k = .king) (h3 : b r = .rook)
    (h4 : b be = .bishop) (h5 : b bo = .bishop) (h6 : b q = .queen)
    (h7 : b n1 = .knight) (h8 : b n2 = .knight) :
    rankOfCode [l,k,r,be,bo,q,n1,n2] = b := by
  funext x
  have hc := eight_files_cover l k r be bo q n1 n2 hn x
  simp only [List.mem_cons,List.not_mem_nil,or_false] at hc
  simp only [List.nodup_cons,List.mem_cons,List.not_mem_nil,not_false_eq_true,not_or,and_true] at hn
  rcases hc with h|h|h|h|h|h|h|h <;> subst x <;> simp_all [rankOfCode,eq_comm]

/-- Complétude : les deux fous sont distingués par parité et les cavaliers
par ordre de colonne, sans imposer cette convention à ValidBackRank. -/
theorem backRankCodes_complete {b : BackRank} (hb : ValidBackRank b) :
    ∃ code ∈ backRankCodes, rankOfCode code = b := by
  obtain ⟨l,k,r,bl,bd,q,n1,n2,hl,hr,hpar,hn,h1,h2,h3,h4,h5,h6,h7,h8⟩ := hb
  have hne : n1 ≠ n2 := by
    simp only [List.nodup_cons,List.mem_cons,List.not_mem_nil,not_false_eq_true,not_or,and_true] at hn
    exact hn.2.2.2.2.2.2.1
  have heven : bl.val % 2 = 0 ∨ bd.val % 2 = 0 := by omega
  have hcanon (be bo u v : Fin 8)
      (he : be.val % 2 = 0) (ho : bo.val % 2 = 1) (huv : u < v)
      (hd : [l,k,r,be,bo,q,u,v].Nodup)
      (hbe : b be = .bishop) (hbo : b bo = .bishop)
      (hu : b u = .knight) (hv : b v = .knight) :
      ∃ code ∈ backRankCodes, rankOfCode code = b :=
    ⟨_,canonical_code_mem l k r be bo q u v hl hr he ho huv hd,
      witness_rank_eq l k r be bo q u v hd h1 h2 h3 hbe hbo h6 hu hv⟩
  rcases heven with he|he
  · by_cases ht : n1 < n2
    · exact hcanon bl bd n1 n2 he (by omega) ht hn h4 h5 h7 h8
    · apply hcanon bl bd n2 n1 he (by omega) (lt_of_le_of_ne (le_of_not_gt ht) (Ne.symm hne)) _ h4 h5 h8 h7
      simp only [List.nodup_cons,List.mem_cons,List.not_mem_nil,not_false_eq_true,not_or,and_true,eq_comm] at hn ⊢
      tauto
  · by_cases ht : n1 < n2
    · apply hcanon bd bl n1 n2 he (by omega) ht _ h5 h4 h7 h8
      simp only [List.nodup_cons,List.mem_cons,List.not_mem_nil,not_false_eq_true,not_or,and_true,eq_comm] at hn ⊢
      tauto
    · apply hcanon bd bl n2 n1 he (by omega) (lt_of_le_of_ne (le_of_not_gt ht) (Ne.symm hne)) _ h5 h4 h8 h7
      simp only [List.nodup_cons,List.mem_cons,List.not_mem_nil,not_false_eq_true,not_or,and_true,eq_comm] at hn ⊢
      tauto

/-- Équivalence entre la spécification relationnelle et l’énumération. -/
theorem validBackRank_iff_enumerated (b : BackRank) :
    ValidBackRank b ↔ ∃ code ∈ backRankCodes, rankOfCode code = b := by
  constructor
  · exact backRankCodes_complete
  · rintro ⟨code,hc,rfl⟩; exact enumeratedRanks_sound hc

end Chesslib.Chess960

/-! ## Propriétés temporelles Chess960 (v0.9) -/
namespace Chesslib.Chess960
open Chesslib Article3 Article9
open Classical
noncomputable section

/-- La relation de répétition Chess960 est symétrique, y compris les origines
historiques des pièces associées à un droit encore disponible. -/
theorem repetition960_symm {p q : Position} (h : RepetitionEquivalent960 p q) :
    RepetitionEquivalent960 q p := by
  refine ⟨h.1.symm, h.2.1.symm, ⟨fun c w => (h.2.2.1.1 c w).symm, ?_⟩,
    fun src dst => (h.2.2.2 src dst).symm⟩
  intro c w hr
  obtain ⟨hk, ht⟩ := h.2.2.1.2 c w ((h.2.2.1.1 c w).mpr hr)
  exact ⟨hk.symm,ht.symm⟩

/-- Transitivité de l'identité de répétition Chess960. -/
theorem repetition960_trans {p q r : Position} (h : RepetitionEquivalent960 p q)
    (k : RepetitionEquivalent960 q r) : RepetitionEquivalent960 p r := by
  refine ⟨h.1.trans k.1, h.2.1.trans k.2.1,
    ⟨fun c w => (h.2.2.1.1 c w).trans (k.2.2.1.1 c w), ?_⟩,
    fun src dst => (h.2.2.2 src dst).trans (k.2.2.2 src dst)⟩
  intro c w hr
  obtain ⟨ha,hb⟩ := h.2.2.1.2 c w hr
  obtain ⟨hc,hd⟩ := k.2.2.1.2 c w ((h.2.2.1.1 c w).mp hr)
  exact ⟨ha.trans hc,hb.trans hd⟩

/-- Lorsque les origines sont identiques, les droits booléens (vus comme Prop)
suffisent à comparer les droits Chess960. -/
theorem sameRights960_of_origin {p q : Position} (h : p.origin = q.origin) :
    SameRights960 p q ↔ SameRights p.state q.state := by
  constructor
  · exact fun h => h.1
  · intro hr; refine ⟨hr,?_⟩
    intro c w _; rw [h]; exact ⟨rfl,rfl⟩

/-- Une prise en passant différente ou un droit perdu distingue les positions. -/
theorem repetition960_right_lost {p q : Position} {c : Color} {w : Wing}
    (hp : p.state.rights c w) (hq : ¬ q.state.rights c w) : ¬ RepetitionEquivalent960 p q := by
  intro h; exact hq ((h.2.2.1.1 c w).mp hp)

theorem repetition960_ep_lost {p q : Position} {src dst : Square}
    (hp : LegalMove960 p (.enPassant src dst)) (hq : ¬ LegalMove960 q (.enPassant src dst)) :
    ¬ RepetitionEquivalent960 p q := by
  intro h; exact hq ((h.2.2.2 src dst).mp hp)

/-- La position courante est comptée exactement une fois. -/
theorem occurrences960_cons_self (p : Position) (past : List Position) :
    occurrences960 (p :: past) p = occurrences960 past p + 1 := by
  simp [occurrences960, repetition960_refl]

theorem occurrences960_cons_other {x p : Position} (past : List Position)
    (h : ¬ RepetitionEquivalent960 x p) : occurrences960 (x :: past) p = occurrences960 past p := by
  simp [occurrences960,h]

theorem occurrences960_equiv (past : List Position) {p q : Position}
    (h : RepetitionEquivalent960 p q) : occurrences960 past p = occurrences960 past q := by
  have he : ∀ x, RepetitionEquivalent960 x p ↔ RepetitionEquivalent960 x q :=
    fun x => ⟨fun hx => repetition960_trans hx h, fun hx => repetition960_trans hx (repetition960_symm h)⟩
  unfold occurrences960
  have hf : (fun x : Position => decide (RepetitionEquivalent960 x p)) =
      (fun x : Position => decide (RepetitionEquivalent960 x q)) := by
    funext x; simp only [he x]
  rw [hf]

theorem occurrences960_le_length (past : List Position) (p : Position) :
    occurrences960 past p ≤ past.length := by
  exact List.length_filter_le _ _

/-- Un historique contient sa position courante et provient de sa configuration initiale. -/
theorem history960_includes_current {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : ValidHistory960 b p past n) : ∃ rest, past = p :: rest := by
  cases h with
  | initial => exact ⟨[],rfl⟩
  | push => exact ⟨_,rfl⟩

theorem history960_reachable {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : ValidHistory960 b p past n) : ∃ start, InitialPosition b start ∧ Reachable960 start p := by
  induction h with
  | initial h => exact ⟨_,h,Relation.ReflTransGen.refl⟩
  | push _ hs ih =>
    obtain ⟨start,hi,hr⟩ := ih
    exact ⟨start,hi,Relation.ReflTransGen.tail hr ⟨_,hs⟩⟩

theorem history960_member_reaches {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : ValidHistory960 b p past n) : ∀ x ∈ past, Reachable960 x p := by
  induction h with
  | initial => intro x hx; simp at hx; subst x; exact Relation.ReflTransGen.refl
  | push _ hs ih =>
    intro x hx; simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact Relation.ReflTransGen.refl
    · exact Relation.ReflTransGen.tail (ih x hx) ⟨_,hs⟩

theorem history960_origins {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : ValidHistory960 b p past n) (x : Position) (hx : x ∈ past) : p.origin = x.origin :=
  reachable960_origin (history960_member_reaches h x hx)

theorem history960_quiet_bound {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : ValidHistory960 b p past n) : n + 1 ≤ past.length := by
  induction h with
  | initial => simp
  | @push p q past n m _ _ ih =>
    by_cases hz : Zeroing p.state m
    · rw [quiet_reset hz]; simp
    · rw [quiet_increment hz]; simp only [List.length_cons]; omega

theorem history960_occurrences_positive {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : ValidHistory960 b p past n) : 1 ≤ occurrences960 past p := by
  obtain ⟨rest,rfl⟩ := history960_includes_current h
  rw [occurrences960_cons_self]; omega

theorem fivefold960_implies_threefold {past : List Position} {p : Position}
    (h : Fivefold960 past p) : Threefold960 past p := by
  unfold Fivefold960 at h; unfold Threefold960; omega

theorem prospective960_threefold_iff {past : List Position} {p : Position} {m : Move} :
    ProspectiveThreefold960 past p m ↔ ∃ q, LegalStep960 p m q ∧ 2 ≤ occurrences960 past q := by
  unfold ProspectiveThreefold960 Threefold960
  simp only [occurrences960_cons_self]
  constructor <;> rintro ⟨q,hq,hn⟩ <;> exact ⟨q,hq,by omega⟩

theorem prospective960_fifty_iff {p : Position} {m : Move} {n : Nat} :
    ProspectiveFifty960 p m n ↔ LegalMove960 p m ∧ ¬ Zeroing p.state m ∧ 99 ≤ n := by
  unfold ProspectiveFifty960 LegalMove960 FiftyMoveGround
  by_cases hz : Zeroing p.state m
  · rw [quiet_reset hz]; simp [hz]
  · rw [quiet_increment hz]; simp [hz]

theorem mate960_excludes_automatic_draw {past : List Position} {p : Position} {n : Nat}
    (h : Checkmate960 p) : ¬ AutomaticDrawGround960 past p n := fun hd => hd.1 h

theorem gameHistory960_valid {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : GameHistory960 b p past n) : ValidHistory960 b p past n := by
  induction h with
  | initial h => exact ValidHistory960.initial h
  | push _ _ hs ih => exact ValidHistory960.push ih hs

theorem gameHistory960_cons_cons {b : BackRank} {q p : Position} {rest : List Position} {n : Nat}
    (h : GameHistory960 b q (q :: p :: rest) n) :
    ∃ k m, GameHistory960 b p (p :: rest) k ∧ ¬ MechanicalStop960 (p :: rest) p k ∧
      LegalStep960 p m q ∧ n = nextQuiet p.state m k := by
  cases h with
  | push hp hn hs =>
    obtain ⟨r,hr⟩ := history960_includes_current (gameHistory960_valid hp)
    have he := (List.cons.inj hr).1
    cases he
    exact ⟨_,_,hp,hn,hs,rfl⟩

/-- Tout état antérieur, évalué sur le suffixe correspondant à son instant,
était non terminal. -/
theorem gameHistory960_prior_nonterminal {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : GameHistory960 b p past n) :
    ∀ pre x rest, past = pre ++ x :: rest → pre ≠ [] →
      ∃ k, GameHistory960 b x (x :: rest) k ∧ ¬ MechanicalStop960 (x :: rest) x k := by
  induction h with
  | initial => intro pre x rest he hn; cases pre <;> simp_all
  | @push p q past n m hp hn hs ih =>
    intro pre x rest he hne
    cases pre with
    | nil => contradiction
    | cons a pre =>
      simp only [List.cons_append, List.cons.injEq] at he
      cases pre with
      | nil =>
        simp only [List.nil_append] at he
        obtain ⟨r,hr⟩ := history960_includes_current (gameHistory960_valid hp)
        rw [he.2] at hr
        injection hr with hxs hrs
        subst x; subst rest
        exact ⟨n,he.2 ▸ hp,he.2 ▸ hn⟩
      | cons a pre => exact ih (a :: pre) x rest he.2 (by simp)

theorem nonterminal960_quiet_lt {past : List Position} {p : Position} {n : Nat}
    (h : ¬ MechanicalStop960 past p n) : n < 150 := by
  have hm : ¬ Checkmate960 p := fun hm => h (Or.inl hm)
  by_contra! hn
  exact h (Or.inr (Or.inr (Or.inr ⟨hm,Or.inr hn⟩)))

theorem gameHistory960_quiet_le {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : GameHistory960 b p past n) : n ≤ 150 := by
  cases h with
  | initial => simp
  | @push p q past n m hp hn hs =>
    have hk := nonterminal960_quiet_lt hn
    by_cases hz : Zeroing p.state m
    · rw [quiet_reset hz]; decide
    · rw [quiet_increment hz]; omega

theorem nonterminal960_occurrences_lt {past : List Position} {p : Position} {n : Nat}
    (h : ¬ MechanicalStop960 past p n) : occurrences960 past p < 5 := by
  have hm : ¬ Checkmate960 p := fun hm => h (Or.inl hm)
  by_contra! hn
  exact h (Or.inr (Or.inr (Or.inr ⟨hm,Or.inl hn⟩)))

theorem gameHistory960_all_occurrences_lt {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : GameHistory960 b p past n) : ¬ MechanicalStop960 past p n →
      ∀ x, occurrences960 past x < 5 := by
  induction h with
  | @initial p hi => intro hn x; have := occurrences960_le_length [p] x; simp at this; omega
  | @push p q past n m hp hn hs ih =>
    intro hstop x
    by_cases he : RepetitionEquivalent960 q x
    · rw [← occurrences960_equiv (q :: past) he]
      exact nonterminal960_occurrences_lt hstop
    · rw [occurrences960_cons_other past he]; exact ih hn x

theorem gameHistory960_all_occurrences_le {b : BackRank} {p : Position} {past : List Position} {n : Nat}
    (h : GameHistory960 b p past n) (x : Position) : occurrences960 past x ≤ 5 := by
  induction h with
  | @initial p hi => have := occurrences960_le_length [p] x; simp at this; omega
  | @push p q past n m hp hn hs ih =>
    have hk := gameHistory960_all_occurrences_lt hp hn x
    by_cases he : RepetitionEquivalent960 q x
    · rw [← occurrences960_equiv (q :: past) he, occurrences960_cons_self, occurrences960_equiv past he]; omega
    · rw [occurrences960_cons_other past he]; omega

end
end Chesslib.Chess960
namespace Chesslib.Chess960
open Chesslib Chesslib.Article3 Chesslib.Article5

/-- Tout état accessible depuis un état sans coup légal est ce même état. -/
theorem no_move960_reachable_eq {p q : Position}
    (hn : ∀ m, ¬ LegalMove960 p m) (h : Reachable960 p q) : q = p := by
  induction h with
  | refl => rfl
  | tail _ hs ih =>
    obtain ⟨m,hm⟩ := hs
    subst_vars
    exact False.elim (hn m ⟨_,hm⟩)

/-- Mat et pat sont incompatibles en Chess960. -/
theorem mate960_not_pat {p : Position} (h : Checkmate960 p) : ¬ Stalemate960 p :=
  fun hp => h.2.1 hp.2.1

/-- L'absence de coups légaux caractérise mat ou pat sous unicité des rois. -/
theorem no_move960_iff_mate_or_pat {p : Position} (hu : UniqueKings p.state.board) :
    (∀ m, ¬ LegalMove960 p m) ↔ Checkmate960 p ∨ Stalemate960 p := by
  classical
  constructor
  · intro h
    by_cases hs : Safe p.state.board p.state.turn
    · exact Or.inr ⟨hu,hs,h⟩
    · exact Or.inl ⟨hu,hs,h⟩
  · rintro (h|h) <;> exact h.2.2

/-- Tout pat Chess960 est une position morte selon la définition par trajectoires. -/
theorem pat960_is_dead {p : Position} (h : Stalemate960 p) : DeadPosition960 p := by
  constructor <;> rintro ⟨q,hq,hm,_⟩ <;> have he := no_move960_reachable_eq h.2.2 hq <;> subst q <;> exact hm.2.1 h.2.1

/-- Une position morte exclut le mat déjà réalisé (trajectoire de longueur zéro). -/
theorem dead960_excludes_mate {p : Position} (h : DeadPosition960 p) : ¬ Checkmate960 p := by
  intro hm
  cases hc : other p.state.turn with
  | white => exact h.1 ⟨p,Relation.ReflTransGen.refl,hm,hc⟩
  | black => exact h.2 ⟨p,Relation.ReflTransGen.refl,hm,hc⟩

/-- La possibilité du mat se propage en remontant une trajectoire Chess960. -/
theorem mate960_possible_predecessor {p q : Position} {c : Color} (h : Reachable960 p q)
    (hm : MatePossible960 c q) : MatePossible960 c p := by
  obtain ⟨r,hr,hm,hc⟩ := hm
  exact ⟨r,h.trans hr,hm,hc⟩

/-- L'impossibilité du mat des deux couleurs est un invariant des trajectoires abstraites. -/
theorem dead960_reachable {p q : Position} (h : Reachable960 p q) (hd : DeadPosition960 p) : DeadPosition960 q :=
  ⟨fun hm => hd.1 (mate960_possible_predecessor h hm),fun hm => hd.2 (mate960_possible_predecessor h hm)⟩

/-- Un certificat fermé Chess960 exclut toutes les trajectoires vers le mat. -/
theorem certificate960_no_mate {P : Position → Prop} {p : Position} {c : Color}
    (hc : ∀ a b m, P a → LegalStep960 a m b → P b)
    (hp : P p) (hn : ∀ q, P q → ¬ (Checkmate960 q ∧ other q.state.turn = c)) : ¬ MatePossible960 c p := by
  have closed : ∀ q, Reachable960 p q → P q := by
    intro q h
    induction h with
    | refl => exact hp
    | tail _ hs ih =>
      obtain ⟨m,hm⟩ := hs
      exact hc _ _ m ih hm
  rintro ⟨q,hq,hm,ht⟩
  exact hn q (closed q hq) ⟨hm,ht⟩

/-- Le certificat est aussi nécessaire : l'ensemble des états accessibles fournit un témoin.
Il ne s'agit pas d'un algorithme de décision. -/
theorem no_mate960_iff_closed_certificate (p : Position) (c : Color) :
    ¬ MatePossible960 c p ↔ ∃ P : Position → Prop,
      (∀ a b m, P a → LegalStep960 a m b → P b) ∧ P p ∧
      (∀ q, P q → ¬ (Checkmate960 q ∧ other q.state.turn = c)) := by
  constructor
  · intro hn
    refine ⟨Reachable960 p, ?_, Relation.ReflTransGen.refl, ?_⟩
    · intro a b m ha hb
      exact ha.tail ⟨m,hb⟩
    · intro q hq hm
      exact hn ⟨q,hq,hm.1,hm.2⟩
  · rintro ⟨P,hc,hp,hn⟩
    exact certificate960_no_mate hc hp hn

/-- Deux rois seuls ne permettent aucun roque, même si des droits incohérents sont présents. -/
theorem kingsOnly960_no_castle {p q : Position} {w : Wing} (hb : KingsOnly p.state.board) :
    ¬ CastleStep p q w := by
  intro h
  have hh := hb _ _ h.1.2.2.2.2.2.1
  cases hh

/-- Le certificat des deux rois seuls s'applique à la variante : les coups ordinaires
et en passant réemploient l'effet matériel orthodoxe, et le roque est impossible. -/
theorem kingsOnly960_dead {p : Position} (hb : KingsOnly p.state.board)
    (hu : UniqueKings p.state.board) (hs : Safe p.state.board (other p.state.turn)) : DeadPosition960 p := by
  let P : Position → Prop := fun q => KingsOnly q.state.board ∧ UniqueKings q.state.board ∧ Safe q.state.board (other q.state.turn)
  have hc : ∀ a b m, P a → LegalStep960 a m b → P b := by
    intro a b m ha h
    cases m with
    | ordinary src dst choice =>
      refine ⟨material_preserves_kingsOnly ha.1 h.2.1,h.2.2.1,?_⟩
      rw [h.2.2.2.2.1,other_other]
      exact h.2.2.2.1
    | enPassant src dst =>
      refine ⟨material_preserves_kingsOnly ha.1 h.2.1,h.2.2.1,?_⟩
      rw [h.2.2.2.2.1,other_other]
      exact h.2.2.2.1
    | castle w => exact False.elim (kingsOnly960_no_castle ha.1 h)
  have hn : ∀ c q, P q → ¬ (Checkmate960 q ∧ other q.state.turn = c) := by
    intro c q hq hm
    exact kingsOnly_not_check hq.1 hq.2.2 ((inCheck_iff_not_safe hq.2.1).mpr hm.1.2.1)
  exact ⟨certificate960_no_mate hc ⟨hb,hu,hs⟩ (hn .white),certificate960_no_mate hc ⟨hb,hu,hs⟩ (hn .black)⟩
end Chesslib.Chess960
