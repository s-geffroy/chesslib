import Chesslib.Validation.GameCheck
import Chesslib.Validation.RepetitionProofs
import Chesslib.Validation.OracleHistoryCounter
import Chesslib.Validation.DeadPositionProofs
open Chesslib.Vendor.Chess

/-!
# Validation formelle d'une partie sous `GameHistory` (article 9, 2026-12-05)

`GameHistory` (Article 9) est l'historique d'une partie orthodoxe qui ne se
poursuit jamais après une fin intrinsèque (`MechanicalStop` : mat, pat, position
morte, quintuple répétition, 75 coups). Pour chaque coup joué, il faut donc
établir que la position de départ du coup n'était pas une fin :

* mat et pat : exclus par l'existence du coup légal joué ;
* quintuple répétition et 75 coups : exclus par calcul (`countFast`, prouvé égal
  à `countOrthodox` puis à `occurrences` ; compteur `quietBool` = `nextQuiet`) ;
* position morte : exclue par une **ligne témoin** de mat (coopérative) jouée
  depuis l'avant-dernière position ; toutes les positions antérieures y mènent,
  donc aucune n'est morte (`mate_possible_predecessor`).

La ligne témoin est un certificat proposé par un outil externe (recherche
coopérative, Stockfish, voir `validation/games/`) ; le noyau la revérifie.

Performance (noyau) : le rejeu est calculé une seule fois (`historyBool P`), et la
comparaison des prises en passant est restreinte aux couples candidats déterminés
par le dernier double pas (`epCand`, `epEq_iff`), au lieu des 4096 couples de
`epBits` ; mesuré : partie de l'Opéra 308 s → 12 s.

La position finale est ensuite qualifiée : mat, pat, position morte (certificats
`bishopsOn_dead`, `loneKnight_dead`), répétitions triple / quintuple, seuils des
50 / 75 coups, fin intrinsèque `MechanicalStop`.
-/
namespace Chesslib.GameHistoryCheck
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck
open RepetitionProofs OracleHistoryCounter DeadProofs Oracle

/-! ## Comptage exact et rapide des répétitions

`countOrthodox` (prouvé égal à `occurrences`) compare des clés contenant 4096 bits
de prise en passant. Une prise en passant légale n'est possible que sur des couples
de cases déterminés par le dernier double pas (`EpWitness`) : on ne compare que
ceux-là (`epEq`), ce qui est prouvé équivalent (`countFast_eq`). -/

open Chesslib.Instances in
/-- Couples candidats à une prise en passant, déterminés par le dernier double pas. -/
def epCand (i : Input) : List (Square × Square) :=
  match i.prev with
  | none => []
  | some d =>
    (allSquares.filter fun s => decide (s.1 = d.toSquare.1 ∧ (dc s d.toSquare).natAbs = 1)).flatMap
      fun s => (allSquares.filter fun t =>
        decide (t.2 = d.toSquare.2 ∧ PawnControl (forward i.turn) s t)).map (s, ·)

/-- Bit de prise en passant d'`epBits`. -/
def bitEP (i : Input) : Square × Square → Bool :=
  fun (s, t) => (legalEffect i (.enPassant s t)).isSome

theorem epBits_eq (i : Input) : epBits i = pairs.map (bitEP i) := rfl

open Chesslib.Instances in
theorem mem_epCand (i : Input) (s t : Square) (h : bitEP i (s, t) = true) : (s, t) ∈ epCand i := by
  simp only [bitEP] at h
  have he : (effect i (.enPassant s t)).isSome = true := by
    cases hx : effect i (.enPassant s t) with
    | none => simp [legalEffect, hx] at h
    | some _ => rfl
  cases hp : i.prev with
  | none => simp [effect, hp] at he
  | some d =>
    simp only [effect, hp, Option.bind_eq_bind, Option.bind_some] at he
    split at he
    · rename_i hc
      obtain ⟨d', hd', -, hv, -, -, -, -, -, hs1, hdc, ht2, hpc, -⟩ := hc.2
      have hdd : d' = d := by
        have : i.state.previousDouble = some d := hp
        rw [this] at hd'; exact (Option.some.inj hd').symm
      subst hdd
      simp only [epCand, hp, List.mem_flatMap, List.mem_filter, List.mem_map, decide_eq_true_eq]
      exact ⟨s, ⟨square_mem s, hs1, hdc⟩, t, ⟨square_mem t, ht2, hpc⟩, rfl⟩
    · simp at he

