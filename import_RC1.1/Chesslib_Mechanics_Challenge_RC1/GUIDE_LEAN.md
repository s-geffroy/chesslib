> **Complément RC1.1 :** voir `FAIRE_TOURNER_LE_CODE.md` (procédure actuelle), `CHALLENGE_RC1.md` et `RELEASE_NOTES.md`. Les instructions historiques ci-dessous peuvent différer ; privilégier le nouveau guide.

# Guide de lecture de Chesslib Mechanics (RC1)

Périmètre M01–M09 et D1–D6 : mécanique intrinsèque orthodoxe et Chess960,
phase A. Pas de moteur de recherche, stratégie, classement ou arbitrage.
Les noms de modules et de déclarations historiques sont préservés pour
ne pas casser les travaux existants. Les preuves sont en Lean 4.15.0.

## Deux points d'entrée

```lean
import Mechanics
-- Pour accéder en plus aux résultats de qualification :
-- import MechanicsQualified
```

Le premier expose le modèle relationnel ; le second expose également les
adaptateurs et les preuves déjà écrites dans `validation/`. Aucun code Python
ni corpus généré n'est importé. Il n'est pas nécessaire de dupliquer les modules
ni de déplacer les sources qualifiées pour les rendre importables.

## Chemin de lecture

| Module | Rôle | Points d'entrée |
|---|---|---|
| `FoundationsCandidate` | Grille finie, géométrie, relations | `Square`, `Board`, `KingGeometry` |
| `Article3Candidate` | Pièces, contrôle, mouvements et effets | `Material`, `State`, `Move`, `MaterialStep`, `LegalStep`, `Reachable` |
| `ArticleOneTwoCandidate` | Position orthodoxe de départ et exemples | `initialMaterial`, `initialState` |
| `ArticleOneThreeAudit_v026` | Contraintes nécessaires et invariants | `LocalDomain`, `PromotionBudget`, `RightsCoherent`, `DoubleCoherent` |
| `Article5Candidate` | Mat, pat, possibilité de mat, positions mortes | `Checkmate`, `Stalemate`, `MatePossible`, `DeadPosition` |
| `Article9Candidate` | Historiques, répétitions, compteurs, arrêts | `ValidHistory`, `GameHistory`, `RepetitionEquivalent`, `MechanicalStop` |
| `Chess960Candidate` | Origines, roque, configurations, historiques 960 | `Position`, `LegalStep960`, `ValidBackRank`, `LocalDomain960` |
| `Mechanics` | Import de synthèse | Les sept modules précédents |
| `OraclePrelude`, `OracleMoves` | Adaptation finie et calcul des transitions | `Input`, `legalEffect`, `legalMoves` |
| `OracleMoveProofs`, `OracleBridgeCandidate`, `TransitionProofs` | Correspondance entre calcul et relation | `enumerate_orthodox`, `enumerate_960` |
| `OracleHistoryCounter`, `RepetitionProofs` | Compteurs et clés calculables | `quietBool_eq`, `countOrthodox_eq`, `count960_eq` |
| `ResidualProofs`, `Chess960Closure` | Invariants, unicité, cardinalité | `legalMoves_nodup`, `validRankSet_card`, `fromStart960_localDomain` |
| `DeadPositionProofs`, `WallProofs` | Certificats terminaux et qualification du roque | `bishopsOn_dead`, `loneKnight_dead`, `wall_dead`, `orthodox_castle_iff_960` |

## Lire les objets mathématiques

- Une case (`Square`) est un couple de `Fin 8` : rangée 0 = rangée 8 en notation
  algébrique, colonne 0 = fichier a. `Board` est une fonction totale de case
  vers une éventuelle pièce. Une case vide est `none`.
- `State` contient le placement, le trait, les droits historiques et la
  métadonnée du dernier double pas. Il n'inclut ni horloge physique ni historique
  de partie complet. Pour Chess960, `Position` contient aussi les origines.
- `MaterialStep` décrit l'effet matériel. `LegalStep` ajoute la sécurité,
  l'alternance et les effets historiques. Un prédicat `Prop` est une proposition
  à démontrer ; il ne constitue pas nécessairement un algorithme décidable.
- `LocalDomain` impose des invariants nécessaires ; ne pas le confondre avec
  `OrthodoxReachable`, qui exige une trajectoire depuis l'origine.
- `GameHistory` empêche la continuation après un arrêt intrinsèque ; `ValidHistory`
  et `Reachable` décrivent les trajectoires abstraites, sans ces arrêts.
- `MatePossible` est une existence de chemin et non une stratégie gagnante.
  Les certificats de `DeadPosition` sont suffisants ; ils ne sont pas un décideur
  général.

## Premières commandes Lean

Dans un fichier Lean du workspace compilé :

```lean
import MechanicsQualified
#check Chesslib.M00.Article3.LegalStep
#check Chesslib.M00.TransitionProofs.enumerate_orthodox
#check Chesslib.M00.ResidualProofs.validRankSet_card
#print axioms Chesslib.M00.ResidualProofs.validRankSet_card
```

`#check` affiche le type d'une déclaration. `#print axioms` montre les axiomes
transitivement utilisés. Les axiomes usuels observés sont `propext`,
`Classical.choice`, `Quot.sound` ; `sorryAx` ne doit pas apparaître. Une preuve
de type ne certifie pas à elle seule une interprétation juridique de la FIDE.
Le fichier `validation/PublicAPITest.lean` regroupe ces contrôles ; il ne doit
être déclaré réussi qu'après exécution réelle sur le point d'entrée compilé.

## Limites de l'interface

Les fonctions calculables emploient l'adaptateur `Input` et les preuves sont
relatives à sa représentation et au drapeau de variante. Il n'est pas prévu
ici de solveur de positions mortes, de convertisseur PGN/FEN général certifié,
ni de moteur optimisé. Les modules portent les noms de leur histoire de
qualification (`Candidate`, `Audit`), ce qui n'invalide pas les preuves
acceptées mais ne signifie pas que la conformité normative intégrale est acquise.

## Complément RC1

`NormativeClosure` ajoute les preuves `opposite_moves` et `opposite_moves960` sur la projection hypothétique de la couleur hors trait. Voir la revue normative RC1 pour les limites.
