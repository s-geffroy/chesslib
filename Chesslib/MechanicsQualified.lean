import Chesslib.Validation.WallProofs
import Chesslib.Validation.NormativeClosure
import Chesslib.Validation.HistoricalContinuations
import Chesslib.Validation.OracleHistoryCounter
import Chesslib.Validation.VendorPortEquivalence
import Chesslib.Validation.GameCheck
import Chesslib.Validation.GameHistoryCheck
import Chesslib.Validation.GameSegments
import Chesslib.Validation.FenCheck
import Chesslib.Validation.Game960Check
import Chesslib.Validation.Game960Segments
import Chesslib.Validation.Fen960Check
import Chesslib.Validation.ForcedMate
open Chesslib.Vendor.Chess

/-! # Chesslib Mechanics : point d’entrée des résultats qualifiés

`import Chesslib.Mechanics` expose le noyau relationnel (géométrie, transitions,
historiques et fins). Le présent module importe également les adaptateurs
exécutables et les preuves de leur correspondance avec le modèle, ainsi que
les certificats de positions mortes et les résultats Chess960.

Les espaces de noms historiques sont conservés. Les scripts et corpus de
l’oracle indépendant ne font pas partie de cette interface Lean.
La certification normative FIDE complète est distincte de ces résultats.

Portage RC1.1 → Lean 4.35.0 : les modules `MechanicsQualified` et
`validation/*` de RC1.1 deviennent `Chesslib.MechanicsQualified` et
`Chesslib.Validation.*`. `Chesslib.Validation.VendorPortEquivalence` (2026-12-04)
démontre l'équivalence du `Position.get` porté avec sa sémantique Lean 4.15.0.
`Chesslib.Validation.GameCheck` (2026-12-05) valide formellement des parties
(légalité, mat, pat, coup illégal) par calcul vérifié par le noyau ;
`Chesslib.Validation.GameHistoryCheck` sous `GameHistory` (article 9, fins intrinsèques) ;
`Chesslib.Validation.GameSegments` pour les parties longues (preuve découpée) ;
`Chesslib.Validation.FenCheck` pour les positions FEN ;
`Chesslib.Validation.Game960Check`, `Game960Segments`, `Fen960Check` pour le Chess960 ;
`Chesslib.Validation.ForcedMate` : mat forcé (extension de périmètre du 2026-12-05).
-/
