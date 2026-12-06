import Chesslib.Mechanics.Article3
/-!
# Instances de décidabilité partagées (géométrie et contrôle)

Instances centralisées (maintenabilité C1, 2026-12-04). Elles remplacent les
blocs `local instance` identiques autrefois recopiés dans `Article2`,
`OraclePrelude`, `OracleMoves`, `DeadPositionProofs`, `WallProofs` et
`Chess960Closure`. Elles sont `scoped` : actives seulement après
`open Chesslib.Instances`, placé là où figuraient les blocs locaux, afin de
conserver la portée d'origine et de ne rien changer pour les autres modules.
Aucune définition ni aucun énoncé n'est modifié.
-/
namespace Chesslib.Instances
open Chesslib Chesslib.Article3

scoped instance (s t : Square) : Decidable (KnightGeometry s t) := by unfold KnightGeometry; infer_instance
scoped instance (s t : Square) : Decidable (RookGeometry s t) := by unfold RookGeometry; infer_instance
scoped instance (s t : Square) : Decidable (BishopGeometry s t) := by unfold BishopGeometry; infer_instance
scoped instance (s t : Square) : Decidable (KingGeometry s t) := by unfold KingGeometry; infer_instance
scoped instance (f : Int) (s t : Square) : Decidable (PawnControl f s t) := by unfold PawnControl; infer_instance
scoped instance (a x b : Int) : Decidable (Within a x b) := by unfold Within; infer_instance
scoped instance (s u t : Square) : Decidable (Between s u t) := by unfold Between; infer_instance
scoped instance (b : Material) (s t : Square) : Decidable (Clear b s t) := by unfold Clear; infer_instance
scoped instance (b : Material) (p : PieceView) (s t : Square) : Decidable (Control b p s t) := by
  unfold Control
  cases p.kind <;> infer_instance
scoped instance (b : Material) (c : Color) (s t : Square) : Decidable (PawnForward b c s t) := by unfold PawnForward; infer_instance
/-- Décision du contrôle depuis une case source donnée (utilisée pour décider `AttackedBy`). -/
scoped instance decSource (b : Material) (c : Color) (s t : Square) : Decidable (match b s with | none => False | some p => p.color = c ∧ Control b p s t) := by
  cases b s <;> infer_instance

end Chesslib.Instances
