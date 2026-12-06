import Chesslib.Validation.FenCheck
import Chesslib.Validation.Game960Segments

/-!
# Positions FEN Chess960 (X-FEN et Shredder-FEN, 2026-12-05)

`parseFEN960` lit une FEN Chess960. Le champ des roques fixe les origines (`Origin`)
de chaque couleur :
* `K` / `Q` (X-FEN) : tour la plus extérieure du côté roi / dame, sur la rangée
  initiale, par rapport au roi de cette rangée ;
* `A`–`H` (Shredder-FEN ou X-FEN désambiguïsée) : tour de cette colonne ; côté roi si
  la colonne est à droite du roi, côté dame sinon ; minuscules pour les noirs.
Une couleur sans droit garde des origines par défaut (colonne du roi sur sa rangée
initiale, sinon e ; tours a et h) : sans droit actif, les origines n'interviennent ni
dans les coups ni dans l'identité de position (`rightOrigin`).

Usages : (a) depuis la FEN (`fen960_*`) ; (b) partie justificative Chess960 atteignant
une position équivalente (`RepetitionEquivalent960`) à la FEN (`segments960_reach`).
-/
namespace Chesslib.Fen960Check
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open GameSegments FenCheck Chess960 Game960Check Game960Segments RepetitionProofs Oracle

/-- Colonne (0–7) d'une lettre `a`–`h` (ou `A`–`H`). -/
def fileOf (c : Char) : Option (Fin 8) :=
  let n := c.toLower.toNat - 'a'.toNat
  if 'a' ≤ c.toLower ∧ c.toLower ≤ 'h' then (fromRaw (0, n)).map (·.2) else none

