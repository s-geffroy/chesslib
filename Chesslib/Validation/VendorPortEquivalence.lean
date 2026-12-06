import Chesslib.Vendor.Chess.Basic
open Chesslib.Vendor.Chess
/-!
# Équivalence du portage de `Position.get` (réserve B4, 2026-12-04)

Le portage Lean 4.35.0 de Chess.lean a remplacé, dans `Position.get`,
`(p.squares.get! c.row).get! c.col` par `(p.squares[c.row]!)[c.col]!`, car
`List.get!` a été retiré du cœur Lean. Ce module démontre que la nouvelle
définition est égale à l'ancienne sémantique, pour toute position et toute
case, y compris hors bornes (valeur par défaut).

`legacyGet!` est une copie à l'identique, renommée, de `List.get!` de Lean 4.15.0
(version de RC1.1), fichier `src/Init/Data/List/BasicAux.lean`,
https://raw.githubusercontent.com/leanprover/lean4/v4.15.0/src/Init/Data/List/BasicAux.lean
(Apache-2.0, Copyright (c) 2019 Microsoft Corporation ; consulté le 2026-12-04).
`legacyPositionGet` reprend le corps d'origine de `Position.get` (Chess.lean,
révision 4f0c2887128b6c669509df8647fd8c98012e28af) avec cette copie.

Limite : la fidélité de la copie à la source 4.15.0 est une comparaison de texte ;
elle n'est pas vérifiable dans Lean 4.35.0, où la constante d'origine n'existe plus.
-/
universe u

namespace Chesslib.VendorPort

/--
Copie de `List.get!` (Lean 4.15.0). Returns the `i`-th element in the list (zero-based).

If the index is out of bounds (`i ≥ as.length`), this function panics when executed, and returns
`default`. See `get?` and `getD` for safer alternatives.
-/
def legacyGet! {α : Type u} [Inhabited α] : (as : List α) → (i : Nat) → α
  | a::_,  0   => a
  | _::as, n+1 => legacyGet! as n
  | _,     _   => panic! "invalid index"

/-- Sémantique d'origine de `Position.get` (Chess.lean, avant portage). -/
def legacyPositionGet (p : Position) (c : Coords) : Option (Piece × Side) :=
  (legacyGet! (legacyGet! p.squares c.row) c.col)

/-- L'ancien `List.get!` et l'accès `l[i]!` de Lean 4.35.0 coïncident partout. -/
theorem legacyGet!_eq_getElem! {α : Type u} [Inhabited α] (l : List α) (i : Nat) :
    legacyGet! l i = l[i]! := by
  induction l generalizing i with
  | nil => rfl
  | cons a l ih =>
    cases i with
    | zero => rfl
    | succ n => simp only [legacyGet!, ih, List.getElem!_cons_succ]

/-- Réserve B4 levée : `Position.get` porté = sémantique d'origine, pour toute position
et toute case (y compris hors de l'échiquier, où les deux valent `none`). -/
theorem position_get_eq_legacy (p : Position) (c : Coords) :
    p.get c = legacyPositionGet p c := by
  simp only [Position.get, legacyPositionGet, legacyGet!_eq_getElem!]

/-- Non-vacuité : hors bornes, l'ancienne sémantique renvoie la valeur par défaut. -/
example : legacyPositionGet game_start ⟨8, 0⟩ = none := rfl
/-- Contrôle concret : la case e1 (rangée 7, colonne 4) contient le roi blanc. -/
example : legacyPositionGet game_start ⟨7, 4⟩ = some (.king, .white) := by decide

end Chesslib.VendorPort
