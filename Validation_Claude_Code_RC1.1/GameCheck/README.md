# GameCheck : validation formelle de parties (2026-12-05)

> **Note (2026-12-06, renommage C2).** Ce document décrit l'état antérieur au renommage :
> il cite les noms RC1.1 (`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`,
> `nextDouble_iff` à la racine, extrait Chess.lean à la racine). Correspondance avec les noms
> actuels : `validation/c2/rename_map.json` ; vérification : `Validation_Claude_Code_RC1.1/C2/README.md`.

Demandé par l'utilisateur (« comment faire une validation formelle d'une partie ? »,
intégration autorisée le 2026-12-05). Aucun énoncé existant modifié, aucun axiome
ajouté, aucune dépendance ni configuration Lake changée. Aucun commit.

## Modifications

1. `Chesslib/Validation/OracleMoves.lean` (`OracleMoves.diff`) : les instances locales
   `Decidable` de `EnemyNonKing`, `AttackedBy`, `EpWitness` sont construites par
   `decidable_of_iff` au lieu de `rw [...]`. Même décision ; mais `rw` transportait
   l'instance par `propext`, ce qui bloque la réduction par le noyau : tout
   `decide +kernel` sur `legalEffect`/`safeFinal` échouait (mesuré : `safeFinal
   initialMaterial .white` non réductible avant, réduit après).
2. `Chesslib/Validation/GameCheck.lean` (nouveau, importé par `Chesslib.MechanicsQualified`) :
   `startInput`, `step`, `play`, `mateBool` ; théorèmes `step_sound`, `step_none`,
   `play_sound` (partie acceptée → `Reachable`), `mateBool_sound` (→ `Checkmate`),
   `game_legal`, `game_mate`, `game_illegal` ; exemple non vide (mat du lion).
3. `validation/games/` : `pgn2lean.py` (PGN → fichier Lean, python-chess comme
   analyseur non fiable, aller-retour des noms de coups vérifié par Lean) ;
   `opera.pgn`/`Opera.lean` (Morphy 1858, 33 demi-coups, grand roque, mat) ;
   `special_moves.pgn`/`SpecialMoves.lean` (prise en passant, sous-promotion en
   cavalier avec prise, petit roque) ; `GameCheckNegative.lean`.
4. `validation/EnvironmentAxiomAudit.lean` (+ `GameCheck`), `validation/revalidate.sh`
   (+ étapes 22 parties, 23 régénération du convertisseur).

## Résultats (`logs/`, résumé `logs/00_summary.txt`)

| Contrôle | Résultat |
|---|---|
| `lake build Chesslib` | 756 jobs, 0 erreur ; 2 avertissements « module system » inchangés |
| Réélaboration, audit | `ENVIRONMENT_AUDIT_OK modules=28 declarations=1606 theorems=858` ; axiomes ⊆ {propext, Classical.choice, Quot.sound} |
| SourceScan | 0 occurrence dans `Chesslib/` (15 dans les listes de marqueurs des outils) |
| CompareSources | `COMPARE_SOURCES_OK` |
| Rejeux RC1.1 (CLI), répétitions, API, Quickstart, différentiel | inchangés : tous OK |
| Oracles Python régénérés | 15/15 identiques octet par octet aux références RC1.1 |
| Parties (`22_games`) | `opera_mate`, `specialMoves_legal`, `king_jump_illegal` + 4 contrôles : OK, ~11 s |
| Convertisseur (`23`) | fichiers régénérés identiques (`PGN2LEAN_REGEN_OK`) |
| Empreintes vs `C5_B4` (`fingerprint_diff.txt`) | 1 034 communes : **0 type différent** ; valeurs brutes : 3 (les 3 instances) ; valeurs normalisées : 10 définitions d'`OracleMoves` (les 3 instances et celles qui les utilisent : `effect`, `inCheck`, `safeFinal`, instances `Available`, `OrdinaryShape`, `Safe`, `KingPathSafe`), 0 théorème ; 0 supprimée ; 14 ajoutées (`GameCheck`) |

Les 10 valeurs différentes ne diffèrent que par le terme d'instance `Decidable`
(sous-singleton : même décision) ; les oracles et rejeux identiques le confirment
par l'exécution.

Contrôles complémentaires (scratchpad, non conservés dans le dépôt) :
- partie aléatoire python-chess de 200 demi-coups (graine 20261205) : légalité
  prouvée par le noyau, ~20 s ;
- altération d'`Opera.lean` : dernier coup changé → 2 erreurs (noms, mat) ;
  nom attendu changé → 1 erreur.

L'audit compte une constante exclue de plus : `GameCheck.play._unsafe_rec`,
auxiliaire engendré par le compilateur (comme `legacyGet!._unsafe_rec`) ; la
définition logique `play` est auditée.

## Limites

- Orthodoxe, depuis la position initiale ; ni pat, ni article 9 (répétitions,
  compteurs), ni Chess960, ni positions FEN arbitraires.
- Coût mesuré : ~0,1 s par demi-coup dans le noyau (dépend de la position).
- Le théorème porte sur la relation Chesslib : sa fidélité au texte FIDE reste
  soumise à A2.

## Utilisation

```
python3 -I -B validation/games/pgn2lean.py --name maPartie partie.pgn > MaPartie.lean
lake env lean MaPartie.lean
```