/-- Colonne du roi de la couleur sur sa rangée initiale (cellules dans l'ordre `allSquares`). -/
def kingFile (cells : List (Option PieceView)) (c : Color) : Option (Fin 8) :=
  let row := (cells.drop ((home c).val * 8)).take 8
  match (List.finRange 8).filter (fun f => row[f.val]? = some (some ⟨c, .king⟩)) with
  | [f] => some f
  | _ => none

/-- Colonnes des tours de la couleur sur sa rangée initiale. -/
def rookFiles (cells : List (Option PieceView)) (c : Color) : List (Fin 8) :=
  let row := (cells.drop ((home c).val * 8)).take 8
  (List.finRange 8).filter (fun f => row[f.val]? = some (some ⟨c, .rook⟩))

/-- Un symbole du champ de roque → (couleur, aile, colonne de la tour). -/
def castleSym (cells : List (Option PieceView)) (ch : Char) : Option (Color × Wing × Fin 8) :=
  let c : Color := if ch.isUpper then .white else .black
  (kingFile cells c).bind fun k =>
    let rooks := rookFiles cells c
    if ch.toLower = 'k' then
      (rooks.filter (k < ·)).getLast?.map fun r => (c, .short, r)
    else if ch.toLower = 'q' then
      (rooks.filter (· < k)).head?.map fun r => (c, .long, r)
    else (fileOf ch).bind fun r =>
      if r ∈ rooks ∧ r ≠ k then some (c, if k < r then .short else .long, r) else none

/-- Droits et origines d'un champ de roque Chess960. -/
def parseCastling960 (cells : List (Option PieceView)) (cs : List Char) :
    Option ((Color → Wing → Bool) × (Color → Origin)) :=
  if cs = ['-'] then
    some (fun _ _ => false, fun c => ⟨(kingFile cells c).getD 4, 0, 7⟩)
  else if cs = [] then none
  else
    (cs.mapM (castleSym cells)).bind fun syms =>
      let has c w := syms.any fun (c', w', _) => c' = c ∧ w' = w
      let rook c w := (syms.find? fun (c', w', _) => c' = c ∧ w' = w).map (·.2.2)
      if (syms.map fun (c, w, _) => (c, w)).Nodup then
        some (has, fun c => ⟨(kingFile cells c).getD 4, (rook c .long).getD 0, (rook c .short).getD 7⟩)
      else none

/-- Lecture d'une FEN Chess960 : position (variante 960), compteur, numéro de coup. -/
def parseFEN960 (fen : String) : Option (Input × Nat × Nat) :=
  match splitOnChar ' ' fen.toList with
  | [pl, tu, ca, ep, hm, fm] =>
    (parsePlacement pl).bind fun cells =>
    (parseTurn tu).bind fun turn =>
    (parseCastling960 cells ca).bind fun (rights, origin) =>
    (parseEP turn ep).bind fun prev =>
    (parseNat hm).bind fun half =>
    (parseNat fm).bind fun full =>
    if 1 ≤ full then
      some (⟨decodeBoard (ofDigits13 (cells.map code)), turn, rights, prev, origin, true⟩, half, full)
    else none
  | _ => none

def fen960Input (fen : String) : Option Input := (parseFEN960 fen).map (·.1)
def fen960Half (fen : String) : Option Nat := (parseFEN960 fen).map (·.2.1)

/-- Forme comparable d'une lecture : instantané, origines des deux couleurs, compteurs. -/
def fen960View (fen : String) : Option (Snap × List (Fin 8 × Fin 8 × Fin 8) × Nat × Nat) :=
  (parseFEN960 fen).map fun (i, h, f) =>
    (snap i, [i.origin .white, i.origin .black].map (fun o => (o.king, o.left, o.right)), h, f)

theorem fen960Input_variant {fen : String} {i : Input} (h : fen960Input fen = some i) : i.variant = true := by
  unfold fen960Input parseFEN960 at h
  split at h
  · simp only [Option.map_eq_some_iff] at h
    obtain ⟨x, hx, rfl⟩ := h
    simp only [Option.bind_eq_some_iff] at hx
    obtain ⟨_, _, _, _, _, _, _, _, _, _, _, _, hx⟩ := hx
    split at hx
    · simp only [Option.some.injEq] at hx; subst hx; rfl
    · simp at hx
  · simp at h

/-! ## (a) Depuis une FEN Chess960 -/

private theorem fen960_play {fen : String} {ms : List Move} {P : Input → Bool}
    (h : (fen960Input fen).any (fun i => (play i ms).any P) = true) :
    ∃ i j, fen960Input fen = some i ∧ play i ms = some j ∧
      Reachable960 (position960 i) (position960 j) ∧ j.variant = true ∧ P j = true := by
  cases hf : fen960Input fen with
  | none => simp [hf] at h
  | some i =>
    simp only [hf, Option.any_some] at h
    cases hp : play i ms with
    | none => simp [hp] at h
    | some j =>
      simp only [hp, Option.any_some] at h
      obtain ⟨hr, hv⟩ := play960_sound ms i j (fen960Input_variant hf) hp
      exact ⟨i, j, rfl, hp, hr, hv, h⟩

theorem fen960_legal (fen : String) (ms : List Move)
    (h : (fen960Input fen).any (fun i => (play i ms).any fun _ => true) = true) :
    ∃ i j, fen960Input fen = some i ∧ play i ms = some j ∧ Reachable960 (position960 i) (position960 j) := by
  obtain ⟨i, j, hi, hj, hr, -, -⟩ := fen960_play h
  exact ⟨i, j, hi, hj, hr⟩

theorem fen960_mate (fen : String) (ms : List Move)
    (h : (fen960Input fen).any (fun i => (play i ms).any mateBool) = true) :
    ∃ i j, fen960Input fen = some i ∧ play i ms = some j ∧ Reachable960 (position960 i) (position960 j) ∧
      Checkmate960 (position960 j) := by
  obtain ⟨i, j, hi, hj, hr, hv, hm⟩ := fen960_play h
  exact ⟨i, j, hi, hj, hr, mate960_sound j hv hm⟩

theorem fen960_stalemate (fen : String) (ms : List Move)
    (h : (fen960Input fen).any (fun i => (play i ms).any stalemateBool) = true) :
    ∃ i j, fen960Input fen = some i ∧ play i ms = some j ∧ Reachable960 (position960 i) (position960 j) ∧
      Stalemate960 (position960 j) := by
  obtain ⟨i, j, hi, hj, hr, hv, hm⟩ := fen960_play h
  exact ⟨i, j, hi, hj, hr, stalemate960_sound j hv hm⟩

theorem fen960_dead (fen : String) (ms : List Move)
    (h : (fen960Input fen).any (fun i => (play i ms).any deadBool) = true) :
    ∃ i j, fen960Input fen = some i ∧ play i ms = some j ∧ Reachable960 (position960 i) (position960 j) ∧
      DeadPosition960 (position960 j) := by
  obtain ⟨i, j, hi, hj, hr, -, hd⟩ := fen960_play h
  exact ⟨i, j, hi, hj, hr, dead960_sound j hd⟩

theorem fen960_matePossible (fen : String) (line : List Move)
    (h : (fen960Input fen).any (fun i => (play i line).any mateBool) = true) :
    ∃ i, fen960Input fen = some i ∧ ∃ c, MatePossible960 c (position960 i) := by
  obtain ⟨i, j, hi, -, hr, hv, hm⟩ := fen960_play h
  exact ⟨i, hi, other (position960 j).state.turn, position960 j, hr, mate960_sound j hv hm, rfl⟩

theorem fen960_illegal (fen : String) (pre : List Move) (m : Move)
    (h : (fen960Input fen).any (fun i => (play i pre).any fun j => (step j m).isNone) = true) :
    ∃ i j, fen960Input fen = some i ∧ play i pre = some j ∧ Reachable960 (position960 i) (position960 j) ∧
      ¬ LegalMove960 (position960 j) m := by
  obtain ⟨i, j, hi, hj, hr, hv, hn⟩ := fen960_play h
  exact ⟨i, j, hi, hj, hr, step960_none hv (Option.isNone_iff_eq_none.mp hn)⟩

/-! ## (b) Partie justificative Chess960 -/

def reach960Bool (fen : String) (f : Hist) : Bool :=
  match parseFEN960 fen with
  | some (i, half, _) => decide (base960 f.cur = base960 i) && epEq f.cur i && decide (f.quiet = half)
  | none => false

theorem reach960_sound (fen : String) (b : BackRank) (f : Hist) (hi : Inv960 b f)
    (h : reach960Bool fen f = true) :
    ∃ i, fen960Input fen = some i ∧ RepetitionEquivalent960 (position960 f.cur) (position960 i) ∧
      fen960Half fen = some f.quiet := by
  unfold reach960Bool at h
  cases hp : parseFEN960 fen with
  | none => simp [hp] at h
  | some x =>
    obtain ⟨i, half, full⟩ := x
    simp only [hp, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨hb, he⟩, hq⟩ := h
    have hiv : i.variant = true := fen960Input_variant (fen := fen) (by simp [fen960Input, hp])
    refine ⟨i, by simp [fen960Input, hp], ?_, by simp [fen960Half, hp, hq]⟩
    have hk : key960 f.cur = key960 i := by
      have := (epEq_iff _ _).mp he
      simp only [base960, Prod.mk.injEq] at hb
      simp only [key960, Prod.mk.injEq]
      exact ⟨hb.1, hb.2.1, hb.2.2, this⟩
    exact (key960_iff _ _ hi.2.1 hiv).mp hk

theorem segments960_reach (fen : String) (code : List (Fin 8)) (segs : List Seg) (wit : List Move)
    (h0 : startOK code = true) (hs : SegsOK960 (originOf code) (initPast960 code) 0 segs)
    (hw : WitnessOK960 code segs wit) (hp : reach960Bool fen (Final960 code segs) = true) :
    ∃ f, run960 (h0_960 code) (chainMoves segs) = some f ∧
      GameHistory960 (rankOfCode code) (position960 f.cur) (f.past.map position960) f.quiet ∧
      ∃ i, fen960Input fen = some i ∧ RepetitionEquivalent960 (position960 f.cur) (position960 i) ∧
        fen960Half fen = some f.quiet :=
  game960_history_segments code (reach960Bool fen) _
    (fun f hi h => reach960_sound fen (rankOfCode code) f hi h) segs wit h0 hs hw hp

/-! ## Non-vacuité -/

/-- La FEN Shredder de la rangée BBQNNRKR décrit la position de départ du code. -/
example : fen960View "bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w HFhf - 0 1" =
    some (snap (start960 [5, 6, 7, 0, 1, 2, 3, 4]),
      [(6, 5, 7), (6, 5, 7)], 0, 1) := by decide +kernel

/-- … de même en X-FEN (`KQkq`, tours les plus extérieures). -/
example : fen960View "bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w KQkq - 0 1" =
    fen960View "bbqnnrkr/pppppppp/8/8/8/8/PPPPPPPP/BBQNNRKR w HFhf - 0 1" := by decide +kernel

end Chesslib.Fen960Check
