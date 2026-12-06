import Chesslib.Mechanics.Chess960
import Chesslib.Mechanics.Instances
/-!
# Instances de décidabilité partagées (segments Chess960)

Complète `Chesslib.Mechanics.Instances` dans le même espace de noms : la
définition `OnSegment` est postérieure à `Article2`, qui utilise
déjà les instances de base. Instance `scoped`, activée par
`open Chesslib.Instances` (maintenabilité C1, 2026-12-04).
-/
namespace Chesslib.Instances
open Chesslib Chesslib.Article3 Chesslib.Chess960

scoped instance (a z x : Square) : Decidable (OnSegment a z x) := by unfold OnSegment; infer_instance

end Chesslib.Instances
