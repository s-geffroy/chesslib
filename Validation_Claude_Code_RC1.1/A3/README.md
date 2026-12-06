# A3 — Rejeu du côté Python des oracles RC1.1 (2026-12-04)

> **Note (2026-12-06, renommage C2).** Ce document décrit l'état antérieur au renommage :
> il cite les noms RC1.1 (`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`,
> `nextDouble_iff` à la racine, extrait Chess.lean à la racine). Correspondance avec les noms
> actuels : `validation/c2/rename_map.json` ; vérification : `Validation_Claude_Code_RC1.1/C2/README.md`.

Réserve A3 du rapport `../VALIDATION_CLAUDE_CODE_RC1.1.md`. Exécutée après le
retrait de Lean Guard (Python, `sha256sum` et redirections disponibles).
Journaux produits directement par redirection des commandes (pas de transcription).

## Méthode

- Scripts d'origine de l'archive exécutés **sans modification** quand ils
  n'engendrent pas de Lean : `terminal_examples.py`, `integrity.py`,
  `IntegrityTests.py`, `challenge/*.py`.
- Les 5 générateurs d'oracles qui produisent du Lean sont copiés dans
  `validation/python_rc1.1/`, avec **une seule ligne modifiée par fichier** :
  l'`import` Lean écrit dans le fichier généré (`OraclePrelude` →
  `Chesslib.Validation.OraclePrelude`, etc., noms des modules portés).
  Espaces de noms, graines (20261128, 20261202), paramètres et calculs inchangés.
- Exécution : `lake env python3 -I -B <script> --lean <lean 4.35.0> --out runs/<oracle>`,
  avec les paramètres de `offline.py validate` (moves : lots 8, 4 travailleurs ;
  castle_wall : lots 12, 3 travailleurs).
- Comparaison des corpus, rapports et sorties brutes **octet par octet** avec les
  fichiers de référence de l'archive (même critère que `compare_reference`
  dans `offline.py`) ; fichiers Lean générés comparés hors ligne 1 (`import`).

## Résultats

| Fichier | Contenu |
|---|---|
| `00_environment.txt` | Linux aarch64, Python 3.12.3, python-chess 1.11.2 (RECORD 16/16 OK), Lean 4.35.0 |
| `01_integrity.txt` | `sha256sum -c SHA256SUMS` 179/179 OK ; `verify_release` OK (aucun fichier en plus), avant et après les exécutions ; `IntegrityTests.py` 8/8 |
| `02_oracles.txt` | 6 oracles + 3 tests challenge : **25/25 fichiers de référence identiques**, 0 divergence, 0 erreur Lean (87 lots) |
| `03_negative_control.txt` | sortie Lean altérée : `oracle.py` et `oracle_moves.py` échouent (exit 1) et localisent l'altération |
| `runs/` | sorties complètes (corpus, Lean générés, lots, journaux) |

Couverture : contrôles (42 positions, 960 rangées), transitions (198 positions,
4 689 coups), compteur (13 traces, 273 demi-coups), répétitions (18 traces,
133 positions), roque (742 positions, 1 484 décisions), barrière de pions
(2 304 états, 12 480 transitions), exemples terminaux 7/7 dont les 4
`is_insufficient_material`, témoin historique (423 demi-coups), mat synthétique,
rangée de transit Chess960.

## Limites

- Provenance de python-chess : version 1.11.2 et intégrité interne (RECORD)
  vérifiées ; l'archive verrouillée `python-chess-1.11.2.zip`
  (sha256 `14c6df7b…`) n'est pas disponible ici, donc non comparée. Écart
  accepté par l'utilisateur le 2026-12-04 (« fais comme si ») : non bloquant,
  mais la comparaison reste non exécutée.
- Machine : Dev Container Linux aarch64, pas un bootstrap vierge depuis les
  13 archives verrouillées (G-REPRO de RC1.1 inchangée, hors périmètre A3).
- Les oracles comparent Chesslib à python-chess sur des corpus finis ; ils ne
  constituent ni une preuve ni une certification FIDE (A2 reste ouverte).
