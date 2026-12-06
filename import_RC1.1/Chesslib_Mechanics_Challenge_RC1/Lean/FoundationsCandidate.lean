import Mathlib.Data.Fintype.Prod
import Mathlib.Logic.Relation
import Chess.Basic

/-!
# Fondements et géométrie
Réemploi de RC1. `Square` est un couple de coordonnées bornées : rangée 0 = rangée 8, colonne 0 = a. Une case ne peut donc pas sortir de l’échiquier. Les relations géométriques ne vérifient ni les obstacles, ni la couleur des pièces, ni la sécurité du roi. FIDE 2.1, 3.2–3.8.
-/
namespace Chesslib.M00

/-- Case de l’échiquier : deux indices compris entre 0 et 7. -/
abbrev Square := Fin 8 × Fin 8
abbrev RawCoord := Nat × Nat

def toRaw (s : Square) : RawCoord := (s.1.val, s.2.val)

/-- Conversion partielle : renvoie `none` dès qu’une coordonnée est hors de l’échiquier. -/
def fromRaw (r : RawCoord) : Option Square :=
  if h₁ : r.1 < 8 then
    if h₂ : r.2 < 8 then some (⟨r.1, h₁⟩, ⟨r.2, h₂⟩) else none
  else none

theorem square_card : Fintype.card Square = 64 := by
  simp [Square, Fintype.card_prod]

theorem fromRaw_toRaw (s : Square) : fromRaw (toRaw s) = some s := by
  rcases s with ⟨r, c⟩
  simp [fromRaw, toRaw, r.isLt, c.isLt]

/-- Conversion d'une case bornée vers la représentation `Coords` de Chess.lean.
Les deux modèles utilisent la même orientation : a8 = (0, 0).
Aucune modification du code amont n'est nécessaire. -/
def toChessCoords (s : Square) : _root_.Coords := ⟨s.1.val, s.2.val⟩

/-- Conversion inverse partielle. Chess.lean utilise des coordonnées naturelles
sans borne intégrée au type ; les coordonnées hors échiquier sont rejetées. -/
def fromChessCoords (c : _root_.Coords) : Option Square :=
  fromRaw (c.row, c.col)

/-- L'aller-retour préserve chaque case de l'échiquier. -/
theorem fromChessCoords_toChessCoords (s : Square) :
    fromChessCoords (toChessCoords s) = some s := by
  exact fromRaw_toRaw s

/-- Une coordonnée hors échiquier est rejetée, même si elle est représentable
par le type `Coords` de Chess.lean. -/
example : fromChessCoords ⟨8, 0⟩ = none := by
  decide

theorem toRaw_injective : Function.Injective toRaw := by
  intro a b h
  have ha := fromRaw_toRaw a
  have hb := fromRaw_toRaw b
  rw [h, hb] at ha
  exact (Option.some.inj ha).symm

/-- Une application associe à chaque case soit une pièce, soit une case vide. -/
abbrev Board (Piece : Type) := Square → Option Piece

/-- Modifie exactement une case ; les autres restent identiques. -/
def put {Piece : Type} (b : Board Piece) (s : Square) (p : Option Piece) : Board Piece :=
  Function.update b s p

theorem put_same {Piece : Type} (b : Board Piece) (s : Square) (p : Option Piece) :
    put b s p s = p := by
  simp [put]

theorem put_other {Piece : Type} (b : Board Piece) (s t : Square)
    (p : Option Piece) (h : t ≠ s) : put b s p t = b t := by
  simp [put, Function.update, h]

/-- Différence verticale signée, positive vers le bas du diagramme. -/
def dr (s t : Square) : Int := (t.1.val : Int) - (s.1.val : Int)
/-- Différence horizontale signée, positive vers la droite. -/
def dc (s t : Square) : Int := (t.2.val : Int) - (s.2.val : Int)

/-- Un pas dans une direction quelconque, sans rester sur place. -/
def KingGeometry (s t : Square) : Prop :=
  s ≠ t ∧ (dr s t).natAbs ≤ 1 ∧ (dc s t).natAbs ≤ 1

/-- Deux cases selon un axe et une selon l’autre ; aucun obstacle intermédiaire. -/
def KnightGeometry (s t : Square) : Prop :=
  ((dr s t).natAbs = 1 ∧ (dc s t).natAbs = 2) ∨
  ((dr s t).natAbs = 2 ∧ (dc s t).natAbs = 1)

/-- Même colonne ou rangée, à distance non nulle. -/
def RookGeometry (s t : Square) : Prop := s ≠ t ∧ (dr s t = 0 ∨ dc s t = 0)
/-- Même diagonale, à distance non nulle. -/
def BishopGeometry (s t : Square) : Prop := s ≠ t ∧ (dr s t).natAbs = (dc s t).natAbs
/-- Le pion contrôle les deux diagonales vers l’avant, et non la case devant lui. -/
def PawnControl (forward : Int) (s t : Square) : Prop :=
  dr s t = forward ∧ (dc s t).natAbs = 1

-- Generic relation contracts. LegalStep must be supplied by a non-circular
-- normative specification, not by an unchecked move generator.
/-- Clôture réflexive et transitive : zéro, un ou plusieurs pas. -/
def ReachableFrom {State : Type} (step : State → State → Prop) (a b : State) : Prop :=
  Relation.ReflTransGen step a b

def MatePossible {State : Type} (step : State → State → Prop)
    (isMate : State → Prop) (s : State) : Prop :=
  ∃ t, ReachableFrom step s t ∧ isMate t

def DeadCandidate {State : Type} (step : State → State → Prop)
    (isMate : State → Prop) (s : State) : Prop :=
  ¬ MatePossible step isMate s

-- No opponent universal rule is admissible merely because responses are empty.
def NonvacuousAll {Move : Type} (legal good : Move → Prop) : Prop :=
  (∃ m, legal m) ∧ ∀ m, legal m → good m

theorem nonvacuous_empty {Move : Type} (legal good : Move → Prop)
    (h : ∀ m, ¬ legal m) : ¬ NonvacuousAll legal good := by
  intro H
  obtain ⟨m, hm⟩ := H.1
  exact h m hm

#print axioms square_card
#print axioms fromRaw_toRaw
#print axioms fromChessCoords_toChessCoords
#print axioms toRaw_injective
#print axioms put_same
#print axioms put_other
#print axioms nonvacuous_empty
end Chesslib.M00

/-! Final documentary trace (not certified).
Square: FIDE2023:1.1:f02, FIDE2023:2.1:f01
RawCoord: 
toRaw: 
fromRaw: 
square_card: FIDE2023:2.1:f01
fromRaw_toRaw: 
toRaw_injective: 
Board: FIDE2023:1.1:f02
put: 
put_same: 
put_other: 
dr: 
dc: 
KingGeometry: FIDE2023:3.8.1:f01
KnightGeometry: FIDE2023:3.6:f01
RookGeometry: FIDE2023:3.3:f01, FIDE2023:3.3:f02, FIDE2023:3.4:f01
BishopGeometry: FIDE2023:2.4:f03, FIDE2023:3.2:f01, FIDE2023:3.4:f02
PawnControl: FIDE2023:3.7.3:f01
ReachableFrom: 
MatePossible: 
DeadCandidate: 
NonvacuousAll: 
nonvacuous_empty: 
-/
