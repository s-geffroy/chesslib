import Article5Candidate
import ArticleOneTwoCandidate

/-!
# Historique, répétitions et compteurs orthodoxes
FIDE 9.2, 9.3, 9.6. Historique du plus récent au plus ancien, incluant la position courante et la position initiale. Les seuils mécaniques sont distincts d’une réclamation et de son traitement.
-/
namespace Chesslib.M00.Article9
open Chesslib.M00.Article3 Chesslib.M00.Article5
open Classical
noncomputable section

-- Repetition depends on legal EP (not a raw FEN target). Rights persist even if
-- castle is temporarily unavailable. Equivalence with FIDE 9.2.3 on reachable
-- orthodox states is an outstanding theorem, not asserted by this definition.
def SameRights (a b : State) : Prop := ∀ c w, a.rights c w ↔ b.rights c w
/-- Compare les prises en passant réellement légales, non un simple indicateur FEN. -/
def SameEP (a b : State) : Prop := ∀ src dst,
  LegalMove a (.enPassant src dst) ↔ LegalMove b (.enPassant src dst)
/-- Même disposition, même trait, mêmes droits de roque et mêmes prises en passant légales. La conformité FIDE sur les états atteignables reste à prouver. -/
def RepetitionEquivalent (a b : State) : Prop :=
  a.board = b.board ∧ a.turn = b.turn ∧ SameRights a b ∧ SameEP a b

theorem repetition_refl (a : State) : RepetitionEquivalent a a := by
  exact ⟨rfl, rfl, fun _ _ => Iff.rfl, fun _ _ => Iff.rfl⟩
theorem repetition_symm {a b : State} (h : RepetitionEquivalent a b) :
    RepetitionEquivalent b a := by
  exact ⟨h.1.symm, h.2.1.symm, fun c w => (h.2.2.1 c w).symm,
    fun src dst => (h.2.2.2 src dst).symm⟩
theorem repetition_trans {a b c : State} (h : RepetitionEquivalent a b)
    (k : RepetitionEquivalent b c) : RepetitionEquivalent a c := by
  exact ⟨h.1.trans k.1, h.2.1.trans k.2.1,
    fun x w => (h.2.2.1 x w).trans (k.2.2.1 x w),
    fun src dst => (h.2.2.2 src dst).trans (k.2.2.2 src dst)⟩

def occurrences (past : List State) (s : State) : Nat := by
  classical
  exact (past.filter (fun t => decide (RepetitionEquivalent t s))).length

-- A castle is a quiet halfmove; promotion is a pawn move; EP is a capture.
/-- Remet le compteur à zéro pour une capture ou un coup de pion, y compris une promotion. -/
def Zeroing (s : State) : Move → Prop
  | .ordinary src dst _ => (∃ p, s.board src = some p ∧ p.kind = .pawn) ∨
      (∃ p, s.board dst = some p)
  | .enPassant _ _ => True
  | .castle _ => False

def nextQuiet (s : State) (m : Move) (n : Nat) : Nat := by
  classical
  exact if Zeroing s m then 0 else n + 1

theorem quiet_reset {s : State} {m : Move} {n : Nat} (h : Zeroing s m) :
    nextQuiet s m n = 0 := by
  simp [nextQuiet, h]
theorem quiet_increment {s : State} {m : Move} {n : Nat} (h : ¬ Zeroing s m) :
    nextQuiet s m n = n + 1 := by
  simp [nextQuiet, h]

-- Orthodox initial position, not an arbitrary FEN with a claimed clock value.
/-- Construit inductivement une trajectoire depuis la position initiale par des coups légaux abstraits. -/
inductive ValidHistory : State → List State → Nat → Prop where
  | initial : ValidHistory initialState [initialState] 0
  | push {s t : State} {past : List State} {n : Nat} {m : Move} :
      ValidHistory s past n → LegalStep s m t →
      ValidHistory t (t :: past) (nextQuiet s m n)

