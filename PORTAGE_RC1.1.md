# Portage Chesslib Mechanics RC1.1 → Lean 4.35.0

> **Note (2026-12-06, renommage C2).** Ce document décrit l'état antérieur au renommage :
> il cite les noms RC1.1 (`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`,
> `nextDouble_iff` à la racine, extrait Chess.lean à la racine). Correspondance avec les noms
> actuels : `validation/c2/rename_map.json` ; vérification : `Validation_Claude_Code_RC1.1/C2/README.md`.

Date : 2026-12-04. Source : `Chesslib_Mechanics_RC1.1_COMPLETE.zip` (conservée
intacte ; copie de lecture extraite dans `import_RC1.1/`, non modifiée). Cible :
Lean 4.35.0 et la Mathlib du `lake-manifest.json` du projet (inchangés).
`lakefile.toml`, `lean-toolchain`, `lake-manifest.json` inchangés. Aucun commit.

## Correspondance des modules

| RC1.1 | Projet |
|---|---|
| `vendor/Chess.lean/Chess/Basic.lean` | `Chesslib/Vendor/Chess/Basic.lean` (+ `LICENSE`, `NOTICE.md`) |
| `Lean/<M>.lean` (8) | `Chesslib/Mechanics/<M>.lean`, entrée `Chesslib/Mechanics.lean` |
| `validation/<M>.lean` (bibliothèque, 14) | `Chesslib/Validation/<M>.lean`, entrée `Chesslib/MechanicsQualified.lean` |
| `validation/Quickstart`, `PublicAPITest`, `EnvironmentAxiomAudit` | copies portées dans `validation/` |
| `validation/AxiomCheck`, `TemporalTests`, `TerminalTests`, `PublicAPITest`, `Quickstart` | rejoués par la CLI `lean --json` (`validation/python_rc1.1/replay_rc11.py`, depuis C5 ; auparavant `ReplayStandaloneTests.lean`) |
| `validation/*OracleGenerated.lean` (4) | idem (auparavant `Replay{Controls,Oracles,Moves}.lean`, archivés dans `Validation_Claude_Code_RC1.1/C5_B4/`) |
| `Chesslib.lean` (démonstration) | remplacé par la racine important les deux entrées |

Fichiers classiques (sans `module`), espaces de noms `Chesslib.M00.*` inchangés.

## Modifications (aucun énoncé modifié)

1. Imports renommés (`Mechanics` → `Chesslib.Mechanics`, etc.).
2. Noms retirés/dépréciés : `Finset.card_insert_of_not_mem` → `card_insert_of_notMem` ;
   `List.Perm.eq_of_sorted` → `List.Perm.eq_of_pairwise` ; `if_pos`/`if_neg`/`if_false`/
   `if_true` → `ite_eq_left`/`ite_eq_right`/`ite_false`/`ite_true` (alias) ;
   `String.mk` → `String.ofList` (même valeur) dans `ranks`, `sqName`, `boardName`,
   `rightsName` et Chess.Basic.
3. Preuves adaptées (énoncés identiques) : `OracleBridgeCandidate.rights_orthodox`,
   `TransitionProofs.legalEffect_iff`, `RepetitionProofs.same960Bool_iff` (lemme privé
   `decide_iff_of_inst`, instance de décidabilité explicite) ;
   `ResidualProofs.candidates_nodup` (nouvelle forme de `List.nodup_append`) ;
   `DeadPositionProofs.king_escape` (`KingAt` ajouté à `simpa`).
4. `EnvironmentAxiomAudit` : `CollectAxioms.M` (API interne retirée) remplacé par
   `Lean.collectAxioms` ; liste des modules du portage.
5. Chess.Basic : voir `Chesslib/Vendor/Chess/NOTICE.md` (`List.get!` → `l[i]!`,
   `Array.mkArray` → `Array.replicate`, commandes d'affichage désactivées,
   preuve de `pos2_reachable` adaptée, énoncé inchangé).

## Conservation des énoncés et de l'API

- `validation/CompareSources.lean` (comparaison ligne à ligne, 23 paires) :
  79 lignes d'origine absentes du portage, toutes de l'un des types suivants :
  `import`, lignes de tactique des 5 preuves ci-dessus et des renommages `if_*`,
  corps des 4 fonctions de nommage (`String.mk`), corps de `Position.get`/`set`
  et commandes d'affichage de Chess.Basic, une ligne de docstring de
  `MechanicsQualified`. Aucune ligne d'énoncé (`theorem`/`def`/types) supprimée.
- API publique : le `PublicAPITest.lean` **d'origine** (17 `#check`, exemple
  `validRankSet.card = 960`, 4 `#print axioms`) et `Quickstart.lean` d'origine
  s'élaborent sans erreur ni avertissement contre le portage.
- Équivalence `List.get!` / `l[i]!` dans `Position.get` : **démontrée** le 2026-12-04
  (`Chesslib.M00.VendorPort.position_get_eq_legacy`, réserve B4), pour toute
  position et toute case.

## Vérifications exécutées (2026-12-04, résultats observés)

