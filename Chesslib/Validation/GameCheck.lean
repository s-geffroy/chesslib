import Chesslib.Validation.TransitionProofs
import Chesslib.Validation.WallProofs
open Chesslib.Vendor.Chess

/-!
# Validation formelle de parties orthodoxes (2026-12-05)

Une partie est une liste de coups `Move` jouée depuis la position initiale.
`play` la rejoue avec l'adaptateur calculable `legalEffect` ; les théorèmes
ci-dessous transportent le résultat du calcul vers la relation de transition
`LegalStep` et les conditions terminales `Checkmate` du modèle (via
`legalStep_orthodox` et `enumerate_orthodox`).

Usage : `game_mate partie (by decide +kernel)`, `game_stalemate …` ou `game_legal …`.
Le calcul est refait par le noyau Lean (`decide +kernel`) : la confiance ne
repose ni sur le compilateur (`#eval`), ni sur une évaluation native, ni sur l'outil
qui a produit la liste de coups (par exemple python-chess,
`validation/games/pgn2lean.py`).

Portée : variante orthodoxe depuis la position initiale ; légalité, mat, pat
(2026-12-05, extension 1) et illégalité d'un coup.
-/
namespace Chesslib.GameCheck
open Chesslib Article3 Article5 OracleMoves TransitionProofs CastleAudit

/-- Position initiale orthodoxe, sous forme d'entrée de l'adaptateur calculable. -/
def startInput : Input :=
  ⟨initialMaterial, .white, fun _ _ => true, none, fun _ => orthodoxOrigin, false⟩

theorem startInput_state : startInput.state = initialState := by
  simp only [Input.state, startInput, initialState]

/-- Un demi-coup calculé : `none` si le coup est illégal. -/
def step (i : Input) (m : Move) : Option Input :=
  (legalEffect i m).map fun b => ⟨b, other i.turn, nextRights i m, nextDouble i m, i.origin, i.variant⟩

/-- Rejoue une suite de coups ; `none` dès le premier coup illégal. -/
def play : Input → List Move → Option Input
  | i, [] => some i
  | i, m :: ms => (step i m).bind fun j => play j ms

