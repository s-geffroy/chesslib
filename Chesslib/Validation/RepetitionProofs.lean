import Chesslib.Validation.TransitionProofs
namespace Chesslib.RepetitionProofs
open Chesslib Chesslib.Article3 Chesslib.Article9
open Chesslib.Chess960 Chesslib.Oracle Chesslib.OracleMoves
open Chesslib.TransitionProofs

/-- Ordres fixes et exhaustifs des couples couleur/aile et des couples de cases. -/
def wings : List (Color × Wing) := [(.white,.short),(.white,.long),(.black,.short),(.black,.long)]
def pairs : List (Square × Square) := allSquares.flatMap fun s => allSquares.map fun t => (s,t)
theorem wing_mem (c : Color) (w : Wing) : (c,w) ∈ wings := by cases c <;> cases w <;> decide
theorem pair_mem (s t : Square) : (s,t) ∈ pairs := by
  exact List.mem_flatMap.mpr ⟨s,square_mem s,List.mem_map.mpr ⟨t,square_mem t,rfl⟩⟩

/-- Empreinte structurelle exacte, sans hachage ni collision probabiliste.
La prise en passant est codée par l'ensemble de ses coups réellement légaux. -/
def epBits (i : Input) : List Bool := pairs.map fun (s,t) => (legalEffect i (.enPassant s t)).isSome

def orthodoxKey (i : Input) : List (Option PieceView) × Color × List Bool × List Bool :=
  (allSquares.map i.board,i.turn,wings.map (fun (c,w) => i.rights c w),epBits i)

theorem bool_eq_iff (a b : Bool) : a = b ↔ (a = true ↔ b = true) := by cases a <;> cases b <;> decide

theorem epBits_orthodox (i j : Input) (hi : i.variant = false) (hj : j.variant = false) :
    epBits i = epBits j ↔ SameEP i.state j.state := by
  rw [epBits,epBits,List.map_inj_left]
  constructor
  · intro h s t
    exact (legalMove_orthodox i hi _).symm.trans (((bool_eq_iff _ _).mp (h (s,t) (pair_mem s t))).trans (legalMove_orthodox j hj _))
  · intro h a _
    rcases a with ⟨s,t⟩
    exact (bool_eq_iff _ _).mpr ((legalMove_orthodox i hi _).trans ((h s t).trans (legalMove_orthodox j hj _).symm))

theorem boardBits (i j : Input) : allSquares.map i.board = allSquares.map j.board ↔ i.board = j.board := by
  rw [List.map_inj_left]
  constructor
  · intro h; funext s; exact h s (square_mem s)
  · intro h s _; rw [h]

theorem rightsBits (i j : Input) :
    wings.map (fun (c,w) => i.rights c w) = wings.map (fun (c,w) => j.rights c w) ↔ SameRights i.state j.state := by
  rw [List.map_inj_left]
  constructor
  · intro h c w; exact (bool_eq_iff _ _).mp (h (c,w) (wing_mem c w))
  · intro h a _; rcases a with ⟨c,w⟩; exact (bool_eq_iff _ _).mpr (h c w)

theorem orthodoxKey_iff (i j : Input) (hi : i.variant = false) (hj : j.variant = false) :
    orthodoxKey i = orthodoxKey j ↔ RepetitionEquivalent i.state j.state := by
  simp only [orthodoxKey,Prod.mk.injEq,boardBits,rightsBits,epBits_orthodox i j hi hj]
  rfl

/-- Nombre exact d'occurrences dans une liste d'états représentés par Input. -/
def countOrthodox (past : List Input) (i : Input) : Nat :=
  (past.filter fun j => decide (orthodoxKey j = orthodoxKey i)).length

theorem countOrthodox_eq (past : List Input) (i : Input) (hi : i.variant = false)
    (hp : ∀ j ∈ past, j.variant = false) :
    countOrthodox past i = occurrences (past.map Input.state) i.state := by
  classical
  unfold countOrthodox occurrences
  rw [List.filter_map,List.length_map]
  congr 1
  apply List.filter_congr
  intro j hj
  apply (bool_eq_iff _ _).mpr
  simp only [Function.comp_apply,decide_eq_true_eq]
  exact orthodoxKey_iff j i (hp j hj) hi


/-- Pour Chess960, seules les origines associées à des droits encore actifs
participent à l'identité. Une origine devenue sans effet est oubliée. -/
def rightOrigin (i : Input) (c : Color) (w : Wing) : Option (Square × Square) :=
  if i.rights c w then some (ks c (i.origin c),rs c (i.origin c) w) else none