| Contrôle | Résultat |
|---|---|
| `lake build` | succès, 752 jobs, 0 erreur |
| `validation/EnvironmentAxiomAudit.lean` | `ENVIRONMENT_AUDIT_OK modules=24 declarations=1820 theorems=879 excluded_unsafe_partial=5` ; axiomes ⊆ {propext, Classical.choice, Quot.sound} |
| Contrôle négatif du mécanisme de rejeu | 1 erreur détectée sur une preuve fausse (attendu 1) |
| `AxiomCheck.lean` d'origine | 0 erreur, 251 audits, 0 axiome hors liste |
| `TemporalTests.lean` d'origine | 0 erreur, 0 avertissement |
| `TerminalTests.lean` d'origine | 0 erreur, 9 audits, 0 axiome hors liste |
| `PublicAPITest.lean` d'origine | 0 erreur, 4 audits conformes |
| `Quickstart.lean` d'origine | 0 erreur |

Comptages de l'audit non comparables à RC1.1 (environnement et constantes générées différents).

## Rejeu des six oracles

Méthode : Python n'est pas exécutable dans cet environnement (Lean Guard :
`python3` hors liste blanche, redirection de sortie et exécution en arrière-plan
refusées). Les fichiers générés d'origine sont élaborés tels quels (lignes
`import` neutralisées) dans un processus `lake env lean` ; leurs sorties sont
comparées en multiensemble aux sorties brutes de référence. Les valeurs attendues
proviennent des corpus figés calculés par python-chess 1.11.2 lors de RC1.1.

| Oracle (version) | Données | Résultat |
|---|---|---|
| Contrôles (v0.11) | `OracleGenerated.lean` / `oracle_lean_raw.txt` | 43/43 lignes identiques (42 positions + 960 rangées), 0 erreur |
| Transitions (v0.12) | `MoveOracleGenerated.lean` / `move_lean_raw.txt` | 198/198 lignes identiques (4 689 transitions), 0 erreur |
| Compteur (v0.13) | `HistoryCounterGenerated.lean` / `history_counter_raw.txt` | 13/13 traces identiques, 0 erreur |
| Répétitions (v0.14) | `repetition_corpus.json` / `repetition_raw.txt` | 18/18 traces, 133 positions, égales aux comptes attendus et aux lignes brutes, 0 divergence (`ReplayRepetition.lean` reconstruit les `Input` selon `lean_input` du script, les fichiers générés n'ayant pas été archivés) |
| Roque (v0.18) | `CastleOracleGenerated.lean` / `castle_raw.txt` | 742/742 lignes identiques (1 484 décisions), 0 erreur |
| Exemples terminaux (v0.17) | `terminal_examples_results.json` | 3/7 contrôlés via `chess-oracle` (python-chess + Stockfish 19) : `d5b6` mat en 1 ; `a7b7` et `a7a6` légaux ; `b7c5` mat en 1 ; positions finales sans coup légal. 4/7 (`is_insufficient_material`) **non exécutables** |

## Mise à jour 2026-12-04 (après retrait de Lean Guard)

Côté Python des oracles **rejoué de bout en bout** (réserve A3) : python-chess 1.11.2
régénère les six corpus, Lean 4.35.0 évalue les modules portés ; 25/25 fichiers de
référence identiques octet par octet (corpus, rapports, sorties brutes, `challenge/`),
y compris barrière de pions (2 304 états), témoin historique (423 demi-coups), mat
synthétique, rangée de transit et les 4 contrôles `is_insufficient_material`.
`sha256sum -c SHA256SUMS` : 179/179. Copies adaptées (une ligne `import` chacune) :
`validation/python_rc1.1/`. Détails : `Validation_Claude_Code_RC1.1/A3/README.md`.
`CLAUDE.md` du projet renseigné.

## Mise à jour 2026-12-04 : maintenabilité C1, C3, C4

Instances `Decidable` centralisées (`Chesslib/Mechanics/Decidable.lean`,
`Decidable960.lean`), `#print axioms`/`#eval` déplacés dans
`validation/LibraryAxiomReport.lean`, `maxHeartbeats 0` remplacé par une borne
mesurée, fichier vendu réduit à 184 lignes. Énoncés inchangés (empreintes
normalisées identiques). Détails et journaux :
`Validation_Claude_Code_RC1.1/C1_C3_C4/README.md`. Revalidation complète :
`bash validation/revalidate.sh "$PWD/<dossier>"`.

## Non vérifié / limites

- Provenance de python-chess non comparée à l'archive verrouillée `python-chess-1.11.2.zip` ; écart accepté par l'utilisateur le 2026-12-04 (« fais comme si »), non bloquant ;
  version 1.11.2 et RECORD vérifiés.
- Avertissements de linter : tous corrigés (preuves seulement) — arguments `simp`
  inutilisés (OracleMoves), `push_neg` → `push Not` et `intro` fusionnés, `skip`
  remplacés par `try` (ResidualProofs), `<;> omega` → `omega` séquentiel
  (DeadPositionProofs), `if_pos` → `ite_eq_left` et `<;> decide` inexécuté retiré
  (WallProofs). Aucun linter désactivé.
- Avertissement restant (hors linter) : suggestion « module system » pour les deux
  imports Mathlib de `FoundationsCandidate`. Sa suppression exigerait de convertir
  toute la bibliothèque au système de modules (décision structurante, non effectuée).

## Protocole de reproduction

```
lake build
bash validation/revalidate.sh "$PWD/<dossier>"   # chaîne complète (C5 : rejeux par CLI)
```
