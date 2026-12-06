import Chesslib.Validation.GameHistoryCheck
open Chesslib.Vendor.Chess

/-!
# Validation formelle de parties Chess960 (2026-12-05)

Pendant orthodoxe : `GameCheck` et `GameHistoryCheck`. La rangée de départ est donnée
par un code `[l, k, r, fou, fou, dame, cavalier, cavalier]` (colonnes 0–7) de
l'énumération `backRankCodes` ; `codeValid` (prouvé suffisant par `rankOfCode_valid`)
garantit `ValidBackRank`. Les origines de roque sont les colonnes du roi et des tours.

L'adaptateur calculable `legalEffect` (variante `true`) est relié à `LegalStep960` par
`legalStep_960` et `enumerate_960` ; les répétitions par `count960_eq` ; les positions
mortes par `bishopsOn960_dead`, `loneKnight960_dead`. Les énoncés portent sur les
définitions Chess960 du modèle (`Reachable960`, `Checkmate960`, `GameHistory960`, …),
y compris sa convention de transit du roque (réserve normative A2).
-/
namespace Chesslib.Game960Check
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open Chess960 RepetitionProofs OracleHistoryCounter DeadProofs Oracle

/-! ## Position de départ -/

/-- Origines de roque d'un code : colonnes du roi, de la tour gauche, de la tour droite. -/
def originOf : List (Fin 8) → Origin
  | [l, k, r, _, _, _, _, _] => ⟨k, l, r⟩
  | _ => ⟨4, 0, 7⟩

/-- Position de départ Chess960 du code. -/
def start960 (code : List (Fin 8)) : Input :=
  ⟨InitialMaterial (rankOfCode code), .white, fun _ _ => true, none, fun _ => originOf code, true⟩

instance (b : BackRank) (o : Origin) : Decidable (OriginMatches b o) := by
  unfold OriginMatches; infer_instance

/-- Contrôle calculé : code valide et origines conformes à la rangée. -/
def startOK (code : List (Fin 8)) : Bool :=
  codeValid code && decide (OriginMatches (rankOfCode code) (originOf code))