theorem history_includes_current {s : State} {past : List State} {n : Nat}
    (h : ValidHistory s past n) : ∃ rest, past = s :: rest := by
  cases h with
  | initial => exact ⟨[], rfl⟩
  | push => exact ⟨_, rfl⟩

/-- Seuils intrinsèques de répétition (FIDE 9.2 et 9.6.1). La demande de nulle est hors périmètre. -/
def Threefold (past : List State) (s : State) : Prop := 3 ≤ occurrences past s
def Fivefold (past : List State) (s : State) : Prop := 5 ≤ occurrences past s
/-- Un demi-coup est un coup d'un seul joueur. Cinquante coups par joueur = 100 demi-coups. -/
def FiftyMoveGround (quiet : Nat) : Prop := 100 ≤ quiet
def SeventyFiveMoveGround (quiet : Nat) : Prop := 150 ≤ quiet
/-- Conditions automatiques intrinsèques après un coup ; le mat a priorité.
L'historique doit être valide et l'état effectivement atteint. -/
def AutomaticDrawGround (past : List State) (s : State) (quiet : Nat) : Prop :=
  ¬ Checkmate s ∧ (Fivefold past s ∨ SeventyFiveMoveGround quiet)

/-- Possibilité de troisième occurrence par un coup annoncé (FIDE 9.2.1.1).
Le coup est envisagé, non joué. L'historique inclut déjà l'état courant. -/
def ProspectiveThreefold (past : List State) (s : State) (m : Move) : Prop :=
  ∃ t, LegalStep s m t ∧ Threefold (t :: past) t

/-- Possibilité d'atteindre le seuil des cinquante coups par joueur
par un coup légal envisagé (FIDE 9.3.1), sans exécuter ce coup. -/
def ProspectiveFifty (s : State) (m : Move) (n : Nat) : Prop :=
  LegalMove s m ∧ FiftyMoveGround (nextQuiet s m n)

/-- Fin intrinsèque : mat, pat, position morte ou nullité automatique.
L'accord des joueurs et les autres événements institutionnels sont exclus. -/
def MechanicalStop (past : List State) (s : State) (n : Nat) : Prop :=
  Checkmate s ∨ Stalemate s ∨ DeadPosition s ∨ AutomaticDrawGround past s n

/-- Historique depuis la position initiale orthodoxe, qui ne se poursuit
pas après une fin intrinsèque. `ValidHistory` reste la trajectoire abstraite. -/
inductive GameHistory : State → List State → Nat → Prop where
  | initial : GameHistory initialState [initialState] 0
  | push {s t : State} {past : List State} {n : Nat} {m : Move} :
      GameHistory s past n → ¬ MechanicalStop past s n → LegalStep s m t →
      GameHistory t (t :: past) (nextQuiet s m n)

/-- La règle automatique de nulle ne supprime jamais un mat. -/
theorem mate_excludes_automatic_draw {past : List State} {s : State} {n : Nat}
    (hm : Checkmate s) : ¬ AutomaticDrawGround past s n := by
  intro hd
  exact hd.1 hm

#print axioms mate_excludes_automatic_draw
end
end Chesslib.M00.Article9

/-! ## Propriétés des historiques et de la répétition (v0.9) -/
namespace Chesslib.M00.Article9
open Chesslib.M00 Article3 Article5
open Classical
noncomputable section

/-- La nouvelle occurrence est comptée exactement une fois. -/
theorem occurrences_cons_self (s : State) (past : List State) :
    occurrences (s :: past) s = occurrences past s + 1 := by
  simp [occurrences, repetition_refl]

/-- L'identité de répétition ne dépend pas du représentant choisi. -/
theorem occurrences_equiv (past : List State) {s t : State}
    (h : RepetitionEquivalent s t) : occurrences past s = occurrences past t := by
  have he : ∀ x, RepetitionEquivalent x s ↔ RepetitionEquivalent x t :=
    fun x => ⟨fun hx => repetition_trans hx h, fun hx => repetition_trans hx (repetition_symm h)⟩
  unfold occurrences
  have hf : (fun x : State => decide (RepetitionEquivalent x s)) =
      (fun x : State => decide (RepetitionEquivalent x t)) := by
    funext x
    simp only [he x]
  rw [hf]

