# Validation indépendante — Chesslib Mechanics RC1.1, portage Lean 4.35.0

Date : 2026-12-04. Auteur : Claude Code (Opus 5.5), session Lean Workspace.
Cible validée : le code porté vers Lean 4.35.0 dans `projects/Chesslib`
(`Chesslib/`, `validation/`), comparé à l'archive historique
`Chesslib_Mechanics_RC1.1_COMPLETE.zip` (copie de lecture `import_RC1.1/`).
Journaux : `logs/` (transcriptions intégrales, voir `logs/README.md`).

**Verdict technique : portage CONFORME sur toutes les vérifications exécutées,
y compris le rejeu intégral du côté Python des oracles (A3, levée le 2026-12-04,
voir `A3/README.md`). Verdict de publication : pré-version privée oui ; publication
publique stable NON en l'état (revue FIDE indépendante ; licence décidée le 2026-12-05).**

## 1. Environnement

| Élément | Valeur observée |
|---|---|
| Machine | Dev Container Lean Workspace (Linux aarch64), pas un bootstrap vierge |
| Lake / Lean | `Lake version 5.0.0-src+eb6cafb (Lean version 4.35.0)` |
| Mathlib | révision `56a005855ea17e0b0958f73ec801ae140b0a1679` (`lake-manifest.json`, inchangé) |
| python-chess / Stockfish | commandes 1–13 : via `chess-oracle` (Stockfish 19) ; A3 : Python 3.12.3, python-chess 1.11.2 (RECORD 16/16 OK) |
| Lean Guard | actif pour les commandes 1–14 (`python3`, `sha256sum`, redirections, Share Memory bloqués) ; retiré par l'utilisateur avant A3 |

`lean-toolchain`, `lakefile.toml`, `lake-manifest.json` non modifiés ; aucun second
environnement Lean ; aucun `lake update` ; aucun commit.

## 2. Commandes exécutées et résultats