/-- Mat calculé : aucun coup légal, rois uniques et camp qui vient de jouer en
sécurité (`safeFinal` de l'autre camp), roi au trait non en sécurité. -/
def mateBool (j : Input) : Bool :=
  (legalMoves j).isEmpty && safeFinal j.board (other j.turn) && !safeFinal j.board j.turn

/-- Pat calculé : aucun coup légal, rois uniques et roi au trait en sécurité. -/
def stalemateBool (j : Input) : Bool :=
  (legalMoves j).isEmpty && safeFinal j.board j.turn

private theorem decide_iff_of_inst {p : Prop} (d : Decidable p) : @decide p d = true ↔ p :=
  @decide_eq_true_iff p d

theorem safeFinal_iff (b : Material) (c : Color) :
    safeFinal b c = true ↔ UniqueKings b ∧ Safe b c := by
  unfold safeFinal; exact decide_iff_of_inst _

/-- Un demi-coup accepté est une transition de la relation `LegalStep`. -/
theorem step_sound {i j : Input} {m : Move} (hv : i.variant = false) (h : step i m = some j) :
    LegalStep i.state m j.state ∧ j.variant = false := by
  unfold step at h
  cases he : legalEffect i m with
  | none => simp [he] at h
  | some b =>
    simp only [he, Option.map_some, Option.some.injEq] at h
    subst h
    exact ⟨(legalStep_orthodox i hv m _).mpr ⟨he, rfl, fun _ _ => Iff.rfl, rfl⟩, hv⟩

/-- Un demi-coup refusé est illégal au sens de la relation. -/
theorem step_none {i : Input} {m : Move} (hv : i.variant = false) (h : step i m = none) :
    ¬ LegalMove i.state m := by
  intro hm
  have hs := (legalMove_orthodox i hv m).mpr hm
  unfold step at h
  cases he : legalEffect i m with
  | none => simp [he] at hs
  | some b => simp [he] at h

/-- Toute partie acceptée par `play` est une trajectoire légale de la relation. -/
theorem play_sound : ∀ (ms : List Move) (i j : Input), i.variant = false → play i ms = some j →
    Reachable i.state j.state ∧ j.variant = false
  | [], i, j, hv, h => by
    simp only [play, Option.some.injEq] at h; subst h; exact ⟨Relation.ReflTransGen.refl, hv⟩
  | m :: ms, i, j, hv, h => by
    simp only [play] at h
    cases hs : step i m with
    | none => simp [hs] at h
    | some k =>
      simp only [hs, Option.bind_some] at h
      obtain ⟨hl, hk⟩ := step_sound hv hs
      obtain ⟨hr, hj⟩ := play_sound ms k j hk h
      exact ⟨Relation.ReflTransGen.head ⟨m, hl⟩ hr, hj⟩

/-- Liste calculée vide ⇒ aucun coup légal au sens de la relation. -/
theorem noLegalMove_of_isEmpty (j : Input) (hv : j.variant = false)
    (hE : (legalMoves j).isEmpty = true) : NoLegalMove j.state := by
  rintro m hm
  have hmem := (enumerate_orthodox j hv m).mpr hm
  rw [List.isEmpty_iff] at hE
  simp [hE] at hmem

/-- Un mat calculé est un mat au sens de `Checkmate`. -/
theorem mateBool_sound (j : Input) (hv : j.variant = false) (h : mateBool j = true) :
    Checkmate j.state := by
  simp only [mateBool, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨⟨hE, hO⟩, hT⟩ := h
  have hU := ((safeFinal_iff _ _).mp hO).1
  refine ⟨hU, ?_, ?_⟩
  · have hns : ¬ Safe j.board j.turn := fun hs => by
      have := (safeFinal_iff j.board j.turn).mpr ⟨hU, hs⟩; simp_all
    unfold Safe at hns
    by_contra hc
    exact hns ⟨hU j.turn, fun s hk ha => hc ⟨s, hk, ha⟩⟩
  · exact noLegalMove_of_isEmpty j hv hE

/-- Un pat calculé est un pat au sens de `Stalemate`. -/
theorem stalemateBool_sound (j : Input) (hv : j.variant = false) (h : stalemateBool j = true) :
    Stalemate j.state := by
  simp only [stalemateBool, Bool.and_eq_true] at h
  obtain ⟨hE, hS⟩ := h
  obtain ⟨hU, hsafe⟩ := (safeFinal_iff _ _).mp hS
  exact ⟨hU, fun ⟨q, hk, ha⟩ => hsafe.2 q hk ha, noLegalMove_of_isEmpty j hv hE⟩

/-- Partie légale : la position atteinte est accessible depuis la position initiale. -/
theorem game_legal (ms : List Move) (h : (play startInput ms).isSome = true) :
    ∃ j, play startInput ms = some j ∧ Reachable initialState j.state := by
  cases hp : play startInput ms with
  | none => simp [hp] at h
  | some j => exact ⟨j, rfl, startInput_state ▸ (play_sound ms startInput j rfl hp).1⟩

/-- Partie légale terminée par un mat. -/
theorem game_mate (ms : List Move) (h : (play startInput ms).any mateBool = true) :
    ∃ j, play startInput ms = some j ∧ Reachable initialState j.state ∧ Checkmate j.state := by
  cases hp : play startInput ms with
  | none => simp [hp] at h
  | some j =>
    simp only [hp, Option.any_some] at h
    obtain ⟨hr, hv⟩ := play_sound ms startInput j rfl hp
    exact ⟨j, rfl, startInput_state ▸ hr, mateBool_sound j hv h⟩

/-- Partie légale terminée par un pat. -/
theorem game_stalemate (ms : List Move) (h : (play startInput ms).any stalemateBool = true) :
    ∃ j, play startInput ms = some j ∧ Reachable initialState j.state ∧ Stalemate j.state := by
  cases hp : play startInput ms with
  | none => simp [hp] at h
  | some j =>
    simp only [hp, Option.any_some] at h
    obtain ⟨hr, hv⟩ := play_sound ms startInput j rfl hp
    exact ⟨j, rfl, startInput_state ▸ hr, stalemateBool_sound j hv h⟩

/-- Coup illégal : après la partie légale `pre`, le coup `m` n'est pas légal. -/
theorem game_illegal (pre : List Move) (m : Move)
    (h : (play startInput pre).any (fun j => (step j m).isNone) = true) :
    ∃ j, play startInput pre = some j ∧ Reachable initialState j.state ∧ ¬ LegalMove j.state m := by
  cases hp : play startInput pre with
  | none => simp [hp] at h
  | some j =>
    simp only [hp, Option.any_some, Option.isNone_iff_eq_none] at h
    obtain ⟨hr, hv⟩ := play_sound pre startInput j rfl hp
    exact ⟨j, rfl, startInput_state ▸ hr, step_none hv h⟩

/-- Non-vacuité : le mat du lion (1.f3 e5 2.g4 Dh4#), vérifié par le noyau. -/
example : ∃ j, play startInput
    [.ordinary (6,5) (5,5) none, .ordinary (1,4) (3,4) none,
     .ordinary (6,6) (4,6) none, .ordinary (0,3) (4,7) none] = some j ∧
    Reachable initialState j.state ∧ Checkmate j.state :=
  game_mate _ (by decide +kernel)

end Chesslib.GameCheck