def key960 (i : Input) : List (Option PieceView) × Color × List (Option (Square × Square)) × List Bool :=
  (allSquares.map i.board,i.turn,wings.map (fun (c,w) => rightOrigin i c w),epBits i)

theorem rightOrigin_iff (i j : Input) (c : Color) (w : Wing) :
    rightOrigin i c w = rightOrigin j c w ↔
    (i.state.rights c w ↔ j.state.rights c w) ∧
    (i.state.rights c w → ks c (i.origin c) = ks c (j.origin c) ∧ rs c (i.origin c) w = rs c (j.origin c) w) := by
  cases hi : i.rights c w <;> cases hj : j.rights c w <;> simp [rightOrigin,Input.state,hi,hj]

theorem rightsOrigins (i j : Input) :
    wings.map (fun (c,w) => rightOrigin i c w) = wings.map (fun (c,w) => rightOrigin j c w) ↔
    SameRights960 (position960 i) (position960 j) := by
  rw [List.map_inj_left]
  constructor
  · intro h
    exact ⟨fun c w => ((rightOrigin_iff i j c w).mp (h (c,w) (wing_mem c w))).1,
      fun c w => ((rightOrigin_iff i j c w).mp (h (c,w) (wing_mem c w))).2⟩
  · intro h a _
    rcases a with ⟨c,w⟩
    exact (rightOrigin_iff i j c w).mpr ⟨h.1 c w,h.2 c w⟩

theorem epBits_960 (i j : Input) (hi : i.variant = true) (hj : j.variant = true) :
    epBits i = epBits j ↔ SameEP960 (position960 i) (position960 j) := by
  rw [epBits,epBits,List.map_inj_left]
  constructor
  · intro h s t
    exact (legalMove_960 i hi _).symm.trans (((bool_eq_iff _ _).mp (h (s,t) (pair_mem s t))).trans (legalMove_960 j hj _))
  · intro h a _
    rcases a with ⟨s,t⟩
    exact (bool_eq_iff _ _).mpr ((legalMove_960 i hi _).trans ((h s t).trans (legalMove_960 j hj _).symm))

theorem key960_iff (i j : Input) (hi : i.variant = true) (hj : j.variant = true) :
    key960 i = key960 j ↔ RepetitionEquivalent960 (position960 i) (position960 j) := by
  simp only [key960,Prod.mk.injEq,boardBits,rightsOrigins,epBits_960 i j hi hj]
  rfl

def same960Bool (j i : Input) : Bool :=
  let a := key960 j
  let b := key960 i
  decide (a.1 = b.1) && decide (a.2.1 = b.2.1) &&
    decide (a.2.2.1 = b.2.2.1) && decide (a.2.2.2 = b.2.2.2)

-- Port Lean 4.35.0 : instance de décidabilité passée explicitement (aucune synthèse).
private theorem decide_iff_of_inst {p : Prop} (d : Decidable p) : @decide p d = true ↔ p :=
  @decide_eq_true_iff p d

-- Port Lean 4.35.0 : énoncé inchangé ; `simp` ne réécrit plus `decide (_ = _) = true`
-- ici, la preuve procède par composantes du quadruplet.
theorem same960Bool_iff (i j : Input) : same960Bool i j = true ↔ key960 i = key960 j := by
  unfold same960Bool
  simp only [Bool.and_eq_true, decide_iff_of_inst]
  generalize key960 i = a
  generalize key960 j = b
  obtain ⟨a1,a2,a3,a4⟩ := a
  obtain ⟨b1,b2,b3,b4⟩ := b
  simp only [Prod.mk.injEq, and_assoc]

def count960 (past : List Input) (i : Input) : Nat :=
  (past.filter fun j => same960Bool j i).length

theorem count960_eq (past : List Input) (i : Input) (hi : i.variant = true)
    (hp : ∀ j ∈ past, j.variant = true) :
    count960 past i = occurrences960 (past.map position960) (position960 i) := by
  classical
  unfold count960 occurrences960
  rw [List.filter_map,List.length_map]
  congr 1
  apply List.filter_congr
  intro j hj
  apply (bool_eq_iff _ _).mpr
  simp only [Function.comp_apply,decide_eq_true_eq]
  exact (same960Bool_iff j i).trans (key960_iff j i (hp j hj) hi)

end Chesslib.RepetitionProofs
