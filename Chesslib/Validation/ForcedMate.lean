import Chesslib.Validation.FenCheck

/-!
# Mat forcé (extension de périmètre décidée par l'utilisateur le 2026-12-05)

Le périmètre RC1.1 excluait « stratégie / mat forcé ». Ce module ajoute, sans modifier
aucun énoncé existant, une définition du mat forcé sur la relation orthodoxe :

`ForcedMateIn c n s` : le camp `c`, au trait en `s`, dispose d'un coup tel que, soit
l'adversaire est mat, soit l'adversaire a au moins un coup légal et **chacune** de ses
réponses mène à une position où `c` force encore le mat en `n - 1` coups. Un pat n'est
donc jamais un succès. Les fins automatiques (répétitions, 75 coups) et les positions
mortes ne sont pas considérées : c'est le mat forcé usuel sur positions abstraites.

Certificat : un arbre de stratégie (`Strat`) proposé par un outil externe (Stockfish,
`validation/games/stockfish_mates.py`) ; `checkStrat` le vérifie en parcourant toutes
les réponses légales (`legalMoves`, énumération prouvée complète) ; `checkStrat_sound`.
`noMateIn1_sound` prouve au contraire l'**absence** de mat en un coup (non-vacuité).
-/
namespace Chesslib.ForcedMate
open Chesslib Article3 Article5 OracleMoves TransitionProofs GameCheck FenCheck