/-- Égalité des bits de prise en passant, testée sur les seuls candidats. -/
def epEq (i j : Input) : Bool := (epCand i ++ epCand j).all fun p => bitEP i p == bitEP j p

theorem epEq_iff (i j : Input) : epEq i j = true ↔ epBits i = epBits j := by
  rw [epBits_eq, epBits_eq, List.map_inj_left]
  constructor
  · intro h p _
    by_cases hc : p ∈ epCand i ++ epCand j
    · exact beq_iff_eq.mp (List.all_eq_true.mp h p hc)
    · have hi : bitEP i p = false := by
        by_contra hb
        exact hc (List.mem_append_left _ (mem_epCand i p.1 p.2 (by simpa using hb)))
      have hj : bitEP j p = false := by
        by_contra hb
        exact hc (List.mem_append_right _ (mem_epCand j p.1 p.2 (by simpa using hb)))
      rw [hi, hj]
  · intro h
    apply List.all_eq_true.mpr
    intro p _
    rw [h p (pair_mem p.1 p.2)]
    exact beq_self_eq_true _

/-- Partie bon marché de la clé de répétition : disposition, trait, droits. -/
def baseKey (i : Input) := (allSquares.map i.board, i.turn, wings.map fun (c, w) => i.rights c w)

/-- Occurrences calculées rapidement (la position courante incluse si présente). -/
def countFast (past : List Input) (i : Input) : Nat :=
  (past.filter fun x => decide (baseKey x = baseKey i) && epEq x i).length

theorem countFast_eq (past : List Input) (i : Input) : countFast past i = countOrthodox past i := by
  unfold countFast countOrthodox
  congr 1
  apply List.filter_congr
  intro x _
  apply (RepetitionProofs.bool_eq_iff _ _).mpr
  simp only [Bool.and_eq_true, decide_eq_true_eq, epEq_iff, orthodoxKey, baseKey, Prod.mk.injEq]
  tauto

/-- État du rejeu : position courante, historique (position courante en tête),
compteur de demi-coups sans prise ni coup de pion. -/
structure Hist where
  cur : Input
  past : List Input
  quiet : Nat

/-- Invariant : variante orthodoxe, historique `GameHistory`. -/
def Inv (h : Hist) : Prop :=
  (∀ j ∈ h.past, j.variant = false) ∧
  h.cur.variant = false ∧ GameHistory h.cur.state (h.past.map Input.state) h.quiet

/-- Rejeu sous `GameHistory` : avant chaque coup, la position ne doit être ni une
quintuple répétition ni au seuil des 75 coups ; le coup doit être légal. -/
def run : Hist → List Move → Option Hist
  | h, [] => some h
  | h, m :: ms =>
    if countFast h.past h.cur < 5 && h.quiet < 150 then
      (step h.cur m).bind fun j =>
        run ⟨j, j :: h.past, quietBool h.cur.state m h.quiet⟩ ms
    else none

/-- Début de partie. -/
def h0 : Hist := ⟨startInput, [startInput], 0⟩

theorem inv_h0 : Inv h0 := by
  refine ⟨by simp [h0, startInput], rfl, ?_⟩
  show GameHistory startInput.state [startInput.state] 0
  rw [startInput_state]; exact GameHistory.initial

theorem run_play : ∀ (ms : List Move) (h f : Hist), run h ms = some f → play h.cur ms = some f.cur
  | [], h, f, hr => by simp only [run, Option.some.injEq] at hr; subst hr; rfl
  | m :: ms, h, f, hr => by
    simp only [run] at hr
    split at hr
    · cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        simp only [play, hs, Option.bind_some]
        exact run_play ms _ f hr
    · simp at hr

theorem countFast_occ {h : Hist} (hi : Inv h) :
    countFast h.past h.cur = occurrences (h.past.map Input.state) h.cur.state := by
  rw [countFast_eq, countOrthodox_eq h.past h.cur hi.2.1 hi.1]

