# Corrections de maintenabilité C1, C3, C4 (2026-12-04)

> **Note (2026-12-06, renommage C2).** Ce document décrit l'état antérieur au renommage :
> il cite les noms RC1.1 (`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`,
> `nextDouble_iff` à la racine, extrait Chess.lean à la racine). Correspondance avec les noms
> actuels : `validation/c2/rename_map.json` ; vérification : `Validation_Claude_Code_RC1.1/C2/README.md`.

Réserves C1, C3 et C4 du rapport `../VALIDATION_CLAUDE_CODE_RC1.1.md`, traitées à la
demande de l'utilisateur. Aucun énoncé modifié, aucune preuve modifiée, aucun
axiome ajouté, aucune dépendance ni configuration Lake changée. Aucun commit.

## Modifications

### C1 — instances `Decidable` centralisées

- Nouveaux modules `Chesslib/Mechanics/Decidable.lean` (11 instances : géométries,
  `PawnControl`, `Within`, `Between`, `Clear`, `Control`, `PawnForward`, `decSource`)
  et `Chesslib/Mechanics/Decidable960.lean` (`OnSegment`, défini après
  `ArticleOneTwoCandidate`). Importés par `Chesslib.Mechanics`.
- Instances `scoped` dans `Chesslib.M00.Decidable`, activées par
  `open Chesslib.M00.Decidable` exactement à l'emplacement des anciens blocs
  `local instance` : portée identique, aucun effet sur les modules qui ne
  l'ouvrent pas (`Article9Candidate`, `Chess960Candidate` utilisent `open Classical`).
- Sites remplacés : `ArticleOneTwoCandidate`, `OraclePrelude`, `OracleMoves`,
  `DeadPositionProofs` (2 blocs), `WallProofs` (2 blocs), `Chess960Closure`
  (6 instances `let _` dans deux preuves, remplacées par `open … in`).
  48 constantes d'instance dupliquées → 12.
- Conservées locales (site unique) : les instances propres à `OracleMoves`
  (`EnemyNonKing`, `AttackedBy`, `Safe`, …, qui dépendent de lemmes de ce module),
  `ownSide` (`WallProofs`) et l'instance sur le `match` de `attacked_iff_source`
  (`ArticleOneTwoCandidate`) : Lean engendre un `match` auxiliaire propre à chaque
  module, l'instance centrale ne s'y applique donc pas par synthèse (essai : échec
  de compilation, documenté en commentaire).
- **Correction du rapport initial** : les 3 preuves adaptées au portage
  (`rights_orthodox`, `legalEffect_iff`, `same960Bool_iff`) ne sont **pas** dues à
  la duplication des instances de base. Après C1, leurs preuves d'origine échouent
  toujours (changement de comportement de `simp` en Lean 4.35.0, instances propres
  à `OracleMoves`) ; les preuves portées sont conservées.

### C3 — bruit de build et ressources

