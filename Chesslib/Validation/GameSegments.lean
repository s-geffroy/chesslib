import Chesslib.Validation.GameHistoryCheck

/-!
# Preuves de parties longues par segments (2026-12-05)

Le noyau Lean conserve en cache toutes les réductions d'une même déclaration :
vérifier d'un seul tenant une partie longue épuise la mémoire (mesuré : 9,3 Go
pour la seule légalité de 349 demi-coups). La partie est donc découpée en
segments ; chaque segment est un théorème séparé (`segBool … = true`, vérifié par
`decide +kernel`) qui part d'un historique donné par des **instantanés** concrets
(`Snap` : échiquier encodé en entier base 13, trait, droits de roque, dernier
double pas) et aboutit à de nouveaux instantanés. `chain_run` recolle les segments
sans calcul ; `game_history_segments` en déduit `GameHistory` pour la partie
entière, comme `GameHistoryCheck.game_history_with`.

Les instantanés ne sont pas des hypothèses : chaque segment vérifie que les
positions calculées ont exactement les instantanés annoncés, et `toInput_snap`
prouve qu'un instantané redonne la position (`decode_encode`).
-/
namespace Chesslib.GameSegments
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open Oracle CastleAudit

/-! ## Codage d'une case et de l'échiquier -/

def kindIdx : Kind → Nat
  | .pawn => 0 | .knight => 1 | .bishop => 2 | .rook => 3 | .queen => 4 | .king => 5

/-- Contenu d'une case : 0 vide, 1–6 pièces blanches, 7–12 pièces noires. -/
def code : Option PieceView → Nat
  | none => 0
  | some ⟨c, k⟩ => 1 + (match c with | .white => 0 | .black => 6) + kindIdx k

def decodePiece : Nat → Option PieceView
  | 1 => some ⟨.white, .pawn⟩ | 2 => some ⟨.white, .knight⟩ | 3 => some ⟨.white, .bishop⟩
  | 4 => some ⟨.white, .rook⟩ | 5 => some ⟨.white, .queen⟩ | 6 => some ⟨.white, .king⟩
  | 7 => some ⟨.black, .pawn⟩ | 8 => some ⟨.black, .knight⟩ | 9 => some ⟨.black, .bishop⟩
  | 10 => some ⟨.black, .rook⟩ | 11 => some ⟨.black, .queen⟩ | 12 => some ⟨.black, .king⟩
  | _ => none

theorem code_lt (o : Option PieceView) : code o < 13 := by
  rcases o with _ | ⟨c, k⟩
  · decide
  · cases c <;> cases k <;> decide

theorem decode_code (o : Option PieceView) : decodePiece (code o) = o := by
  rcases o with _ | ⟨c, k⟩
  · rfl
  · cases c <;> cases k <;> rfl

/-- Entier dont les chiffres en base 13 sont la liste (chiffre de poids faible en tête). -/
def ofDigits13 : List Nat → Nat
  | [] => 0
  | d :: L => d + 13 * ofDigits13 L

theorem ofDigits13_digit : ∀ (L : List Nat) (i : Nat), (∀ d ∈ L, d < 13) →
    (h : i < L.length) → ofDigits13 L / 13 ^ i % 13 = L[i]
  | [], i, _, h => absurd h (by simp)
  | d :: L, 0, hd, _ => by
    have h0 : d < 13 := hd d (by simp)
    simp only [ofDigits13, pow_zero, Nat.div_one, List.getElem_cons_zero]
    omega
  | d :: L, i + 1, hd, h => by
    have h0 : d < 13 := hd d (by simp)
    have hdiv : (d + 13 * ofDigits13 L) / 13 ^ (i + 1) = ofDigits13 L / 13 ^ i := by
      rw [pow_succ', ← Nat.div_div_eq_div_mul, Nat.add_mul_div_left _ _ (by decide),
        Nat.div_eq_of_lt h0, Nat.zero_add]
    simp only [ofDigits13, hdiv, List.getElem_cons_succ]
    exact ofDigits13_digit L i (fun x hx => hd x (by simp [hx])) (by simpa using h)

