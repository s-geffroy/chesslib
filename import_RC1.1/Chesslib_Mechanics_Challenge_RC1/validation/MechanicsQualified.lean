import WallProofs
import NormativeClosure
import HistoricalContinuations
import OracleHistoryCounter

/-! # Chesslib Mechanics : point d’entrée des résultats qualifiés

`import Mechanics` expose le noyau relationnel (géométrie, transitions,
historiques et fins). Le présent module importe également les adaptateurs
exécutables et les preuves de leur correspondance avec le modèle, ainsi que
les certificats de positions mortes et les résultats Chess960.

Les espaces de noms historiques sont conservés. Les scripts et corpus de
l’oracle indépendant ne font pas partie de cette interface Lean.
La certification normative FIDE complète est distincte de ces résultats.
-/