- 114 `#print axioms` et 2 `#eval` retirés de 16 modules de bibliothèque,
  regroupés dans `validation/LibraryAxiomReport.lean` (noms complets résolus par
  Lean, ordre d'origine ; les `#eval` deviennent des `#guard … == 960`).
  Sorties identiques aux sorties d'origine, à l'abréviation d'affichage
  `choice`/`Classical.choice` près (`open Classical` dans `Article9Candidate`).
  Le build ne produit plus aucune information (`01_lake_build`, `02_elaborate_all`).
- `maxHeartbeats 0` (illimité) remplacé par 400 000 pour les deux preuves
  `decide` de `Chess960Candidate`. Mesure sous Lean 4.35.0 :
  `backRankCodes_length` échoue à 20 000 et passe à 50 000 ;
  `codesForBishop_valid` échoue à 50 000 et passe à 75 000 ; marge > 5x.
  Les `decide` massifs eux-mêmes sont conservés (preuves inchangées).

### C4 — fichier vendu réduit

- `Chesslib/Vendor/Chess/Basic.lean` : 929 → 184 lignes. Conservé à l'identique :
  syntaxe et macro du plateau, `Coords`, `Piece`, `Side`, `Side.other`, `Squares`,
  `Position`, `Position.get`, `game_start`. Retirés : générateur de coups,
  `ForcedWin`, `IsReachable`, délaborateur, `ChessMove`, etc. (liste dans
  `Chesslib/Vendor/Chess/NOTICE.md`, section « Réduction »).
- Seules lignes absentes de l'amont : en-tête de provenance et `Position.get`
  (`l[i]!`, modification de portage déjà documentée).
- Effet : plus aucune constante `unsafe`/`partial` dans l'environnement audité
  (5 → 0) ; `Position.set` (qui utilisait aussi `get!`) disparaît.

## Outils de validation ajoutés ou modifiés

| Fichier | Rôle |
|---|---|
| `validation/DeclarationFingerprint.lean` | empreinte du type et de la valeur élaborés de chaque déclaration publique ; forme normalisée (instances, `match` auxiliaires, théorèmes remplacés par leur contenu ou leur énoncé) |
| `validation/python_rc1.1/fingerprint_diff.py` | comparaison de deux fichiers d'empreintes |
| `validation/CompareSources.lean` | classe les lignes retirées ; échoue si une en-tête de déclaration d'origine manque (signature avant `:=` comparée) |
| `validation/EnvironmentAxiomAudit.lean` | + modules `Decidable`, `Decidable960` |
| `validation/LibraryAxiomReport.lean` | `#print axioms` déplacés (C3) |
| `validation/python_rc1.1/differential_check.py` | test différentiel comparé directement à python-chess |
| `validation/revalidate.sh` | chaîne complète (21 étapes) |

## Résultats (journaux dans `logs/`, résumé `logs/00_summary.txt`)

| Contrôle | Résultat |
|---|---|
| `lake build Chesslib` | 754 jobs, 0 erreur, 0 information ; 2 avertissements « module system » inchangés |
| Réélaboration des 26 fichiers de la bibliothèque | 0 erreur |
| `EnvironmentAxiomAudit` | `ENVIRONMENT_AUDIT_OK modules=26 declarations=1558 theorems=827 excluded_unsafe_partial=0` ; axiomes ⊆ {propext, Classical.choice, Quot.sound} |
| `SourceScan` | 39 fichiers ; 15 occurrences, toutes dans les listes de marqueurs des outils (`SourceScan`, `EnvironmentAxiomAudit`), 0 dans `Chesslib/` |
| `CompareSources` | `COMPARE_SOURCES_OK`, 0 en-tête de déclaration d'origine manquante (4 corps `String.mk` documentés) |
| Tests autonomes d'origine | AxiomCheck 251 audits, TemporalTests, TerminalTests 9, PublicAPITest 4, Quickstart : 0 erreur ; contrôle négatif détecté |
| Rejeux Lean des oracles | contrôles 43/43, transitions 198/198, compteur 13/13, roque 742/742, répétitions 18/18 |
| Oracles Python régénérés | **15/15 fichiers identiques octet par octet** aux références RC1.1 |
| Différentiel python-chess | 7/7 ensembles de coups identiques |
| Empreintes (référence = sources avant C1/C3/C4, `baseline_sources.tar.gz`) | 1 017 déclarations communes : **0 type normalisé et 0 valeur normalisée différents** ; 184 supprimées = 48 instances dupliquées (toutes de valeur normalisée identique à une des 12 ajoutées) + 136 constantes de `Chess.Basic` ; 152 constantes conservées de `Chess.Basic` : type et valeur bruts identiques |

Différences brutes expliquées : le type de `OracleMoves.enemy_iff` et la valeur de
10 définitions changent uniquement par le nom d'instances ou de `match`
auxiliaires (empreinte normalisée identique).

## Méthode de référence

Les sources d'avant maintenance (`baseline_sources.tar.gz`) ont été compilées
module par module avec `lean --root -o` dans un dossier temporaire placé en tête de
`LEAN_PATH` (sans modifier le projet ni `.lake`), puis
`validation/DeclarationFingerprint.lean` a été exécuté contre elles
(`fingerprint_baseline.txt`) et contre la version actuelle
(`logs/15_fingerprint.txt`) ; écarts : `fingerprint_diff.txt`.

## Reproduction

```
bash validation/revalidate.sh "$PWD/<dossier>"     # 21 étapes, ~3 min
python3 -I -B validation/python_rc1.1/fingerprint_diff.py \
  Validation_Claude_Code_RC1.1/C1_C3_C4/fingerprint_baseline.txt <dossier>/15_fingerprint.txt
```