/-- Correction du rejeu : l'invariant `GameHistory` est préservé, pourvu qu'une
ligne de mat existe depuis l'avant-dernière position. -/
theorem run_sound : ∀ (ms : List Move) (h f : Hist), run h ms = some f → Inv h →
    (ms ≠ [] → ∃ c pen, play h.cur ms.dropLast = some pen ∧ Article5.MatePossible c pen.state) → Inv f
  | [], h, f, hr, hi, _ => by simp only [run, Option.some.injEq] at hr; subst hr; exact hi
  | m :: ms, h, f, hr, hi, hw => by
    simp only [run] at hr
    split at hr
    · rename_i hc
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        obtain ⟨hl, hjv⟩ := step_sound hi.2.1 hs
        obtain ⟨c, pen, hpen, hmp⟩ := hw (List.cons_ne_nil _ _)
        have hstop : ¬ MechanicalStop (h.past.map Input.state) h.cur.state h.quiet := by
          rintro (hm | hst | hd | ha)
          · exact hm.2.2 m ⟨_, hl⟩
          · exact hst.2.2 m ⟨_, hl⟩
          · have hreach := (play_sound _ h.cur pen hi.2.1 hpen).1
            have := mate_possible_predecessor hreach hmp
            cases c
            · exact hd.1 this
            · exact hd.2 this
          · rcases ha.2 with h5 | h75
            · exact absurd h5 (by have := countFast_occ hi; unfold Fivefold; omega)
            · exact absurd h75 (by unfold SeventyFiveMoveGround; omega)
        have hi' : Inv ⟨j, j :: h.past, quietBool h.cur.state m h.quiet⟩ := by
          refine ⟨?_, hjv, ?_⟩
          · intro x hx
            rcases List.mem_cons.mp hx with rfl | hx
            · exact hjv
            · exact hi.1 x hx
          · rw [quietBool_eq]
            exact GameHistory.push hi.2.2 hstop hl
        refine run_sound ms _ f hr hi' ?_
        intro hne
        cases ms with
        | nil => exact absurd rfl hne
        | cons b bs =>
          refine ⟨c, pen, ?_, hmp⟩
          simpa [List.dropLast, play, hs] using hpen
    · simp at hr

/-- Ligne témoin : depuis `pen`, la suite `wit` mène à un mat. -/
theorem witness_sound {pen : Input} {wit : List Move} (hv : pen.variant = false)
    (h : (play pen wit).any mateBool = true) : ∃ c, Article5.MatePossible c pen.state := by
  cases hp : play pen wit with
  | none => simp [hp] at h
  | some k =>
    simp only [hp, Option.any_some] at h
    obtain ⟨hr, hkv⟩ := play_sound wit pen k hv hp
    exact ⟨other k.state.turn, k.state, hr, mateBool_sound k hkv h, rfl⟩

/-- Contrôle calculé : la partie est jouée sous `GameHistory`, et `wit` est une ligne
de mat depuis l'avant-dernière position (inutile pour une partie vide). -/
def witnessBool (ms wit : List Move) : Bool :=
  ms.isEmpty || (play startInput ms.dropLast).any fun pen => (play pen wit).any mateBool

/-- Contrôle calculé : la partie est jouée sous `GameHistory` (rejeu calculé une seule
fois), la position finale vérifie `P`, et `wit` est une ligne de mat témoin depuis
l'avant-dernière position. -/
def historyBool (P : Hist → Bool) (ms wit : List Move) : Bool :=
  (run h0 ms).any P && witnessBool ms wit

/-- Théorème générique : la partie est un historique `GameHistory`, et la position
finale vérifie `Q` dès que le test calculé `P` est vrai. -/
theorem game_history_with (P : Hist → Bool) (Q : Hist → Prop)
    (hPQ : ∀ f, Inv f → P f = true → Q f) (ms wit : List Move)
    (h : historyBool P ms wit = true) :
    ∃ f, run h0 ms = some f ∧
      GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧ Q f := by
  simp only [historyBool, witnessBool, Bool.and_eq_true, Bool.or_eq_true, List.isEmpty_iff] at h
  obtain ⟨hP, hw⟩ := h
  cases hr : run h0 ms with
  | none => simp [hr] at hP
  | some f =>
    have hw' : ms ≠ [] → ∃ c pen, play h0.cur ms.dropLast = some pen ∧
        Article5.MatePossible c pen.state := by
      intro hne
      rcases hw with he | hw
      · exact absurd he hne
      · cases hp : play startInput ms.dropLast with
        | none => simp [hp] at hw
        | some pen =>
          simp only [hp, Option.any_some] at hw
          have hv := (play_sound _ startInput pen rfl hp).2
          obtain ⟨c, hc⟩ := witness_sound hv hw
          exact ⟨c, pen, hp, hc⟩
    have hi := run_sound ms h0 f hr inv_h0 hw'
    simp only [hr, Option.any_some] at hP
    exact ⟨f, rfl, hi.2.2, hPQ f hi hP⟩