/-- Le comptage ne dépasse jamais la longueur de l'historique. -/
theorem occurrences_le_length (past : List State) (s : State) :
    occurrences past s ≤ past.length := by
  exact List.length_filter_le _ _

/-- Un historique valide fournit une trajectoire depuis la position initiale. -/
theorem history_reachable {s : State} {past : List State} {n : Nat}
    (h : ValidHistory s past n) : OrthodoxReachable s := by
  induction h with
  | initial => exact Relation.ReflTransGen.refl
  | push _ hs ih => exact Relation.ReflTransGen.tail ih ⟨_, hs⟩

/-- Chaque position antérieure peut atteindre la position courante. -/
theorem history_member_reaches {s : State} {past : List State} {n : Nat}
    (h : ValidHistory s past n) : ∀ x ∈ past, Reachable x s := by
  induction h with
  | initial => intro x hx; simp at hx; subst x; exact Relation.ReflTransGen.refl
  | push _ hs ih =>
    intro x hx
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact Relation.ReflTransGen.refl
    · exact Relation.ReflTransGen.tail (ih x hx) ⟨_, hs⟩

/-- L'origine orthodoxe figure toujours dans l'historique. -/
theorem history_initial_mem {s : State} {past : List State} {n : Nat}
    (h : ValidHistory s past n) : initialState ∈ past := by
  induction h with
  | initial => simp
  | push _ _ ih => exact List.mem_cons_of_mem _ ih

/-- Un compteur ne peut dépasser le nombre de demi-coups joués. -/
theorem history_quiet_bound {s : State} {past : List State} {n : Nat}
    (h : ValidHistory s past n) : n + 1 ≤ past.length := by
  induction h with
  | initial => decide
  | @push s t past n m _ _ ih =>
    by_cases hz : Zeroing s m
    · rw [quiet_reset hz]; simp
    · rw [quiet_increment hz]; simp only [List.length_cons]; omega

/-- L'état courant compte au moins une fois. -/
theorem history_occurrences_positive {s : State} {past : List State} {n : Nat}
    (h : ValidHistory s past n) : 1 ≤ occurrences past s := by
  obtain ⟨rest, rfl⟩ := history_includes_current h
  rw [occurrences_cons_self]; omega

/-- Une différence de droits historiques suffit à distinguer deux états. -/
theorem repetition_right_lost {s t : State} {c : Color} {w : Wing}
    (hs : s.rights c w) (ht : ¬ t.rights c w) : ¬ RepetitionEquivalent s t := by
  intro h; exact ht ((h.2.2.1 c w).mp hs)

/-- Une différence de prise en passant réellement légale suffit aussi. -/
theorem repetition_ep_lost {s t : State} {src dst : Square}
    (hs : LegalMove s (.enPassant src dst)) (ht : ¬ LegalMove t (.enPassant src dst)) :
    ¬ RepetitionEquivalent s t := by
  intro h; exact ht ((h.2.2.2 src dst).mp hs)

/-- Les seuils ne sont pas des valeurs exactes mais des bornes inférieures. -/
theorem fivefold_implies_threefold {past : List State} {s : State}
    (h : Fivefold past s) : Threefold past s := by
  unfold Fivefold at h; unfold Threefold; omega

theorem seventyFive_implies_fifty {n : Nat} (h : SeventyFiveMoveGround n) : FiftyMoveGround n := by
  unfold SeventyFiveMoveGround at h; unfold FiftyMoveGround; omega

/-- Le roque compte comme demi-coup sans capture ni pion. -/
theorem quiet_castle (s : State) (w : Wing) (n : Nat) : nextQuiet s (.castle w) n = n + 1 := by
  apply quiet_increment; simp [Zeroing]

theorem quiet_ep (s : State) (src dst : Square) (n : Nat) : nextQuiet s (.enPassant src dst) n = 0 := by
  apply quiet_reset; trivial

