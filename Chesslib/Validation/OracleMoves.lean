import Chesslib.Validation.OraclePrelude
open Chesslib.Vendor.Chess
namespace Chesslib.OracleMoves
open Chesslib Chesslib.Article3 Chesslib.Article2
-- Instances de décidabilité partagées (C1) : `Chesslib.Mechanics.Instances`.
open Chesslib.Instances

open Chesslib.Oracle
open Chesslib.Chess960

/-! Adaptateur de validation fini : les prédicats de production sont utilisés
    directement par `decide` quand ils sont décidables. L'équivalence globale
    avec la relation de transition doit être établie séparément. -/

theorem enemy_iff (b : Material) (c : Color) (t : Square) :
    EnemyNonKing b c t ↔ (match b t with | none => False | some p => p.color = other c ∧ p.kind ≠ .king) := by
  unfold EnemyNonKing
  cases h : b t <;> simp
-- 2026-12-05 (GameCheck) : les instances `EnemyNonKing`, `AttackedBy` et `EpWitness`
-- sont construites par `decidable_of_iff` au lieu de `rw [...]` (même décision, mêmes
-- énoncés). `rw` produisait un transport par `propext` qui bloque la réduction par le
-- noyau ; elles sont désormais évaluables par `decide +kernel`
-- (voir `Chesslib.Validation.GameCheck`).
local instance (b : Material) (c : Color) (t : Square) : Decidable (EnemyNonKing b c t) :=
  @decidable_of_iff _ _ (enemy_iff b c t).symm (by cases b t <;> infer_instance)
local instance (b : Material) (c : Color) (t : Square) : Decidable (Available b c t) := by unfold Available; infer_instance
local instance (b : Material) (p : PieceView) (s t : Square) : Decidable (OrdinaryShape b p s t) := by unfold OrdinaryShape; infer_instance
local instance (b : Material) (c : Color) (t : Square) : Decidable (AttackedBy b c t) :=
  @decidable_of_iff _ _ (attacked_iff_source b c t).symm
    (@Fintype.decidableExistsFintype Square _ (fun s => decSource b c s t) _)
local instance (b : Material) (c : Color) (s : Square) : Decidable (KingAt b c s) := by unfold KingAt; infer_instance
local instance (b : Material) (c : Color) : Decidable (∃! s, KingAt b c s) := by unfold ExistsUnique; infer_instance
local instance (b : Material) (c : Color) : Decidable (Safe b c) := by unfold Safe; infer_instance
local instance (b : Material) : Decidable (UniqueKings b) := by
  apply decidable_of_iff ((∃! s, KingAt b .white s) ∧ (∃! s, KingAt b .black s))
  constructor
  · intro h c; cases c
    · exact h.1
    · exact h.2
  · intro h; exact ⟨h .white,h .black⟩

-- Décision sur le témoin historique unique, sans quantification sur des états.
theorem ep_iff (st : State) (s t v : Square) : EpWitness st s t v ↔
    (match st.previousDouble with
    | none => False
    | some d => d.color = other st.turn ∧ d.toSquare = v ∧ d.fromSquare.1 = pawnHome d.color ∧
      dc d.fromSquare v = 0 ∧ dr d.fromSquare v = 2 * forward d.color ∧
      st.board d.fromSquare = none ∧ st.board v = some ⟨d.color, .pawn⟩ ∧
      s.1 = v.1 ∧ (dc s v).natAbs = 1 ∧ t.2 = v.2 ∧
      PawnControl (forward st.turn) s t ∧ st.board t = none) := by
  unfold EpWitness
  cases h : st.previousDouble <;> simp
local instance (st : State) (s t v : Square) : Decidable (EpWitness st s t v) :=
  @decidable_of_iff _ _ (ep_iff st s t v).symm (by cases st.previousDouble <;> infer_instance)
local instance (b : Material) (c : Color) (o : Origin) (w : Wing) : Decidable (PathsClear b c o w) := by unfold PathsClear; infer_instance
local instance (b : Material) (c : Color) (o : Origin) (w : Wing) : Decidable (KingPathSafe b c o w) := by unfold KingPathSafe; infer_instance

-- Les droits sont fournis sous forme booléenne, puis injectés dans le State.
structure Input where
  board : Material
  turn : Color
  rights : Color → Wing → Bool
  prev : Option DoubleAdvance
  origin : Color → Origin
  variant : Bool

def Input.state (i : Input) : State := ⟨i.board,i.turn,fun c w => i.rights c w = true,i.prev⟩

def promote (p : PieceView) (t : Square) (q : Option Promotion) : Option PieceView :=
  if p.kind = .pawn ∧ t.1 = pawnEnd p.color then q.map (fun x => ⟨p.color,promoteKind x⟩)
  else if q = none then some p else none

theorem promote_iff (p : PieceView) (t : Square) (q : Option Promotion) (r : PieceView) :
    promote p t q = some r ↔ PromotionResult p t q r := by
  unfold promote PromotionResult
  split <;> cases q <;> simp_all [Option.some.injEq, eq_comm]

-- Sécurité finale : la définition de Safe contient déjà l'unicité du roi au trait.
def safeFinal (b : Material) (c : Color) : Bool := decide (UniqueKings b ∧ Safe b c)