/-- La partie est un historique `GameHistory` (sans qualification de la fin). -/
theorem game_history (ms wit : List Move) (h : historyBool (fun _ => true) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet := by
  obtain ⟨f, hr, hg, -⟩ := game_history_with (fun _ => true) (fun _ => True)
    (fun _ _ _ => trivial) ms wit h
  exact ⟨f, hr, hg⟩

/-! ## Qualification de la position finale -/

theorem mate_final (f : Hist) (hi : Inv f) (hm : mateBool f.cur = true) : Checkmate f.cur.state :=
  mateBool_sound f.cur hi.2.1 hm

theorem stalemate_final (f : Hist) (hi : Inv f) (hm : stalemateBool f.cur = true) :
    Stalemate f.cur.state :=
  stalemateBool_sound f.cur hi.2.1 hm

/-- Nombre calculé d'occurrences de la position finale (elle-même incluse). -/
def occ (f : Hist) : Nat := countFast f.past f.cur

theorem occ_eq (f : Hist) (hi : Inv f) : occ f = occurrences (f.past.map Input.state) f.cur.state :=
  countFast_occ hi

/-- Le roi au trait n'est pas mat : il est en sécurité, ou il a un coup légal. -/
def notMateBool (j : Input) : Bool := safeFinal j.board j.turn || !(legalMoves j).isEmpty

theorem notMate_sound (j : Input) (hv : j.variant = false) (h : notMateBool j = true) :
    ¬ Checkmate j.state := by
  intro hm
  simp only [notMateBool, Bool.or_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff] at h
  rcases h with hs | hne
  · obtain ⟨-, hsafe⟩ := (safeFinal_iff _ _).mp hs
    obtain ⟨q, hk, ha⟩ := hm.2.1
    exact hsafe.2 q hk ha
  · obtain ⟨m, hmem⟩ := List.exists_mem_of_ne_nil _ hne
    exact hm.2.2 m ((enumerate_orthodox j hv m).mp hmem)

/-- Nulle automatique (quintuple répétition ou 75 coups, mat exclu). -/
def autoDrawBool (f : Hist) : Bool := (5 ≤ occ f || 150 ≤ f.quiet) && notMateBool f.cur

theorem autoDraw_final (f : Hist) (hi : Inv f) (h : autoDrawBool f = true) :
    AutomaticDrawGround (f.past.map Input.state) f.cur.state f.quiet := by
  simp only [autoDrawBool, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  refine ⟨notMate_sound f.cur hi.2.1 h.2, ?_⟩
  rcases h.1 with h5 | h75
  · left; unfold Fivefold; rw [← occ_eq f hi]; exact h5
  · right; exact h75

/-! ### Positions mortes par insuffisance de matériel (certificats existants) -/

/-- Seuls des rois et des fous sur des cases de parité `z`. -/
def bishopsOnBool (b : Material) (z : Nat) : Bool :=
  allSquares.all fun s => match b s with
    | none => true
    | some p => p.kind == .king || (p.kind == .bishop && parity s == z)

theorem bishopsOnBool_sound (b : Material) (z : Nat) (h : bishopsOnBool b z = true) :
    BishopsOn b z := by
  intro s p hp
  have hs := List.all_eq_true.mp h s (square_mem s)
  simp only [hp] at hs
  simpa [Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq] using hs

def isKnight : Option PieceView → Bool
  | some p => p.kind == .knight
  | none => false

/-- Seuls des rois et au plus un cavalier. -/
def loneKnightBool (b : Material) : Bool :=
  (allSquares.all fun s => match b s with
    | none => true
    | some p => p.kind == .king || p.kind == .knight) &&
  (allSquares.all fun s => allSquares.all fun t => !(isKnight (b s) && isKnight (b t)) || s == t)

theorem loneKnightBool_sound (b : Material) (h : loneKnightBool b = true) : LoneKnight b := by
  simp only [loneKnightBool, Bool.and_eq_true] at h
  refine ⟨fun s p hp => ?_, fun s t p q hp hq hpk hqk => ?_⟩
  · have hs := List.all_eq_true.mp h.1 s (square_mem s)
    simp only [hp] at hs
    simpa [Bool.or_eq_true, beq_iff_eq] using hs
  · have hs := List.all_eq_true.mp (List.all_eq_true.mp h.2 s (square_mem s)) t (square_mem t)
    simp only [hp, hq, isKnight, hpk, hqk, beq_self_eq_true, Bool.and_self, Bool.not_true,
      Bool.false_or, beq_iff_eq] at hs
    exact hs

/-- Position morte certifiée : matériel insuffisant (fous d'une seule couleur de
case, ou un cavalier au plus), le camp qui vient de jouer n'étant pas en échec. -/
def deadBool (j : Input) : Bool :=
  safeFinal j.board (other j.turn) &&
    (bishopsOnBool j.board 0 || bishopsOnBool j.board 1 || loneKnightBool j.board)

theorem dead_final (j : Input) (h : deadBool j = true) : DeadPosition j.state := by
  simp only [deadBool, Bool.and_eq_true, Bool.or_eq_true] at h
  obtain ⟨hs, hb⟩ := h
  have hsafe := ((safeFinal_iff _ _).mp hs).2
  rcases hb with (h0 | h1) | hk
  · exact bishopsOn_dead (bishopsOnBool_sound _ _ h0) hsafe
  · exact bishopsOn_dead (bishopsOnBool_sound _ _ h1) hsafe
  · exact loneKnight_dead (loneKnightBool_sound _ hk) hsafe

/-! ### Énoncés prêts à l'emploi -/

/-- Partie sous `GameHistory` terminée par un mat. -/
theorem game_history_mate (ms wit : List Move)
    (h : historyBool (fun f => mateBool f.cur) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      Checkmate f.cur.state :=
  game_history_with _ _ (fun f hi hm => mate_final f hi hm) ms wit h

/-- Partie sous `GameHistory` terminée par un pat. -/
theorem game_history_stalemate (ms wit : List Move)
    (h : historyBool (fun f => stalemateBool f.cur) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      Stalemate f.cur.state :=
  game_history_with _ _ (fun f hi hm => stalemate_final f hi hm) ms wit h

/-- Partie sous `GameHistory` terminée par une position morte (matériel insuffisant). -/
theorem game_history_dead (ms wit : List Move)
    (h : historyBool (fun f => deadBool f.cur) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      DeadPosition f.cur.state :=
  game_history_with _ _ (fun f _ hd => dead_final f.cur hd) ms wit h

/-- Partie sous `GameHistory` terminée par une nulle automatique (9.6). -/
theorem game_history_autoDraw (ms wit : List Move)
    (h : historyBool (autoDrawBool) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      AutomaticDrawGround (f.past.map Input.state) f.cur.state f.quiet :=
  game_history_with _ _ (fun f hi hd => autoDraw_final f hi hd) ms wit h

/-- Partie sous `GameHistory` dont la position finale est une triple répétition (9.2,
motif de réclamation ; la réclamation elle-même est hors périmètre). -/
theorem game_history_threefold (ms wit : List Move)
    (h : historyBool (fun f => 3 ≤ occ f) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      Threefold (f.past.map Input.state) f.cur.state :=
  game_history_with _ _ (fun f hi h3 => by
    unfold Threefold; rw [← occ_eq f hi]; simpa using h3) ms wit h

/-- Partie sous `GameHistory` au seuil des 50 coups (9.3, motif de réclamation). -/
theorem game_history_fifty (ms wit : List Move)
    (h : historyBool (fun f => 100 ≤ f.quiet) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      FiftyMoveGround f.quiet :=
  game_history_with _ _ (fun f _ h50 => by unfold FiftyMoveGround; simpa using h50) ms wit h

/-- Fin intrinsèque : mat, pat, position morte certifiée ou nulle automatique. -/
def stopBool (f : Hist) : Bool :=
  mateBool f.cur || stalemateBool f.cur || deadBool f.cur || autoDrawBool f

theorem game_history_stop (ms wit : List Move)
    (h : historyBool (stopBool) ms wit = true) :
    ∃ f, run h0 ms = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      MechanicalStop (f.past.map Input.state) f.cur.state f.quiet :=
  game_history_with _ _ (fun f hi hs => by
    simp only [stopBool, Bool.or_eq_true] at hs
    rcases hs with ((hm | hst) | hd) | ha
    · exact Or.inl (mate_final f hi hm)
    · exact Or.inr (Or.inl (stalemate_final f hi hst))
    · exact Or.inr (Or.inr (Or.inl (dead_final f.cur hd)))
    · exact Or.inr (Or.inr (Or.inr (autoDraw_final f hi ha)))) ms wit h

/-- Non-vacuité : le mat du lion sous `GameHistory` ; la ligne témoin depuis
l'avant-dernière position est le dernier coup lui-même. -/
example : ∃ f, run h0
    [.ordinary (6,5) (5,5) none, .ordinary (1,4) (3,4) none,
     .ordinary (6,6) (4,6) none, .ordinary (0,3) (4,7) none] = some f ∧
    GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧ Checkmate f.cur.state :=
  game_history_mate _ [.ordinary (0,3) (4,7) none] (by decide +kernel)

end Chesslib.GameHistoryCheck