theorem quiet_pawn {s : State} {src dst : Square} {choice : Option Promotion} {p : PieceView}
    (hp : s.board src = some p) (hk : p.kind = .pawn) (n : Nat) :
    nextQuiet s (.ordinary src dst choice) n = 0 := by
  apply quiet_reset; exact Or.inl ⟨p,hp,hk⟩

theorem quiet_capture {s : State} {src dst : Square} {choice : Option Promotion} {p : PieceView}
    (hp : s.board dst = some p) (n : Nat) : nextQuiet s (.ordinary src dst choice) n = 0 := by
  apply quiet_reset; exact Or.inr ⟨p,hp⟩

/-- Seuil prospectif : un coup qui remet le compteur à zéro ne convient jamais. -/
theorem prospective_fifty_iff {s : State} {m : Move} {n : Nat} :
    ProspectiveFifty s m n ↔ LegalMove s m ∧ ¬ Zeroing s m ∧ 99 ≤ n := by
  unfold ProspectiveFifty FiftyMoveGround
  by_cases hz : Zeroing s m
  · rw [quiet_reset hz]; simp [hz]
  · rw [quiet_increment hz]; simp [hz]

/-- Le coup annoncé ajoute une occurrence sans modifier l'historique d'entrée. -/
theorem prospective_threefold_iff {past : List State} {s : State} {m : Move} :
    ProspectiveThreefold past s m ↔ ∃ t, LegalStep s m t ∧ 2 ≤ occurrences past t := by
  unfold ProspectiveThreefold Threefold
  simp only [occurrences_cons_self]
  constructor <;> rintro ⟨t, ht, hn⟩ <;> exact ⟨t, ht, by omega⟩

/-- Toute partie arrêtée est d'abord une trajectoire mécanique abstraite. -/
theorem gameHistory_valid {s : State} {past : List State} {n : Nat}
    (h : GameHistory s past n) : ValidHistory s past n := by
  induction h with
  | initial => exact ValidHistory.initial
  | push _ _ hs ih => exact ValidHistory.push ih hs

/-- La tête de l'historique est l'état courant ; la tête précédente ne peut être terminale.
Le compteur précédent est celui d'un historique certifié, non un compteur inventé. -/
theorem gameHistory_cons_cons {t s : State} {rest : List State} {n : Nat}
    (h : GameHistory t (t :: s :: rest) n) :
    ∃ k m, GameHistory s (s :: rest) k ∧ ¬ MechanicalStop (s :: rest) s k ∧
      LegalStep s m t ∧ n = nextQuiet s m k := by
  cases h with
  | push hp hn hs =>
    obtain ⟨r, hr⟩ := history_includes_current (gameHistory_valid hp)
    have he := (List.cons.inj hr).1
    cases he
    exact ⟨_, _, hp, hn, hs, rfl⟩

/-- Aucun historique de partie ne possède un état antérieur terminal avec son vrai suffixe. -/
theorem gameHistory_prior_nonterminal {s : State} {past : List State} {n : Nat}
    (h : GameHistory s past n) :
    ∀ pre x rest, past = pre ++ x :: rest → pre ≠ [] →
      ∃ k, GameHistory x (x :: rest) k ∧ ¬ MechanicalStop (x :: rest) x k := by
  induction h with
  | initial => intro pre x rest he hn; cases pre <;> simp_all
  | @push s t past n m hp hn hs ih =>
    intro pre x rest he hne
    cases pre with
    | nil => contradiction
    | cons a pre =>
      simp only [List.cons_append, List.cons.injEq] at he
      cases pre with
      | nil =>
        simp only [List.nil_append] at he
        obtain ⟨r, hr⟩ := history_includes_current (gameHistory_valid hp)
        rw [he.2] at hr
        injection hr with hxs hrs
        subst x; subst rest
        exact ⟨n, he.2 ▸ hp, he.2 ▸ hn⟩
      | cons b pre => exact ih (b :: pre) x rest he.2 (by simp)

