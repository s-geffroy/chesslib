import Chesslib.Validation.Game960Check
import Chesslib.Validation.GameSegments

/-!
# Parties Chess960 longues par segments (2026-12-05)

Pendant Chess960 de `GameSegments` : mêmes instantanés `Snap` (les origines de roque,
fixes pendant toute la partie, sont celles du code de départ) ; segments vérifiés
séparément (`segBool960`), recollés sans calcul (`chain960_run`), puis
`game960_history_segments` pour `GameHistory960`.
-/
namespace Chesslib.Game960Segments
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open Chess960 GameSegments Game960Check Oracle

/-- Instantané relu en position Chess960, origines `o`. -/
def _root_.Chesslib.GameSegments.Snap.toInput960 (o : Origin) (s : Snap) : Input :=
  ⟨decodeBoard s.code, s.turn, rightsOf s, s.prev, fun _ => o, true⟩

theorem toInput960_snap (o : Origin) (i : Input) (ho : i.origin = fun _ => o) (hv : i.variant = true) :
    (snap i).toInput960 o = i := by
  cases i with
  | mk b t r p o' v =>
    simp only at ho hv
    subst ho; subst hv
    simp only [Snap.toInput960, snap, decode_encode, Input.mk.injEq, true_and, and_true]
    funext c w; cases c <;> cases w <;> rfl

def ofSnap960 (o : Origin) (P : List Snap) (q : Nat) : Hist :=
  ⟨(P.headD default).toInput960 o, P.map (Snap.toInput960 o), q⟩

def initPast960 (code : List (Fin 8)) : List Snap := [snap (start960 code)]

theorem h0_960_eq (code : List (Fin 8)) : h0_960 code = ofSnap960 (originOf code) (initPast960 code) 0 := by
  simp only [h0_960, ofSnap960, initPast960, List.headD_cons, List.map_cons, List.map_nil,
    toInput960_snap (originOf code) (start960 code) rfl rfl]

def Std960 (o : Origin) (i : Input) : Prop := i.origin = (fun _ => o) ∧ i.variant = true

theorem run960_shape (o : Origin) : ∀ (ms : List Move) (h f : Hist), run960 h ms = some f →
    (∀ j ∈ h.past, Std960 o j) → Std960 o h.cur →
    ∃ X, f.past = X ++ h.past ∧ X.length = ms.length ∧ (∀ x ∈ X, Std960 o x) ∧ f.cur = X.headD h.cur
  | [], h, f, hr, _, _ => by
    simp only [run960, Option.some.injEq] at hr; subst hr
    exact ⟨[], by simp, rfl, by simp, rfl⟩
  | m :: ms, h, f, hr, hp, hc => by
    simp only [run960] at hr
    split at hr
    · cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        have hj : Std960 o j := by
          obtain ⟨ho, hv⟩ := step_fields hs; exact ⟨ho.trans hc.1, hv.trans hc.2⟩
        obtain ⟨X, hpast, hlen, hX, hcur⟩ := run960_shape o ms _ f hr
          (fun x hx => by
            rcases List.mem_cons.mp hx with rfl | hx
            · exact hj
            · exact hp x hx) hj
        refine ⟨X ++ [j], by simp [hpast], by simp [hlen], ?_, ?_⟩
        · intro x hx
          rcases List.mem_append.mp hx with hx | hx
          · exact hX x hx
          · simp at hx; subst hx; exact hj
        · rw [hcur]; cases X <;> rfl
    · simp at hr

theorem run960_append : ∀ (h : Hist) (a b : List Move), run960 h (a ++ b) = (run960 h a).bind (run960 · b)
  | h, [], b => by simp [run960]
  | h, m :: a, b => by
    simp only [List.cons_append, run960]
    split
    · cases step h.cur m with
      | none => rfl
      | some j => simp only [Option.bind_some]; exact run960_append _ a b
    · rfl