theorem start960_initial (code : List (Fin 8)) (h : startOK code = true) :
    InitialPosition (rankOfCode code) (position960 (start960 code)) := by
  simp only [startOK, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨rankOfCode_valid code h.1, fun _ => h.2, rfl, rfl, rfl, fun _ _ => rfl⟩

/-! ## Coups et trajectoires -/

theorem step960_sound {i j : Input} {m : Move} (hv : i.variant = true) (h : step i m = some j) :
    LegalStep960 (position960 i) m (position960 j) ∧ j.variant = true := by
  unfold step at h
  cases he : legalEffect i m with
  | none => simp [he] at h
  | some b =>
    simp only [he, Option.map_some, Option.some.injEq] at h
    subst h
    exact ⟨(legalStep_960 i hv m _).mpr ⟨he, rfl, rfl, fun _ _ => Iff.rfl, rfl⟩, hv⟩

theorem step960_none {i : Input} {m : Move} (hv : i.variant = true) (h : step i m = none) :
    ¬ LegalMove960 (position960 i) m := by
  intro hm
  have hs := (legalMove_960 i hv m).mpr hm
  unfold step at h
  cases he : legalEffect i m with
  | none => simp [he] at hs
  | some b => simp [he] at h

theorem play960_sound : ∀ (ms : List Move) (i j : Input), i.variant = true → play i ms = some j →
    Reachable960 (position960 i) (position960 j) ∧ j.variant = true
  | [], i, j, hv, h => by
    simp only [play, Option.some.injEq] at h; subst h; exact ⟨Relation.ReflTransGen.refl, hv⟩
  | m :: ms, i, j, hv, h => by
    simp only [play] at h
    cases hs : step i m with
    | none => simp [hs] at h
    | some k =>
      simp only [hs, Option.bind_some] at h
      obtain ⟨hl, hk⟩ := step960_sound hv hs
      obtain ⟨hr, hj⟩ := play960_sound ms k j hk h
      exact ⟨Relation.ReflTransGen.head ⟨m, hl⟩ hr, hj⟩

theorem noLegalMove960_of_isEmpty (j : Input) (hv : j.variant = true)
    (hE : (legalMoves j).isEmpty = true) : ∀ m, ¬ LegalMove960 (position960 j) m := by
  intro m hm
  have hmem := (enumerate_960 j hv m).mpr hm
  rw [List.isEmpty_iff] at hE
  simp [hE] at hmem

theorem mate960_sound (j : Input) (hv : j.variant = true) (h : mateBool j = true) :
    Checkmate960 (position960 j) := by
  simp only [mateBool, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨⟨hE, hO⟩, hT⟩ := h
  have hU := ((safeFinal_iff _ _).mp hO).1
  refine ⟨hU, fun hs => ?_, noLegalMove960_of_isEmpty j hv hE⟩
  have := (safeFinal_iff j.board j.turn).mpr ⟨hU, hs⟩; simp_all

theorem stalemate960_sound (j : Input) (hv : j.variant = true) (h : stalemateBool j = true) :
    Stalemate960 (position960 j) := by
  simp only [stalemateBool, Bool.and_eq_true] at h
  obtain ⟨hU, hS⟩ := (safeFinal_iff _ _).mp h.2
  exact ⟨hU, hS, noLegalMove960_of_isEmpty j hv h.1⟩

theorem dead960_sound (j : Input) (h : deadBool j = true) : DeadPosition960 (position960 j) := by
  simp only [deadBool, Bool.and_eq_true, Bool.or_eq_true] at h
  obtain ⟨hs, hb⟩ := h
  have hsafe := ((safeFinal_iff _ _).mp hs).2
  rcases hb with (h0 | h1) | hk
  · exact bishopsOn960_dead (bishopsOnBool_sound _ _ h0) hsafe
  · exact bishopsOn960_dead (bishopsOnBool_sound _ _ h1) hsafe
  · exact loneKnight960_dead (loneKnightBool_sound _ hk) hsafe

/-! ## Énoncés de légalité (sans historique) -/

private theorem play960_from (code : List (Fin 8)) {ms : List Move} {P : Input → Bool}
    (h : (play (start960 code) ms).any P = true) :
    ∃ j, play (start960 code) ms = some j ∧ Reachable960 (position960 (start960 code)) (position960 j) ∧
      j.variant = true ∧ P j = true := by
  cases hp : play (start960 code) ms with
  | none => simp [hp] at h
  | some j =>
    simp only [hp, Option.any_some] at h
    obtain ⟨hr, hv⟩ := play960_sound ms _ j rfl hp
    exact ⟨j, rfl, hr, hv, h⟩

theorem game960_legal (code : List (Fin 8)) (ms : List Move) (h0 : startOK code = true)
    (h : (play (start960 code) ms).isSome = true) :
    InitialPosition (rankOfCode code) (position960 (start960 code)) ∧ ∃ j, play (start960 code) ms = some j ∧
      Reachable960 (position960 (start960 code)) (position960 j) := by
  refine ⟨start960_initial code h0, ?_⟩
  obtain ⟨j, hj, hr, -, -⟩ := play960_from code (P := fun _ => true) (by
    cases hp : play (start960 code) ms <;> simp_all)
  exact ⟨j, hj, hr⟩

theorem game960_mate (code : List (Fin 8)) (ms : List Move) (h0 : startOK code = true)
    (h : (play (start960 code) ms).any mateBool = true) :
    InitialPosition (rankOfCode code) (position960 (start960 code)) ∧ ∃ j, play (start960 code) ms = some j ∧
      Reachable960 (position960 (start960 code)) (position960 j) ∧ Checkmate960 (position960 j) := by
  obtain ⟨j, hj, hr, hv, hm⟩ := play960_from code h
  exact ⟨start960_initial code h0, j, hj, hr, mate960_sound j hv hm⟩

theorem game960_stalemate (code : List (Fin 8)) (ms : List Move) (h0 : startOK code = true)
    (h : (play (start960 code) ms).any stalemateBool = true) :
    InitialPosition (rankOfCode code) (position960 (start960 code)) ∧ ∃ j, play (start960 code) ms = some j ∧
      Reachable960 (position960 (start960 code)) (position960 j) ∧ Stalemate960 (position960 j) := by
  obtain ⟨j, hj, hr, hv, hm⟩ := play960_from code h
  exact ⟨start960_initial code h0, j, hj, hr, stalemate960_sound j hv hm⟩

theorem game960_illegal (code : List (Fin 8)) (pre : List Move) (m : Move)
    (h : (play (start960 code) pre).any (fun j => (step j m).isNone) = true) :
    ∃ j, play (start960 code) pre = some j ∧ Reachable960 (position960 (start960 code)) (position960 j) ∧
      ¬ LegalMove960 (position960 j) m := by
  obtain ⟨j, hj, hr, hv, hn⟩ := play960_from code h
  exact ⟨j, hj, hr, step960_none hv (Option.isNone_iff_eq_none.mp hn)⟩

/-! ## Répétitions : comptage rapide prouvé égal à `count960` -/

/-- Partie bon marché de `key960` : disposition, trait, droits avec leurs origines. -/
def base960 (i : Input) := (allSquares.map i.board, i.turn, wings.map fun (c, w) => rightOrigin i c w)

def countFast960 (past : List Input) (i : Input) : Nat :=
  (past.filter fun x => decide (base960 x = base960 i) && epEq x i).length

theorem countFast960_eq (past : List Input) (i : Input) : countFast960 past i = count960 past i := by
  unfold countFast960 count960
  congr 1
  apply List.filter_congr
  intro x _
  apply (bool_eq_iff _ _).mpr
  rw [same960Bool_iff]
  simp only [Bool.and_eq_true, decide_eq_true_eq, epEq_iff, key960, base960, Prod.mk.injEq]
  tauto

/-! ## Historique `GameHistory960` -/

def Inv960 (b : BackRank) (h : Hist) : Prop :=
  (∀ j ∈ h.past, j.variant = true) ∧ h.cur.variant = true ∧
  GameHistory960 b (position960 h.cur) (h.past.map position960) h.quiet

def run960 : Hist → List Move → Option Hist
  | h, [] => some h
  | h, m :: ms =>
    if countFast960 h.past h.cur < 5 && h.quiet < 150 then
      (step h.cur m).bind fun j =>
        run960 ⟨j, j :: h.past, quietBool h.cur.state m h.quiet⟩ ms
    else none

def h0_960 (code : List (Fin 8)) : Hist := ⟨start960 code, [start960 code], 0⟩

theorem inv_h0_960 (code : List (Fin 8)) (h : startOK code = true) :
    Inv960 (rankOfCode code) (h0_960 code) :=
  ⟨by simp [h0_960, start960], rfl, GameHistory960.initial (start960_initial code h)⟩

theorem countFast960_occ {b : BackRank} {h : Hist} (hi : Inv960 b h) :
    countFast960 h.past h.cur = occurrences960 (h.past.map position960) (position960 h.cur) := by
  rw [countFast960_eq, count960_eq h.past h.cur hi.2.1 hi.1]

theorem run960_sound {b : BackRank} : ∀ (ms : List Move) (h f : Hist), run960 h ms = some f → Inv960 b h →
    (ms ≠ [] → ∃ c pen, play h.cur ms.dropLast = some pen ∧ MatePossible960 c (position960 pen)) →
    Inv960 b f
  | [], h, f, hr, hi, _ => by simp only [run960, Option.some.injEq] at hr; subst hr; exact hi
  | m :: ms, h, f, hr, hi, hw => by
    simp only [run960] at hr
    split at hr
    · rename_i hc
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        obtain ⟨hl, hjv⟩ := step960_sound hi.2.1 hs
        obtain ⟨c, pen, hpen, hmp⟩ := hw (List.cons_ne_nil _ _)
        have hstop : ¬ MechanicalStop960 (h.past.map position960) (position960 h.cur) h.quiet := by
          rintro (hm | hst | hd | ha)
          · exact hm.2.2 m ⟨_, hl⟩
          · exact hst.2.2 m ⟨_, hl⟩
          · have hreach := (play960_sound _ h.cur pen hi.2.1 hpen).1
            have := mate960_possible_predecessor hreach hmp
            cases c
            · exact hd.1 this
            · exact hd.2 this
          · rcases ha.2 with h5 | h75
            · exact absurd h5 (by have := countFast960_occ hi; unfold Fivefold960; omega)
            · exact absurd h75 (by unfold SeventyFiveMoveGround; omega)
        have hi' : Inv960 b ⟨j, j :: h.past, quietBool h.cur.state m h.quiet⟩ := by
          refine ⟨?_, hjv, ?_⟩
          · intro x hx
            rcases List.mem_cons.mp hx with rfl | hx
            · exact hjv
            · exact hi.1 x hx
          · rw [quietBool_eq]
            exact GameHistory960.push hi.2.2 hstop hl
        refine run960_sound ms _ f hr hi' ?_
        intro hne
        cases ms with
        | nil => exact absurd rfl hne
        | cons b bs =>
          refine ⟨c, pen, ?_, hmp⟩
          simpa [List.dropLast, play, hs] using hpen
    · simp at hr

theorem witness960_sound {pen : Input} {wit : List Move} (hv : pen.variant = true)
    (h : (play pen wit).any mateBool = true) : ∃ c, MatePossible960 c (position960 pen) := by
  cases hp : play pen wit with
  | none => simp [hp] at h
  | some k =>
    simp only [hp, Option.any_some] at h
    obtain ⟨hr, hkv⟩ := play960_sound wit pen k hv hp
    exact ⟨other (position960 k).state.turn, position960 k, hr, mate960_sound k hkv h, rfl⟩

def historyBool960 (code : List (Fin 8)) (P : Hist → Bool) (ms wit : List Move) : Bool :=
  startOK code && (run960 (h0_960 code) ms).any P &&
    (ms.isEmpty || (play (start960 code) ms.dropLast).any fun pen => (play pen wit).any mateBool)

theorem game960_history_with (code : List (Fin 8)) (P : Hist → Bool) (Q : Hist → Prop)
    (hPQ : ∀ f, Inv960 (rankOfCode code) f → P f = true → Q f) (ms wit : List Move)
    (h : historyBool960 code P ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧ Q f := by
  simp only [historyBool960, Bool.and_eq_true, Bool.or_eq_true, List.isEmpty_iff] at h
  obtain ⟨⟨h0, hP⟩, hw⟩ := h
  cases hr : run960 (h0_960 code) ms with
  | none => simp [hr] at hP
  | some f =>
    have hw' : ms ≠ [] → ∃ c pen, play (h0_960 code).cur ms.dropLast = some pen ∧
        MatePossible960 c (position960 pen) := by
      intro hne
      rcases hw with he | hw
      · exact absurd he hne
      · cases hp : play (start960 code) ms.dropLast with
        | none => simp [hp] at hw
        | some pen =>
          simp only [hp, Option.any_some] at hw
          have hv := (play960_sound _ (start960 code) pen rfl hp).2
          obtain ⟨c, hc⟩ := witness960_sound hv hw
          exact ⟨c, pen, hp, hc⟩
    have hi := run960_sound ms (h0_960 code) f hr (inv_h0_960 code h0) hw'
    simp only [hr, Option.any_some] at hP
    exact ⟨f, rfl, hi.2.2, hPQ f hi hP⟩

/-! ### Qualification de la position finale -/

def occ960 (f : Hist) : Nat := countFast960 f.past f.cur

def notMate960Bool (j : Input) : Bool := safeFinal j.board j.turn || !(legalMoves j).isEmpty

theorem notMate960_sound (j : Input) (hv : j.variant = true) (h : notMate960Bool j = true) :
    ¬ Checkmate960 (position960 j) := by
  intro hm
  simp only [notMate960Bool, Bool.or_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff] at h
  rcases h with hs | hne
  · exact hm.2.1 ((safeFinal_iff _ _).mp hs).2
  · obtain ⟨m, hmem⟩ := List.exists_mem_of_ne_nil _ hne
    exact hm.2.2 m ((enumerate_960 j hv m).mp hmem)

def autoDraw960Bool (f : Hist) : Bool := (5 ≤ occ960 f || 150 ≤ f.quiet) && notMate960Bool f.cur

theorem game960_history (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code (fun _ => true) ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet := by
  obtain ⟨f, hr, hg, -⟩ := game960_history_with code _ (fun _ => True) (fun _ _ _ => trivial) ms wit h
  exact ⟨f, hr, hg⟩

theorem game960_history_mate (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code (fun f => mateBool f.cur) ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      Checkmate960 (position960 f.cur) :=
  game960_history_with code _ _ (fun f hi hm => mate960_sound f.cur hi.2.1 hm) ms wit h

theorem game960_history_stalemate (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code (fun f => stalemateBool f.cur) ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      Stalemate960 (position960 f.cur) :=
  game960_history_with code _ _ (fun f hi hm => stalemate960_sound f.cur hi.2.1 hm) ms wit h

theorem game960_history_dead (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code (fun f => deadBool f.cur) ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      DeadPosition960 (position960 f.cur) :=
  game960_history_with code _ _ (fun f _ hd => dead960_sound f.cur hd) ms wit h

theorem game960_history_autoDraw (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code autoDraw960Bool ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      AutomaticDrawGround960 (f.past.map position960) (position960 f.cur) f.quiet :=
  game960_history_with code _ _ (fun f hi h => by
    simp only [autoDraw960Bool, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
    refine ⟨notMate960_sound f.cur hi.2.1 h.2, ?_⟩
    rcases h.1 with h5 | h75
    · left; unfold Fivefold960; rw [← countFast960_occ hi]; exact h5
    · right; exact h75) ms wit h

theorem game960_history_threefold (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code (fun f => 3 ≤ occ960 f) ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      Threefold960 (f.past.map position960) (position960 f.cur) :=
  game960_history_with code _ _ (fun f hi h3 => by
    unfold Threefold960; rw [← countFast960_occ hi]; exact of_decide_eq_true h3) ms wit h

theorem game960_history_fifty (code : List (Fin 8)) (ms wit : List Move)
    (h : historyBool960 code (fun f => 100 ≤ f.quiet) ms wit = true) :
    ∃ f, run960 (h0_960 code) ms = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      FiftyMoveGround f.quiet :=
  game960_history_with code _ _ (fun f _ h50 => by unfold FiftyMoveGround; simpa using h50) ms wit h

/-! ## Non-vacuité -/

/-- Rangée BBQNNRKR (code : tours f/h, roi g, fous a/b, dame c, cavaliers d/e) : départ conforme. -/
example : startOK [5, 6, 7, 0, 1, 2, 3, 4] = true := by decide +kernel

/-- Le code orthodoxe RNBQKBNR est une des 960 rangées. -/
example : startOK [0, 4, 7, 2, 5, 3, 1, 6] = true := by decide +kernel

/-- Un code invalide (roi hors des tours) est refusé. -/
example : startOK [4, 0, 7, 2, 5, 3, 1, 6] = false := by decide +kernel

end Chesslib.Game960Check
