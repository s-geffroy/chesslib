# C5 et B4 (2026-12-04)

> **Note (2026-12-06, renommage C2).** Ce document décrit l'état antérieur au renommage :
> il cite les noms RC1.1 (`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`,
> `nextDouble_iff` à la racine, extrait Chess.lean à la racine). Correspondance avec les noms
> actuels : `validation/c2/rename_map.json` ; vérification : `Validation_Claude_Code_RC1.1/C2/README.md`.

Réserves C5 (maintenabilité) et B4 (mineure) du rapport
`../VALIDATION_CLAUDE_CODE_RC1.1.md`, traitées à la demande de l'utilisateur.
Aucun énoncé ni aucune preuve existants modifiés, aucun axiome ajouté, aucune
dépendance ni configuration Lake changée. Aucun commit.

## C5 — rejeux sans API interne de Lean

- Avant : `validation/ReplayStandaloneTests.lean`, `ReplayControls.lean`,
  `ReplayMoves.lean`, `ReplayOracles.lean` élaboraient les fichiers d'origine
  dans le processus Lean via `IO.processCommands` (API interne, fragile d'une
  version à l'autre). Archivés : `obsolete_replays_processCommands.tar.gz`,
  retirés de `validation/`.
- Après : `validation/python_rc1.1/replay_rc11.py` recopie chaque fichier d'origine
  de l'archive (5 tests autonomes, 4 fichiers d'oracle générés), réécrit
  **uniquement** ses lignes `import` vers le module porté correspondant (table
  explicite ; échec sur import inconnu), puis l'élabore par la CLI publique
  `lean --json` dans un processus séparé et analyse les messages JSON
  (sévérité, texte).
- Gain de fidélité : chaque test retrouve sa clôture d'import d'origine
  (ex. `TemporalTests` n'importe que `Article9Candidate`), au lieu d'être élaboré
  dans l'environnement complet `MechanicsQualified`.
- Contrôles négatifs : preuve fausse → exit 1 et 1 erreur ; référence amputée
  d'une ligne → différence détectée.
- `ReplayRepetition.lean` est conservé (il n'utilise pas `IO.processCommands`).
- Restent fondés sur l'API de métaprogrammation de Lean (publique mais
  susceptible d'évoluer) : `EnvironmentAxiomAudit.lean`, `DeclarationFingerprint.lean`.

## B4 — équivalence `List.get!` / `l[i]!` démontrée

Module `Chesslib/Validation/VendorPortEquivalence.lean` (importé par
`Chesslib.MechanicsQualified`, donc audité) :

- `legacyGet!` : copie à l'identique, renommée, de `List.get!` de Lean 4.15.0
  (version de RC1.1), source primaire
  https://raw.githubusercontent.com/leanprover/lean4/v4.15.0/src/Init/Data/List/BasicAux.lean
  (Apache-2.0, © 2019 Microsoft Corporation ; consultée le 2026-12-04 via un agent
  de récupération web, texte recopié de son rapport).
- `legacyPositionGet` : corps d'origine de `Position.get` avec cette copie.
- `legacyGet!_eq_getElem! : legacyGet! l i = l[i]!` (toute liste, tout indice).
- `position_get_eq_legacy : p.get c = legacyPositionGet p c` (toute position,
  toute case, y compris hors bornes). Axiomes : `propext` seul.
- Contrôles concrets : hors bornes `⟨8,0⟩` → `none` ; e1 → roi blanc.
- Limite : la conformité de `legacyGet!` au texte 4.15.0 est une comparaison de
  texte, non vérifiable dans Lean 4.35.0 où la constante d'origine n'existe plus.
- L'audit compte 1 constante `partial` exclue : `legacyGet!._unsafe_rec`,
  auxiliaire engendré par le compilateur pour l'exécution ; la définition logique
  (`List.brecOn`) est auditée.

## Résultats (`logs/`, résumé `logs/00_summary.txt`)

| Contrôle | Résultat |
|---|---|
| `lake build Chesslib` | 755 jobs, 0 erreur, 0 information ; 2 avertissements « module system » inchangés |
| Réélaboration (27 fichiers) | 0 erreur |
| `EnvironmentAxiomAudit` | `ENVIRONMENT_AUDIT_OK modules=27 declarations=1577 theorems=839` ; axiomes ⊆ {propext, Classical.choice, Quot.sound} |
| `SourceScan` | 36 fichiers ; 0 occurrence dans `Chesslib/` |
| `CompareSources` | `COMPARE_SOURCES_OK` |
| `replay_rc11.py` (CLI) | AxiomCheck 251 audits, TemporalTests, TerminalTests 9, PublicAPITest 4, Quickstart : 0 erreur, 0 avertissement ; contrôles 43/43, transitions 198/198, compteur 13/13, roque 742/742 ; 2 contrôles négatifs OK |
| `ReplayRepetition` | 18/18 traces, 0 divergence |
| Oracles Python régénérés | 15/15 fichiers identiques octet par octet aux références RC1.1 |
| Différentiel python-chess | 7/7 |
| Empreintes vs état après C1/C3/C4 | 1 029 communes, 0 type ni valeur (brut ou normalisé) différent ; 0 supprimée ; 5 ajoutées (module B4) |

## Reproduction

```
bash validation/revalidate.sh "$PWD/<dossier>"
python3 -I -B validation/python_rc1.1/fingerprint_diff.py \
  Validation_Claude_Code_RC1.1/C1_C3_C4/logs/15_fingerprint.txt <dossier>/15_fingerprint.txt
```