-- Génère exactement un effet candidat pour chaque coup explicite.
def effect (i : Input) (m : Move) : Option Material := do
  let st := i.state
  match m with
  | .ordinary s t q =>
    let p ← i.board s
    if p.color = i.turn ∧ OrdinaryShape i.board p s t then
      let r ← promote p t q
      pure (Relocate i.board s t r)
    else none
  | .enPassant s t =>
    let d ← i.prev
    if i.board s = some ⟨i.turn,.pawn⟩ ∧ EpWitness st s t d.toSquare then
      pure (Relocate (put i.board d.toSquare none) s t ⟨i.turn,.pawn⟩)
    else none
  | .castle w =>
    let c := i.turn
    let o := i.origin c
    if i.variant then
      if i.rights c w && decide (o.left < o.king ∧ o.king < o.right ∧ UniqueKings i.board ∧
        i.board (ks c o) = some ⟨c,.king⟩ ∧ i.board (rs c o w) = some ⟨c,.rook⟩ ∧
        PathsClear i.board c o w ∧ KingPathSafe i.board c o w) then
        pure (CastleBoard i.board c o w)
      else none
    else
      if i.rights c w && decide (KingAt i.board c (kingHome c) ∧
        i.board (rookHome c w) = some ⟨c,.rook⟩ ∧ Clear i.board (kingHome c) (rookHome c w) ∧
        Safe i.board c ∧ Safe (Relocate i.board (kingHome c) (kingTransit c w) ⟨c,.king⟩) c) then
        pure (Relocate (Relocate i.board (kingHome c) (kingTarget c w) ⟨c,.king⟩) (rookHome c w) (kingTransit c w) ⟨c,.rook⟩)
      else none

def legalEffect (i : Input) (m : Move) : Option Material := do
  let b ← effect i m
  if decide (UniqueKings i.board) && safeFinal b i.turn then pure b else none

-- Énumération sans recours à l'oracle externe. Les branches impossibles sont
-- écartées par les conditions de départ et de promotion de MaterialStep.
def candidates (i : Input) : List Move :=
  (allSquares.flatMap fun s =>
    match i.board s with
    | some p => if p.color = i.turn then
        allSquares.flatMap fun t =>
          let qs : List (Option Promotion) := if p.kind = .pawn ∧ t.1 = pawnEnd p.color then
            [some .queen,some .rook,some .bishop,some .knight] else [none]
          let ordinary := qs.map fun q => Move.ordinary s t q
          if p.kind = .pawn && i.prev.isSome then Move.enPassant s t :: ordinary else ordinary
        else []
    | none => []) ++ [.castle .short,.castle .long]

-- Port Lean 4.35.0 : `String.mk` (déprécié) remplacé par `String.ofList`, même valeur.
def sqName (s : Square) : String := String.ofList [Char.ofNat (97+s.2.val), Char.ofNat (56-s.1.val)]
def moveName : Move → String
  | .ordinary s t q => sqName s ++ sqName t ++ (q.map (fun p => String.singleton (kindChar (promoteKind p)))).getD ""
  | .enPassant s t => sqName s ++ sqName t
  | .castle .short => "O-O"
  | .castle .long => "O-O-O"

def boardName (b : Material) : String := String.ofList (allSquares.map fun s =>
  match b s with
  | none => '.'
  | some p => if p.color = .white then (kindChar p.kind).toUpper else kindChar p.kind)

local instance (st : State) (m : Move) (c : Color) (w : Wing) : Decidable (LeavesHome st m c w) := by
  cases m <;> unfold LeavesHome <;> infer_instance

def nextRights (i : Input) (m : Move) (c : Color) (w : Wing) : Bool :=
  i.rights c w && (if i.variant then
    match m with
    | .ordinary s t _ => decide (s ≠ ks c (i.origin c) ∧ s ≠ rs c (i.origin c) w ∧ t ≠ rs c (i.origin c) w)
    | .enPassant _ _ => true
    | .castle _ => decide (c ≠ i.turn)
  else decide (¬ LeavesHome i.state m c w))

def nextDouble (i : Input) (m : Move) : Option DoubleAdvance :=
  match m with
  | .ordinary s t _ => if i.board s = some ⟨i.turn,.pawn⟩ ∧ dr s t = 2 * forward i.turn then some ⟨i.turn,s,t⟩ else none
  | _ => none

def rightsName (i : Input) (m : Move) : String := String.ofList (([Side.white,Side.black].flatMap fun c =>
  ([Wing.short,Wing.long].map fun w => if nextRights i m c w then '1' else '0')))

def doubleName (i : Input) (m : Move) : String :=
  match nextDouble i m with
  | none => "-"
  | some d => sqName d.fromSquare ++ sqName d.toSquare

def records (i : Input) : List String := (candidates i).filterMap fun m =>
  (legalEffect i m).map fun b => moveName m ++ ":" ++ boardName b ++ ":" ++ rightsName i m ++ ":" ++ doubleName i m ++ ":" ++ (if other i.turn = .white then "w" else "b")

def inCheck (i : Input) : Bool := !decide (Safe i.board i.turn)

end Chesslib.OracleMoves