/-- Rang d'une case dans `allSquares`. -/
def sqIdx (s : Square) : Nat := s.1.val * 8 + s.2.val

theorem allSquares_idx : ∀ s : Square, allSquares[sqIdx s]? = some s := by decide

theorem allSquares_length : allSquares.length = 64 := by decide

def encodeBoard (b : Material) : Nat := ofDigits13 (allSquares.map fun s => code (b s))

def decodeBoard (n : Nat) : Material := fun s => decodePiece (n / 13 ^ sqIdx s % 13)

theorem decode_encode (b : Material) : decodeBoard (encodeBoard b) = b := by
  funext s
  have hs : sqIdx s < 64 := by
    unfold sqIdx; have := s.1.isLt; have := s.2.isLt; omega
  have hlt : sqIdx s < (allSquares.map fun s => code (b s)).length := by
    rw [List.length_map, allSquares_length]; exact hs
  have hlt' : sqIdx s < allSquares.length := by rw [allSquares_length]; exact hs
  have he : allSquares[sqIdx s] = s := by
    have := allSquares_idx s
    rw [List.getElem?_eq_getElem hlt'] at this
    exact Option.some.inj this
  simp only [decodeBoard, encodeBoard]
  rw [ofDigits13_digit _ _ (by simp only [List.mem_map]; rintro _ ⟨x, -, rfl⟩; exact code_lt _) hlt,
    List.getElem_map, he, decode_code]

/-! ## Instantanés -/

/-- Instantané concret d'une position orthodoxe. -/
structure Snap where
  code : Nat
  turn : Color
  ws : Bool
  wl : Bool
  bs : Bool
  bl : Bool
  prev : Option DoubleAdvance
  deriving DecidableEq, Repr, Inhabited

def rightsOf (s : Snap) : Color → Wing → Bool
  | .white, .short => s.ws
  | .white, .long => s.wl
  | .black, .short => s.bs
  | .black, .long => s.bl

def Snap.toInput (s : Snap) : Input :=
  ⟨decodeBoard s.code, s.turn, rightsOf s, s.prev, fun _ => orthodoxOrigin, false⟩

def snap (i : Input) : Snap :=
  ⟨encodeBoard i.board, i.turn, i.rights .white .short, i.rights .white .long,
    i.rights .black .short, i.rights .black .long, i.prev⟩

theorem toInput_snap (i : Input) (ho : i.origin = fun _ => orthodoxOrigin) (hv : i.variant = false) :
    (snap i).toInput = i := by
  cases i with
  | mk b t r p o v =>
    simp only at ho hv
    subst ho; subst hv
    simp only [Snap.toInput, snap, decode_encode, Input.mk.injEq, true_and, and_true]
    funext c w; cases c <;> cases w <;> rfl

/-- Historique reconstruit à partir d'instantanés (position courante en tête). -/
def ofSnap (P : List Snap) (q : Nat) : Hist := ⟨(P.headD default).toInput, P.map Snap.toInput, q⟩

/-- Historique initial. -/
def initPast : List Snap := [snap startInput]

theorem h0_eq : h0 = ofSnap initPast 0 := by
  simp only [h0, ofSnap, initPast, List.headD_cons, List.map_cons, List.map_nil,
    toInput_snap startInput rfl rfl]

/-! ## Forme du rejeu -/

theorem step_fields {i j : Input} {m : Move} (h : step i m = some j) :
    j.origin = i.origin ∧ j.variant = i.variant := by
  unfold step at h
  cases he : legalEffect i m with
  | none => simp [he] at h
  | some b => simp only [he, Option.map_some, Option.some.injEq] at h; subst h; exact ⟨rfl, rfl⟩

/-- Positions orthodoxes d'origine standard. -/
def Std (i : Input) : Prop := i.origin = (fun _ => orthodoxOrigin) ∧ i.variant = false

theorem run_shape : ∀ (ms : List Move) (h f : Hist), run h ms = some f →
    (∀ j ∈ h.past, Std j) → Std h.cur →
    ∃ X, f.past = X ++ h.past ∧ X.length = ms.length ∧ (∀ x ∈ X, Std x) ∧ f.cur = X.headD h.cur ∧
      f.quiet = f.quiet
  | [], h, f, hr, _, _ => by
    simp only [run, Option.some.injEq] at hr; subst hr
    exact ⟨[], by simp, rfl, by simp, rfl, rfl⟩
  | m :: ms, h, f, hr, hp, hc => by
    simp only [run] at hr
    split at hr
    · cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        have hj : Std j := by
          obtain ⟨ho, hv⟩ := step_fields hs; exact ⟨ho.trans hc.1, hv.trans hc.2⟩
        obtain ⟨X, hpast, hlen, hX, hcur, -⟩ := run_shape ms _ f hr
          (fun x hx => by
            rcases List.mem_cons.mp hx with rfl | hx
            · exact hj
            · exact hp x hx) hj
        refine ⟨X ++ [j], by simp [hpast], by simp [hlen], ?_, ?_, rfl⟩
        · intro x hx
          rcases List.mem_append.mp hx with hx | hx
          · exact hX x hx
          · simp at hx; subst hx; exact hj
        · rw [hcur]; cases X <;> rfl
    · simp at hr

theorem run_append : ∀ (h : Hist) (a b : List Move), run h (a ++ b) = (run h a).bind (run · b)
  | h, [], b => by simp [run]
  | h, m :: a, b => by
    simp only [List.cons_append, run]
    split
    · cases step h.cur m with
      | none => rfl
      | some j => simp only [Option.bind_some]; exact run_append _ a b
    · rfl

/-! ## Segments -/

/-- Contrôle d'un segment : depuis l'historique `P` (compteur `q`), les coups `ms`
sont joués sous `GameHistory` et les nouvelles positions ont les instantanés `new`
(plus récent en tête), le compteur devenant `q'`. -/
def segBool (P : List Snap) (q : Nat) (ms : List Move) (new : List Snap) (q' : Nat) : Bool :=
  match run (ofSnap P q) ms with
  | some f => decide (new.length = ms.length) && decide ((f.past.take ms.length).map snap = new) &&
      decide (f.quiet = q')
  | none => false

theorem segBool_run (P : List Snap) (q : Nat) (ms : List Move) (new : List Snap) (q' : Nat)
    (hP : P ≠ []) (h : segBool P q ms new q' = true) :
    run (ofSnap P q) ms = some (ofSnap (new ++ P) q') := by
  cases hr : run (ofSnap P q) ms with
  | none => simp [segBool, hr] at h
  | some f =>
    simp only [segBool, hr, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨hlen, hmap⟩, hq⟩ := h
    have hstd : ∀ s : Snap, Std s.toInput := fun _ => ⟨rfl, rfl⟩
    obtain ⟨X, hpast, hX, hXs, hcur, -⟩ := run_shape ms (ofSnap P q) f hr
      (fun j hj => by
        simp only [ofSnap, List.mem_map] at hj; obtain ⟨s, -, rfl⟩ := hj; exact hstd s)
      (hstd _)
    have htake : f.past.take ms.length = X := by
      rw [hpast, ← hX, List.take_left']; rfl
    rw [htake] at hmap
    have hXeq : X = new.map Snap.toInput := by
      rw [← hmap, List.map_map]
      conv_lhs => rw [← List.map_id X]
      apply List.map_congr_left
      intro x hx
      exact (toInput_snap x (hXs x hx).1 (hXs x hx).2).symm
    cases f with
    | mk cur past quiet =>
      simp only at hpast hcur hq
      simp only [ofSnap, Option.some.injEq, Hist.mk.injEq, List.map_append]
      refine ⟨?_, by rw [hpast, hXeq]; rfl, hq⟩
      rw [hcur, hXeq]
      cases new with
      | nil => cases P with
        | nil => exact absurd rfl hP
        | cons p P => rfl
      | cons s new => rfl

abbrev Seg := List Move × List Snap × Nat

/-- Tous les segments sont vérifiés, chacun à partir de l'historique laissé par le précédent. -/
def SegsOK : List Snap → Nat → List Seg → Prop
  | _, _, [] => True
  | P, q, (ms, new, q') :: rest => segBool P q ms new q' = true ∧ SegsOK (new ++ P) q' rest

theorem SegsOK_nil (P : List Snap) (q : Nat) : SegsOK P q [] := trivial

theorem SegsOK_cons {P : List Snap} {q : Nat} {ms : List Move} {new : List Snap} {q' : Nat}
    {rest : List Seg} (h : segBool P q ms new q' = true) (hr : SegsOK (new ++ P) q' rest) :
    SegsOK P q ((ms, new, q') :: rest) := ⟨h, hr⟩

def chainEnd : List Snap → Nat → List Seg → List Snap × Nat
  | P, q, [] => (P, q)
  | P, _, (_, new, q') :: rest => chainEnd (new ++ P) q' rest

def chainMoves (segs : List Seg) : List Move := segs.flatMap (·.1)

theorem chain_run : ∀ (segs : List Seg) (P : List Snap) (q : Nat), P ≠ [] → SegsOK P q segs →
    run (ofSnap P q) (chainMoves segs) = some (ofSnap (chainEnd P q segs).1 (chainEnd P q segs).2)
  | [], P, q, _, _ => by simp [chainMoves, chainEnd, run]
  | (ms, new, q') :: rest, P, q, hP, ⟨h, hr⟩ => by
    simp only [chainMoves, List.flatMap_cons, chainEnd] at *
    rw [run_append, segBool_run P q ms new q' hP h, Option.bind_some]
    exact chain_run rest (new ++ P) q' (by simp [hP]) hr

/-- Avant-dernière position d'un rejeu non vide. -/
theorem run_pen : ∀ (ms : List Move) (h f : Hist), run h ms = some f → ms ≠ [] →
    h.past.head? = some h.cur → ∃ pen, play h.cur ms.dropLast = some pen ∧ f.past[1]? = some pen
  | [], _, _, _, hne, _ => absurd rfl hne
  | [m], h, f, hr, _, hh => by
    simp only [run] at hr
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
    simp only [run] at hr
    split at hr
    · cases hs : step h.cur m with
      | none => simp [hs] at hr
      | some j =>
        simp only [hs, Option.bind_some] at hr
        obtain ⟨pen, hp, hf⟩ := run_pen (m2 :: rest) _ f hr (by simp) rfl
        refine ⟨pen, ?_, hf⟩
        simp only [List.dropLast_cons_cons, play, hs, Option.bind_some]
        exact hp
    · simp at hr

/-- Partie découpée en segments : historique `GameHistory` et qualification `Q` de la
position finale. Le témoin `wit` est une ligne de mat depuis l'avant-dernière position. -/
theorem game_history_segments (P : Hist → Bool) (Q : Hist → Prop)
    (hPQ : ∀ f, GameHistoryCheck.Inv f → P f = true → Q f) (segs : List Seg) (wit : List Move)
    (hs : SegsOK initPast 0 segs)
    (hw : ((chainEnd initPast 0 segs).1[1]?).any (fun pen => (play pen.toInput wit).any mateBool) = true)
    (hp : P (ofSnap (chainEnd initPast 0 segs).1 (chainEnd initPast 0 segs).2) = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧
      GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧ Q f := by
  have hr := chain_run segs initPast 0 (by simp [initPast]) hs
  rw [← h0_eq] at hr
  refine ⟨_, hr, ?_⟩
  have hw' : chainMoves segs ≠ [] → ∃ c pen, play h0.cur (chainMoves segs).dropLast = some pen ∧
      Article5.MatePossible c pen.state := by
    intro hne'
    obtain ⟨pen, hpl, hpen⟩ := run_pen _ h0 _ hr hne' rfl
    simp only [ofSnap, List.getElem?_map] at hpen
    cases hs1 : (chainEnd initPast 0 segs).1[1]? with
    | none => simp [hs1] at hpen
    | some s1 =>
      simp only [hs1, Option.map_some, Option.some.injEq] at hpen
      simp only [hs1, Option.any_some] at hw
      obtain ⟨c, hc⟩ := witness_sound (pen := s1.toInput) rfl hw
      exact ⟨c, pen, hpl, hpen ▸ hc⟩
  have hi := run_sound _ h0 _ hr inv_h0 hw'
  exact ⟨hi.2.2, hPQ _ hi hp⟩

/-! ## Énoncés prêts à l'emploi (parties découpées en segments) -/

/-- Raccourci pour les hypothèses calculées d'une partie découpée. -/
abbrev Final (segs : List Seg) : Hist := ofSnap (chainEnd initPast 0 segs).1 (chainEnd initPast 0 segs).2

/-- Ligne témoin de mat depuis l'avant-dernière position. -/
abbrev WitnessOK (segs : List Seg) (wit : List Move) : Prop :=
  ((chainEnd initPast 0 segs).1[1]?).any (fun pen => (play pen.toInput wit).any mateBool) = true

theorem segments_history (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet := by
  obtain ⟨f, hr, hg, -⟩ := game_history_segments (fun _ => true) (fun _ => True)
    (fun _ _ _ => trivial) segs wit hs hw rfl
  exact ⟨f, hr, hg⟩

theorem segments_mate (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) (hp : mateBool (Final segs).cur = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      Checkmate f.cur.state :=
  game_history_segments (fun f => mateBool f.cur) _ (fun f hi h => mate_final f hi h) segs wit hs hw hp

theorem segments_stalemate (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) (hp : stalemateBool (Final segs).cur = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      Stalemate f.cur.state :=
  game_history_segments (fun f => stalemateBool f.cur) _ (fun f hi h => stalemate_final f hi h)
    segs wit hs hw hp

theorem segments_dead (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) (hp : deadBool (Final segs).cur = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      DeadPosition f.cur.state :=
  game_history_segments (fun f => deadBool f.cur) _ (fun f _ h => dead_final f.cur h) segs wit hs hw hp

theorem segments_autoDraw (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) (hp : autoDrawBool (Final segs) = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      AutomaticDrawGround (f.past.map Input.state) f.cur.state f.quiet :=
  game_history_segments autoDrawBool _ (fun f hi h => autoDraw_final f hi h) segs wit hs hw hp

theorem segments_threefold (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) (hp : (3 ≤ occ (Final segs) : Bool) = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      Threefold (f.past.map Input.state) f.cur.state :=
  game_history_segments (fun f => 3 ≤ occ f) _ (fun f hi h3 => by
    unfold Threefold; rw [← occ_eq f hi]; simpa using h3) segs wit hs hw hp

theorem segments_fifty (segs : List Seg) (wit : List Move) (hs : SegsOK initPast 0 segs)
    (hw : WitnessOK segs wit) (hp : (100 ≤ (Final segs).quiet : Bool) = true) :
    ∃ f, run h0 (chainMoves segs) = some f ∧ GameHistory f.cur.state (f.past.map Input.state) f.quiet ∧
      FiftyMoveGround f.quiet :=
  game_history_segments (fun f => 100 ≤ f.quiet) _ (fun f _ h50 => by
    unfold FiftyMoveGround; simpa using h50) segs wit hs hw hp

end Chesslib.GameSegments