/-- `c`, au trait, force le mat en au plus `n` de ses coups. -/
def ForcedMateIn (c : Color) : Nat → State → Prop
  | 0, _ => False
  | n + 1, s => s.turn = c ∧ ∃ m t, LegalStep s m t ∧
      (Checkmate t ∨ ((∃ m', LegalMove t m') ∧ ∀ m' t', LegalStep t m' t' → ForcedMateIn c n t'))

/-- Arbre de stratégie : coup de l'attaquant, puis sous-stratégie pour chaque réponse. -/
inductive Strat where
  | node (m : Move) (replies : List (Move × Strat))

def Strat.move : Strat → Move
  | .node m _ => m

def Strat.replies : Strat → List (Move × Strat)
  | .node _ r => r

/-- Vérification calculée d'une stratégie de mat en `n` pour le camp `c`. -/
def checkStrat (c : Color) : Nat → Input → Strat → Bool
  | 0, _, _ => false
  | n + 1, i, st =>
    decide (i.turn = c) &&
    match step i st.move with
    | none => false
    | some j =>
      mateBool j ||
        (!(legalMoves j).isEmpty &&
          (legalMoves j).all fun m' =>
            match step j m', st.replies.lookup m' with
            | some k, some st' => checkStrat c n k st'
            | _, _ => false)

/-- L'état d'une transition légale est celui que calcule `step`. -/
theorem legalStep_state {i j : Input} {m : Move} {t : State} (hv : i.variant = false)
    (hs : step i m = some j) (hl : LegalStep i.state m t) : t = j.state := by
  obtain ⟨he, ht, hr, hd⟩ := (legalStep_orthodox i hv m t).mp hl
  unfold step at hs
  rw [he] at hs
  simp only [Option.map_some, Option.some.injEq] at hs
  subst hs
  cases t with
  | mk b tu r p =>
    simp only at ht hr hd he
    have hr' : r = fun c w => nextRights i m c w = true := by
      funext c w; exact propext (hr c w)
    subst hr'; subst ht; subst hd
    rfl

theorem step_some_of_legal {i : Input} {m : Move} (hv : i.variant = false) (h : LegalMove i.state m) :
    ∃ j, step i m = some j := by
  have hs := (legalMove_orthodox i hv m).mpr h
  unfold step
  cases he : legalEffect i m with
  | none => simp [he] at hs
  | some b => exact ⟨_, rfl⟩

theorem checkStrat_sound (c : Color) : ∀ (n : Nat) (i : Input) (st : Strat), i.variant = false →
    checkStrat c n i st = true → ForcedMateIn c n i.state
  | 0, _, _, _, h => by simp [checkStrat] at h
  | n + 1, i, st, hv, h => by
    simp only [checkStrat, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨hturn, h⟩ := h
    cases hs : step i st.move with
    | none => simp [hs] at h
    | some j =>
      simp only [hs, Bool.or_eq_true, Bool.and_eq_true] at h
      obtain ⟨hl, hjv⟩ := step_sound hv hs
      refine ⟨hturn, st.move, j.state, hl, ?_⟩
      rcases h with hm | ⟨hne, hall⟩
      · exact Or.inl (mateBool_sound j hjv hm)
      · right
        refine ⟨?_, ?_⟩
        · simp only [Bool.not_eq_true', List.isEmpty_eq_false_iff] at hne
          obtain ⟨m', hm'⟩ := List.exists_mem_of_ne_nil _ hne
          exact ⟨m', (enumerate_orthodox j hjv m').mp hm'⟩
        · intro m' t' hl'
          have hmem := (enumerate_orthodox j hjv m').mpr ⟨t', hl'⟩
          have hx := List.all_eq_true.mp hall m' hmem
          obtain ⟨k, hk⟩ := step_some_of_legal hjv ⟨t', hl'⟩
          rw [legalStep_state hjv hk hl']
          rw [hk] at hx
          cases hr : st.replies.lookup m' with
          | none => simp [hr] at hx
          | some st' =>
            simp only [hr] at hx
            exact checkStrat_sound c n k st' (step_sound hjv hk).2 hx

/-- Mat forcé depuis une FEN, certifié par une stratégie. -/
theorem fen_forcedMate (fen : String) (n : Nat) (st : Strat)
    (h : (fenInput fen).any (fun i => checkStrat i.turn n i st) = true) :
    ∃ i, fenInput fen = some i ∧ ForcedMateIn i.turn n i.state := by
  cases hf : fenInput fen with
  | none => simp [hf] at h
  | some i =>
    simp only [hf, Option.any_some] at h
    exact ⟨i, rfl, checkStrat_sound i.turn n i st (fenInput_variant hf) h⟩

/-! ## Absence de mat en un coup (non-vacuité de la définition) -/

/-- Complétude du test de mat : un mat au sens du modèle est reconnu par `mateBool`,
après un coup légal (le camp qui vient de jouer est en sécurité). -/
theorem mateBool_complete (i j : Input) (m : Move) (hv : i.variant = false) (hs : step i m = some j)
    (hm : Checkmate j.state) : mateBool j = true := by
  obtain ⟨hl, hjv⟩ := step_sound hv hs
  simp only [mateBool, Bool.and_eq_true, Bool.not_eq_true']
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · apply List.isEmpty_iff.mpr
    apply List.eq_nil_iff_forall_not_mem.mpr
    intro m' hm'
    exact hm.2.2 m' ((enumerate_orthodox j hjv m').mp hm')
  · have h2 := hl.2.2.1
    have h3 := hl.2.2.2.1
    have hturn : j.state.turn = other i.turn := hl.2.2.2.2.1
    have hot : other j.turn = i.turn := by
      have : j.turn = other i.turn := hturn
      rw [this]; cases i.turn <;> rfl
    rw [hot]
    exact (safeFinal_iff _ _).mpr ⟨h2, h3⟩
  · cases hsf : safeFinal j.board j.turn with
    | false => rfl
    | true =>
      obtain ⟨-, hsafe⟩ := (safeFinal_iff _ _).mp hsf
      obtain ⟨q, hk, ha⟩ := hm.2.1
      exact absurd ha (hsafe.2 q hk)

/-- Aucun coup de `c` ne mate : `c` ne force pas le mat en un coup. -/
def noMateIn1Bool (i : Input) : Bool :=
  (legalMoves i).all fun m => (step i m).all fun j => !mateBool j

theorem noMateIn1_sound (c : Color) (i : Input) (hv : i.variant = false) (h : noMateIn1Bool i = true) :
    ¬ ForcedMateIn c 1 i.state := by
  rintro ⟨-, m, t, hl, hfin⟩
  obtain ⟨j, hj⟩ := step_some_of_legal hv ⟨t, hl⟩
  have ht := legalStep_state hv hj hl
  subst ht
  have hmem := (enumerate_orthodox i hv m).mpr ⟨_, hl⟩
  have hx := List.all_eq_true.mp h m hmem
  rw [hj] at hx
  simp only [Option.all_some, Bool.not_eq_true'] at hx
  rcases hfin with hm | ⟨⟨m', t', hl'⟩, hall⟩
  · rw [mateBool_complete i j m hv hj hm] at hx; exact absurd hx (by decide)
  · exact hall m' t' hl'

/-! ## Exemples -/

/-- Mat du couloir en un coup (Td8#). -/
example : ∃ i, fenInput "6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1" = some i ∧ ForcedMateIn i.turn 1 i.state :=
  fen_forcedMate _ 1 (.node (.ordinary (7,3) (0,3) none) []) (by decide +kernel)

/-- Depuis la position initiale, les blancs ne matent pas en un coup. -/
example : ¬ ForcedMateIn .white 1 startInput.state :=
  noMateIn1_sound .white startInput rfl (by decide +kernel)

end Chesslib.ForcedMate