| # | Commande | Code | Résultat |
|---|---|---|---|
| 1 | `lake build Chesslib` | 0 | 752 jobs, 0 erreur, 0 avertissement de linter ; 2 avertissements « module system » (FoundationsCandidate) |
| 2 | `lake env lean <fichier>` ×26 (toute la bibliothèque) | 0 | réélaboration de toutes les preuves depuis les sources ; aucune erreur |
| 3 | `lake env lean validation/EnvironmentAxiomAudit.lean` | 0 | `ENVIRONMENT_AUDIT_OK modules=24 declarations=1820 theorems=879` ; axiomes ⊆ {propext, Classical.choice, Quot.sound} |
| 4 | `lake env lean validation/SourceScan.lean` | 0 | 34 fichiers ; 0 occurrence de `sorry`/`admit`/`native_decide`/`axiom`/`implemented_by`/`extern`/`unsafe` dans `Chesslib/` |
| 5 | `lake env lean validation/CompareSources.lean` | 0 | 23 paires ; 90 lignes d'origine modifiées, aucune ligne d'énoncé |
| 6 | `lake env lean validation/ReplayStandaloneTests.lean` | 0 | contrôle négatif détecté ; AxiomCheck (251 audits), TemporalTests, TerminalTests (9), PublicAPITest (4), Quickstart **d'origine** : 0 erreur |
| 7 | `lake env lean validation/ReplayControls.lean` | 0 | 43/43 lignes identiques |
| 8 | `lake env lean validation/ReplayMoves.lean` | 0 | 198/198 positions identiques (4 689 transitions) |
| 9 | `lake env lean validation/ReplayOracles.lean` | 0 | compteur 13/13, roque 742/742 identiques |
| 10 | `lake env lean validation/ReplayRepetition.lean` | 0 | 18 traces, 133 positions, 0 divergence |
| 11 | `lake env lean validation/Quickstart.lean` | 0 | 20 coups initiaux ; e2-e4 légal |
| 12 | `lake env lean validation/DifferentialChessOracle.lean` + `chess-oracle` ×7 | 0 | 7/7 ensembles de coups identiques (perft(1) : 48, 14, 6, 44 ; EP cloué ; pat ; EP noir) |
| 13 | `chess-oracle` ×5 (exemples terminaux) | 0 | mats `d5b6`, `b7c5` ; branche `a7b7` ; positions finales sans coup légal |
| 14 | `sha256sum Chesslib_Mechanics_RC1.1_COMPLETE.zip` (lancée par l'utilisateur, préfixe `!`) | 0 | `c43b7f1b45ac7ec3cb80910b3763b77f06b471b3480aee9be13b69626610769e` = empreinte de référence attendue |
| 15 | A3 : `sha256sum -c SHA256SUMS`, `integrity.py`, `IntegrityTests.py` | 0 | 179/179 empreintes ; arbre extrait = manifeste ; 8/8 tests négatifs |
| 16 | A3 : 6 oracles Python (5 générateurs à import Lean adapté + `terminal_examples.py` d'origine) contre Lean 4.35.0 | 0 | 22/22 corpus, rapports et sorties brutes **identiques octet par octet** aux références RC1.1 |
| 17 | A3 : `challenge/` (transit, mat synthétique, témoin 423 demi-coups), scripts d'origine | 0 | 3/3 identiques octet par octet |
| 18 | A3 : contrôle négatif (sortie Lean altérée) | 1 attendu | divergence détectée et localisée par `oracle.py` et `oracle_moves.py` |

Méthode des rejeux 6–10 : les fichiers d'origine de l'archive sont élaborés tels
quels (lignes `import` neutralisées) dans un processus `lake env lean`, sorties
comparées en multiensemble aux références brutes. Le contrôle négatif prouve que
le mécanisme signale une preuve fausse.

## 3. Points demandés

1. **Intégralité du portage** : 8 modules du noyau, 14 modules qualifiés, Chess.Basic,
   2 points d'entrée ; tous les tests autonomes d'origine rejoués. Non porté :
   scripts Python/shell (non exécutables ici).
2. **Définitions et énoncés** : identiques (`logs/04_compare_sources.txt`). Lignes
   changées : imports ; tactiques ; corps de `sqName`/`boardName`/`rightsName`/`ranks`
   (`String.mk` → `String.ofList`, même valeur) ; corps de `Position.get`/`set`
   (`get!` → `[i]!`) et affichages de Chess.Basic. API publique d'origine :
   `PublicAPITest.lean` d'origine élaboré sans erreur.
3. **Preuves** : toutes réélaborées (commande 2).
4. **Axiomes / sorry** : commandes 3, 4 et 6 ; aucun `sorryAx`, aucun axiome hors liste.
5. **Tests et oracles** : 6 oracles rejoués de bout en bout (python-chess 1.11.2
   régénérant les corpus, Lean 4.35.0 évaluant les modules portés) : corpus,
   rapports et sorties brutes identiques octet par octet aux références (A3) ;
   tests `challenge/` 3/3 identiques ; nouveau test différentiel 7/7.
6. **Régressions** : aucune observée. Équivalence `get!`/`[i]!` démontrée
   (B4 levée le 2026-12-04, `position_get_eq_legacy`).
   Comptages d'audit (1 820/879 contre 1 624/782 en RC1.1) non comparables :
   environnements et déclarations générées différents ; les 251 théorèmes de
   production sont retrouvés (AxiomCheck).

## 4. Distinction des résultats

- **Démontré (Lean, noyau)** : conservation des rois, droits, double pas, budget,
  `LocalDomain` (orthodoxe et Chess960) ; correction et complétude de
  l'énumération exécutable vis-à-vis de `LegalStep`/`LegalStep960` ; absence de
  doublons ; cardinalité 960 ; compteurs exécutables = compteurs abstraits ;
  certificats de position morte (rois seuls, fous de même couleur, cavalier seul,
  barrière de pions) ; exemples de mat, pat, clouage, prise en passant, roques.
- **Expérimental** : six oracles (corpus régénérés par python-chess 1.11.2 le
  2026-12-04, identiques à ceux de RC1.1) ; barrière de pions (2 304 états,
  12 480 transitions) ; 7 positions différentielles nouvelles ; 5 contrôles Stockfish.
- **Hypothèses de modélisation** : coordonnées bornées ; droits de roque comme
  jetons historiques ; position morte définie sur les trajectoires abstraites ;
  convention de transit Chess960 (roi retiré, tour conservée).
- **Réserves normatives** : fidélité FIDE 2023 non certifiée par un tiers (G-FIDE).

## 5. Anomalies et réserves, par criticité

**Critique** : aucune.

**Majeure (bloquant une publication stable)**
- ~~A1. Licence du code original non décidée (G-LICENCE)~~ : levée le 2026-12-05 par
  décision de l'utilisateur : code original Apache-2.0 (`LICENSE`), documentation
  originale CC BY 4.0 (`LICENSE-CC-BY-4.0.txt`), tiers dans `NOTICE`. python-chess
  (GPL-3.0-or-later) reste externe, non redistribué.
- A2. Revue normative FIDE indépendante absente (G-FIDE), notamment art. 5.2.2 :
  `MatePossible`/`DeadPosition` quantifient sur des trajectoires abstraites qui
  ignorent les nulles automatiques (9.6). `HistoricalContinuations` fournit la
  lecture alternative sans trancher.
- ~~A3. Côté Python des oracles non réexécuté.~~ **LEVÉE (2026-12-04)** :
  commandes 15–18, voir `A3/README.md`. Limites résiduelles : provenance de
  python-chess non comparée à l'archive verrouillée `python-chess-1.11.2.zip` ; écart accepté par l'utilisateur le 2026-12-04 (« fais comme si »), non bloquant ; pas de bootstrap vierge depuis les 13 archives
  (G-REPRO RC1.1).

**Mineure**
- B1. Convention de transit Chess960 : validée par oracle et par équivalence aux
  origines orthodoxes (`orthodox_castle_iff_960`), non dérivée du texte. Analyse :
  une attaque traversant la case d'origine du roi exige d'attaquer cette case,
  donc un échec qui interdit déjà le roque ; aucune divergence attendue.
- B2. Seuils 150 demi-coups / 5 occurrences : bornes démontrées, aucun témoin
  d'historique les atteignant (documenté depuis v0.9).
- B3. `PromotionBudget` et `LocalDomain` : conditions nécessaires seulement (documenté).
- ~~B4. Équivalence `get!`/`[i]!` dans Chess.Basic non démontrée.~~ **LEVÉE
  (2026-12-04)** : `Chesslib.M00.VendorPort.position_get_eq_legacy` (axiome propext
  seul), voir `C5_B4/README.md`.
- B5. Avertissement « module system » sur les imports Mathlib (bibliothèque non modulaire).

**Maintenabilité**
- ~~C1. Instances `Decidable` locales dupliquées dans ≥ 6 modules.~~ **TRAITÉE
  (2026-12-04)**, voir `C1_C3_C4/README.md`. Correction : l'affirmation initiale
  « cause de 3 des 5 preuves cassées au portage » était inexacte ; ces preuves
  échouent toujours dans leur forme d'origine après centralisation (comportement
  de `simp` en Lean 4.35.0, instances propres à `OracleMoves`).
- ~~C2. Noms historiques (`*Candidate`, `_v026`, `M00`), espace `ResidualProofs`
  partagé par deux fichiers, `nextDouble_iff` à la racine.~~ **TRAITÉE (2026-12-06)** :
  renommage complet par script (table `validation/c2/rename_map.json`), extrait
  Chess.lean placé dans `Chesslib.Vendor.Chess` ; 1331/1331 empreintes identiques au
  renommage près (42 à des littéraux près) ; revalidation 21/21. Voir `C2/README.md`.
  Les noms cités ailleurs dans ce rapport sont ceux d'avant C2.
- ~~C3. `#print axioms`/`#eval` dans les modules de bibliothèque ; `maxHeartbeats 0`.~~
  **TRAITÉE (2026-12-04)** : commandes déplacées dans `validation/LibraryAxiomReport.lean`,
  budget fini mesuré (400 000). Les `decide` massifs (~8 s) sont conservés.
- ~~C4. Chess.Basic entièrement vendu.~~ **TRAITÉE (2026-12-04)** : extrait réduit
  (929 → 184 lignes) aux déclarations utilisées, recopiées à l'identique.
- ~~C5. Rejeux reposant sur `IO.processCommands` (API interne Lean).~~ **TRAITÉE
  (2026-12-04)** : rejeu par la CLI publique `lean --json`
  (`validation/python_rc1.1/replay_rc11.py`), voir `C5_B4/README.md`.

## 6. Corrections recommandées

1. ~~Décider la licence du code original~~ : fait (A1) ; notices Apache-2.0 de Chess.lean conservées.
2. Revue normative externe ciblée (5.2.2/9.6, transit Chess960, 9.2.3).
3. ~~Rejouer les scripts Python RC1.1~~ : fait (A3). Les copies adaptées sont dans
   `validation/python_rc1.1/`.
4. ~~Centraliser les instances `Decidable` ; déplacer `#print axioms`/`#eval`~~ : fait (C1, C3).
5. ~~Réduire le fichier vendu~~ : fait (C4). Revalidation complète après C1/C3/C4 :
   21/21 étapes OK, empreintes normalisées des énoncés identiques (`C1_C3_C4/`).
6. ~~Prouver `Position.get` = ancienne sémantique~~ : fait (B4).
7. Ajout (2026-12-05, demande utilisateur) : validation formelle de parties
   `GameCheck`, voir `GameCheck/README.md` ; revalidation complète OK, 0 type modifié.
8. Extensions (2026-12-05, demande utilisateur) : pat, article 9 / `GameHistory`, parties
   longues, FEN, Chess960, chaîne Stockfish et mat forcé (extension de périmètre), voir
   `GameCheck_extensions/README.md` ; revalidations OK, empreintes 0 différence.
9. ~~Noms historiques (C2)~~ : fait le 2026-12-06 (décision utilisateur, avant publication),
   voir `C2/README.md` ; commit de référence `31fe5bc` avant renommage.

## 7. Verdict

Le portage Lean 4.35.0 préserve les énoncés, compile intégralement, n'utilise que
les trois axiomes standard et reproduit à l'identique tous les oracles exécutables
ici ; un test différentiel nouveau ne révèle aucune divergence. La bibliothèque
peut être diffusée comme **pré-version technique privée**. Une **publication
publique stable** reste prématurée tant que A2 n'est pas levée (A1 et A3 levées). Aucune
conclusion antérieure n'a été reprise sans réexécution, à l'exception des valeurs
attendues figées par python-chess en RC1.1, utilisées comme références.

## 8. Reproduction

```
lake build Chesslib
lake env lean validation/EnvironmentAxiomAudit.lean
lake env lean validation/SourceScan.lean
lake env lean validation/CompareSources.lean
lake env python3 -I -B validation/python_rc1.1/replay_rc11.py --lean "$(lean --print-prefix)/bin/lean" --out <dossier>
#   (remplace depuis C5 ReplayStandaloneTests/ReplayControls/ReplayOracles/ReplayMoves.lean,
#    utilisés pour les commandes 6–9 ci-dessus et archivés dans C5_B4/)
lake env lean validation/ReplayRepetition.lean
lake env lean validation/DifferentialChessOracle.lean
chess-oracle --fen '<FEN>' --depth 1     # pour chaque FEN de DifferentialChessOracle.lean
# A3 (voir A3/README.md) :
(cd import_RC1.1/Chesslib_Mechanics_Challenge_RC1 && sha256sum -c SHA256SUMS)
LEAN=$(lean --print-prefix)/bin/lean
lake env python3 -I -B validation/python_rc1.1/oracle.py --lean $LEAN --out <dossier>/controls
#   idem oracle_history.py, oracle_repetition.py, oracle_moves.py, oracle_castle_wall.py
#   puis cmp de chaque sortie avec import_RC1.1/.../validation/<fichier>
# Chaîne complète automatisée (depuis C1/C3/C4) :
bash validation/revalidate.sh "$PWD/<dossier>"
```

Dépôt : résultats dans `projects/Chesslib/Validation_Claude_Code_RC1.1/`, copiés dans
`share-memory/01_RECHERCHE_SCIENCES/Recherche_echiqueenne_formelle/Chesslib/Mechanics/RC1/Validation_Claude_Code_RC1.1/`
(nouveau sous-dossier ; aucune version historique écrasée).