/-- Le dernier double pas ne change ni les coups ordinaires ni le roque. -/
theorem nonEP_legal_unchanged_double (s : State) (d : Option DoubleAdvance) (m : Move)
    (hn : ∀ src dst, m ≠ .enPassant src dst) :
    LegalMove s m ↔ LegalMove {s with previousDouble := d} m := by
  have transfer (a : State) (d' : Option DoubleAdvance) (t : State)
      (h : LegalStep a m t) : LegalStep {a with previousDouble := d'} m t := by
    refine ⟨h.1, ?_, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, ?_, ?_⟩
    · have hm := h.2.1
      generalize hb : t.board = b at hm ⊢
      cases hm with
      | ordinary hc hsh hp => exact MaterialStep.ordinary hc hsh hp
      | enPassant => exact (hn _ _ rfl).elim
      | castle hr hk ht hcl hs ht' => exact MaterialStep.castle hr hk ht hcl hs ht'
    · intro c w
      cases m <;> exact h.2.2.2.2.2.1 c w
    · cases m <;> exact h.2.2.2.2.2.2
  constructor <;> rintro ⟨t, ht⟩
  · exact ⟨t, transfer s d t ht⟩
  · exact ⟨t, transfer {s with previousDouble := d} s.previousDouble t ht⟩

/-- Une égalité de répétition implique les mêmes coups légaux, y compris les coups spéciaux. -/
theorem repetition_same_legal_moves {s t : State} (h : RepetitionEquivalent s t) (m : Move) :
    LegalMove s m ↔ LegalMove t m := by
  rcases h with ⟨hb, hc, hr, he⟩
  have hrights : s.rights = t.rights := by
    funext c w; exact propext (hr c w)
  have ht : {s with previousDouble := t.previousDouble} = t := by
    cases s; cases t; simp_all
  cases m with
  | enPassant src dst => exact he src dst
  | ordinary src dst choice =>
    rw [← ht]; apply nonEP_legal_unchanged_double; intro a b; simp
  | castle w =>
    rw [← ht]; apply nonEP_legal_unchanged_double; intro a b; simp

/-- Sans métadonnée de double pas il ne peut exister de prise en passant légale. -/
theorem no_double_no_legal_ep {s : State} (h : s.previousDouble = none) (src dst : Square) :
    ¬ LegalMove s (.enPassant src dst) := by
  rintro ⟨t, ht⟩
  have hm := ht.2.1
  generalize hb : t.board = b at hm
  cases hm with
  | enPassant _ hw => exact Chesslib.M00.ArticleOneTwo.ep_without_double h _ _ _ hw

/-- Cas normatif : une prise réellement légale distingue les états, à échiquier inchangé. -/
theorem ep_example_not_repetition :
    ¬ RepetitionEquivalent Chesslib.M00.ArticleOneTwo.epState
      {Chesslib.M00.ArticleOneTwo.epState with previousDouble := none} := by
  apply repetition_ep_lost (src := (3,4)) (dst := (2,3))
  · exact ⟨_, Chesslib.M00.ArticleOneTwo.ep_example_legal⟩
  · exact no_double_no_legal_ep rfl _ _

/-- Une prise en passant impossible pour toute paire de cases ne distingue pas
l'état de sa copie sans métadonnée de double pas. -/
theorem unavailable_ep_repetition {s : State} (h : ∀ src dst, ¬ LegalMove s (.enPassant src dst)) :
    RepetitionEquivalent s {s with previousDouble := none} := by
  refine ⟨rfl, rfl, fun _ _ => Iff.rfl, ?_⟩
  intro src dst
  exact ⟨fun hm => (h src dst hm).elim, fun hm => (no_double_no_legal_ep rfl src dst hm).elim⟩

/-- Le critère par droits et coups légaux est équivalent à celui par droits
et seules prises en passant : l'information historique du roque reste nécessaire. -/
theorem repetition_iff_same_moves {s t : State} : RepetitionEquivalent s t ↔
    s.board = t.board ∧ s.turn = t.turn ∧ SameRights s t ∧
      (∀ m, LegalMove s m ↔ LegalMove t m) := by
  constructor
  · intro h; exact ⟨h.1, h.2.1, h.2.2.1, repetition_same_legal_moves h⟩
  · rintro ⟨hb, hc, hr, hm⟩
    exact ⟨hb,hc,hr,fun src dst => hm (.enPassant src dst)⟩

/-- Les deux états d'une transition ne sont jamais identiques pour la répétition. -/
theorem consecutive_not_repetition {s t : State} {m : Move} (h : LegalStep s m t) :
    ¬ RepetitionEquivalent s t := by
  intro he
  exact other_ne s.turn (h.2.2.2.2.1.symm.trans he.2.1.symm)

/-- Sans arrêt intrinsèque, le seuil automatique de 75 coups n'est pas atteint. -/
theorem nonterminal_quiet_lt {past : List State} {s : State} {n : Nat}
    (h : ¬ MechanicalStop past s n) : n < 150 := by
  have hm : ¬ Checkmate s := fun hm => h (Or.inl hm)
  by_contra! hn
  exact h (Or.inr (Or.inr (Or.inr ⟨hm, Or.inr hn⟩)))

/-- Le compteur d'une partie effectivement arrêtée ne dépasse jamais 150.
Le dernier demi-coup peut atteindre 150, même s'il donne mat. -/
theorem gameHistory_quiet_le {s : State} {past : List State} {n : Nat}
    (h : GameHistory s past n) : n ≤ 150 := by
  cases h with
  | initial => decide
  | @push s t past n m hp hn hs =>
    have hk := nonterminal_quiet_lt hn
    by_cases hz : Zeroing s m
    · rw [quiet_reset hz]; decide
    · rw [quiet_increment hz]; omega

/-- Dans un état non terminal, la cinquième occurrence n'est pas atteinte. -/
theorem nonterminal_occurrences_lt {past : List State} {s : State} {n : Nat}
    (h : ¬ MechanicalStop past s n) : occurrences past s < 5 := by
  have hm : ¬ Checkmate s := fun hm => h (Or.inl hm)
  by_contra! hn
  exact h (Or.inr (Or.inr (Or.inr ⟨hm, Or.inl hn⟩)))

/-- Une occurrence non équivalente ne change pas le comptage. -/
theorem occurrences_cons_other {x s : State} (past : List State)
    (h : ¬ RepetitionEquivalent x s) : occurrences (x :: past) s = occurrences past s := by
  simp [occurrences, h]

/-- Dans une partie qui n'est pas terminée, aucune classe n'a cinq occurrences. -/
theorem gameHistory_all_occurrences_lt {s : State} {past : List State} {n : Nat}
    (h : GameHistory s past n) : ¬ MechanicalStop past s n →
      ∀ x, occurrences past x < 5 := by
  induction h with
  | initial => intro hn x; have := occurrences_le_length [initialState] x; simp at this; omega
  | @push s t past n m hp hn hs ih =>
    intro hstop x
    by_cases he : RepetitionEquivalent t x
    · rw [← occurrences_equiv (t :: past) he]
      exact nonterminal_occurrences_lt hstop
    · rw [occurrences_cons_other past he]
      exact ih hn x

/-- Même au dernier coup, aucune classe ne dépasse cinq occurrences. -/
theorem gameHistory_all_occurrences_le {s : State} {past : List State} {n : Nat}
    (h : GameHistory s past n) (x : State) : occurrences past x ≤ 5 := by
  induction h with
  | initial => have := occurrences_le_length [initialState] x; simp at this; omega
  | @push s t past n m hp hn hs ih =>
    have hk := gameHistory_all_occurrences_lt hp hn x
    by_cases he : RepetitionEquivalent t x
    · rw [← occurrences_equiv (t :: past) he, occurrences_cons_self, occurrences_equiv past he]; omega
    · rw [occurrences_cons_other past he]; omega

end
end Chesslib.M00.Article9