def segBool960 (o : Origin) (P : List Snap) (q : Nat) (ms : List Move) (new : List Snap) (q' : Nat) : Bool :=
  match run960 (ofSnap960 o P q) ms with
  | some f => decide (new.length = ms.length) && decide ((f.past.take ms.length).map snap = new) &&
      decide (f.quiet = q')
  | none => false

theorem segBool960_run (o : Origin) (P : List Snap) (q : Nat) (ms : List Move) (new : List Snap) (q' : Nat)
    (hP : P ≠ []) (h : segBool960 o P q ms new q' = true) :
    run960 (ofSnap960 o P q) ms = some (ofSnap960 o (new ++ P) q') := by
  cases hr : run960 (ofSnap960 o P q) ms with
  | none => simp [segBool960, hr] at h
  | some f =>
    simp only [segBool960, hr, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨hlen, hmap⟩, hq⟩ := h
    have hstd : ∀ s : Snap, Std960 o (s.toInput960 o) := fun _ => ⟨rfl, rfl⟩
    obtain ⟨X, hpast, hX, hXs, hcur⟩ := run960_shape o ms (ofSnap960 o P q) f hr
      (fun j hj => by
        simp only [ofSnap960, List.mem_map] at hj; obtain ⟨s, -, rfl⟩ := hj; exact hstd s)
      (hstd _)
    have htake : f.past.take ms.length = X := by
      rw [hpast, ← hX, List.take_left']; rfl
    rw [htake] at hmap
    have hXeq : X = new.map (Snap.toInput960 o) := by
      rw [← hmap, List.map_map]
      conv_lhs => rw [← List.map_id X]
      apply List.map_congr_left
      intro x hx
      exact (toInput960_snap o x (hXs x hx).1 (hXs x hx).2).symm
    cases f with
    | mk cur past quiet =>
      simp only at hpast hcur hq
      simp only [ofSnap960, Option.some.injEq, Hist.mk.injEq, List.map_append]
      refine ⟨?_, by rw [hpast, hXeq]; rfl, hq⟩
      rw [hcur, hXeq]
      cases new with
      | nil => cases P with
        | nil => exact absurd rfl hP
        | cons p P => rfl
      | cons s new => rfl

def SegsOK960 (o : Origin) : List Snap → Nat → List Seg → Prop
  | _, _, [] => True
  | P, q, (ms, new, q') :: rest => segBool960 o P q ms new q' = true ∧ SegsOK960 o (new ++ P) q' rest

theorem SegsOK960_nil (o : Origin) (P : List Snap) (q : Nat) : SegsOK960 o P q [] := trivial

theorem SegsOK960_cons {o : Origin} {P : List Snap} {q : Nat} {ms : List Move} {new : List Snap} {q' : Nat}
    {rest : List Seg} (h : segBool960 o P q ms new q' = true) (hr : SegsOK960 o (new ++ P) q' rest) :
    SegsOK960 o P q ((ms, new, q') :: rest) := ⟨h, hr⟩

theorem chain960_run (o : Origin) : ∀ (segs : List Seg) (P : List Snap) (q : Nat), P ≠ [] → SegsOK960 o P q segs →
    run960 (ofSnap960 o P q) (chainMoves segs) =
      some (ofSnap960 o (chainEnd P q segs).1 (chainEnd P q segs).2)
  | [], P, q, _, _ => by simp [chainMoves, chainEnd, run960]
  | (ms, new, q') :: rest, P, q, hP, ⟨h, hr⟩ => by
    simp only [chainMoves, List.flatMap_cons, chainEnd] at *
    rw [run960_append, segBool960_run o P q ms new q' hP h, Option.bind_some]
    exact chain960_run o rest (new ++ P) q' (by simp [hP]) hr

theorem run960_pen : ∀ (ms : List Move) (h f : Hist), run960 h ms = some f → ms ≠ [] →
    h.past.head? = some h.cur → ∃ pen, play h.cur ms.dropLast = some pen ∧ f.past[1]? = some pen
  | [], _, _, _, hne, _ => absurd rfl hne
  | [m], h, f, hr, _, hh => by
    simp only [run960] at hr
    split at hr
    · cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some, Option.some.injEq] at hr
        subst hr
        refine ⟨h.cur, rfl, ?_⟩
        simp only [List.getElem?_cons_succ]
        cases hp : h.past with
        | nil => simp [hp] at hh
        | cons x xs => simp [hp] at hh; simp [hh]
    · simp at hr
  | m :: m2 :: rest, h, f, hr, _, hh => by
    simp only [run960] at hr
    split at hr
    · cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        obtain ⟨pen, hp, hf⟩ := run960_pen (m2 :: rest) _ f hr (by simp) rfl
        refine ⟨pen, ?_, hf⟩
        simp only [List.dropLast_cons_cons, play, hs, Option.bind_some]
        exact hp
    · simp at hr

abbrev Final960 (code : List (Fin 8)) (segs : List Seg) : Hist :=
  ofSnap960 (originOf code) (chainEnd (initPast960 code) 0 segs).1 (chainEnd (initPast960 code) 0 segs).2

abbrev WitnessOK960 (code : List (Fin 8)) (segs : List Seg) (wit : List Move) : Prop :=
  ((chainEnd (initPast960 code) 0 segs).1[1]?).any
    (fun pen => (play (pen.toInput960 (originOf code)) wit).any mateBool) = true

theorem game960_history_segments (code : List (Fin 8)) (P : Hist → Bool) (Q : Hist → Prop)
    (hPQ : ∀ f, Inv960 (rankOfCode code) f → P f = true → Q f) (segs : List Seg) (wit : List Move)
    (h0 : startOK code = true) (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs)
    (hw : WitnessOK960 code segs wit) (hp : P (Final960 code segs) = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧ Q f := by
  have hr := chain960_run (originOf code) segs (initPast960 code) 0 (by simp [initPast960]) hs
  rw [← h0_960_eq] at hr
  refine ⟨_, hr, ?_⟩
  have hw' : chainMoves segs ≠ [] → ∃ c pen, play (h0_960 code).cur (chainMoves segs).dropLast = some pen ∧
      MatePossible960 c (position960 pen) := by
    intro hne'
    obtain ⟨pen, hpl, hpen⟩ := run960_pen _ (h0_960 code) _ hr hne' rfl
    simp only [ofSnap960, List.getElem?_map] at hpen
    cases hs1 : (chainEnd (initPast960 code) 0 segs).1[1]? with
    | none => simp [hs1] at hpen
    | some s1 =>
      simp only [hs1, Option.map_some, Option.some.injEq] at hpen
      simp only [WitnessOK960, hs1, Option.any_some] at hw
      obtain ⟨c, hc⟩ := witness960_sound (pen := s1.toInput960 (originOf code)) rfl hw
      exact ⟨c, pen, hpl, hpen ▸ hc⟩
  have hi := run960_sound _ (h0_960 code) _ hr (inv_h0_960 code h0) hw'
  exact ⟨hi.2.2, hPQ _ hi hp⟩

/-! ## Énoncés prêts à l'emploi -/

theorem segments960_history (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet := by
  obtain ⟨f, hr, hg, -⟩ := game960_history_segments code (fun _ => true) (fun _ => True)
    (fun _ _ _ => trivial) segs wit h0 hs hw rfl
  exact ⟨f, hr, hg⟩

theorem segments960_mate (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit)
    (hp : mateBool (Final960 code segs).cur = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      Checkmate960 (position960 f.cur) :=
  game960_history_segments code (fun f => mateBool f.cur) _ (fun f hi h => mate960_sound f.cur hi.2.1 h)
    segs wit h0 hs hw hp

theorem segments960_stalemate (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit)
    (hp : stalemateBool (Final960 code segs).cur = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      Stalemate960 (position960 f.cur) :=
  game960_history_segments code (fun f => stalemateBool f.cur) _
    (fun f hi h => stalemate960_sound f.cur hi.2.1 h) segs wit h0 hs hw hp

theorem segments960_dead (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit)
    (hp : deadBool (Final960 code segs).cur = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      DeadPosition960 (position960 f.cur) :=
  game960_history_segments code (fun f => deadBool f.cur) _ (fun f _ h => dead960_sound f.cur h)
    segs wit h0 hs hw hp

theorem segments960_autoDraw (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit)
    (hp : autoDraw960Bool (Final960 code segs) = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      AutomaticDrawGround960 (f.past.map position960) (position960 f.cur) f.quiet :=
  game960_history_segments code autoDraw960Bool _ (fun f hi h => by
    simp only [autoDraw960Bool, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
    refine ⟨notMate960_sound f.cur hi.2.1 h.2, ?_⟩
    rcases h.1 with h5 | h75
    · left; unfold Fivefold960; rw [← countFast960_occ hi]; exact h5
    · right; exact h75) segs wit h0 hs hw hp

theorem segments960_threefold (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit)
    (hp : (3 ≤ occ960 (Final960 code segs) : Bool) = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      Threefold960 (f.past.map position960) (position960 f.cur) :=
  game960_history_segments code (fun f => 3 ≤ occ960 f) _ (fun f hi h3 => by
    unfold Threefold960; rw [← countFast960_occ hi]; exact of_decide_eq_true h3) segs wit h0 hs hw hp

theorem segments960_fifty (code : List (Fin 8)) (segs : List Seg) (wit : List Move) (h0 : startOK code = true)
    (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs) (hw : WitnessOK960 code segs wit)
    (hp : (100 ≤ (Final960 code segs).quiet : Bool) = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      FiftyMoveGround f.quiet :=
  game960_history_segments code (fun f => 100 ≤ f.quiet) _ (fun f _ h50 => by
    unfold FiftyMoveGround; simpa using h50) segs wit h0 hs hw hp

end Chesslib.Game960Segments
