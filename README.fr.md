# Chesslib

*[English version](README.md)*

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24920025.svg)](https://doi.org/10.5281/zenodo.24920025)

Formalisation Lean 4 des règles mécaniques des échecs (orthodoxe et Chess960),
d'après les Lois des échecs FIDE 2023 : géométrie, coups légaux, roque, prise en
passant, promotion, historiques, répétitions, compteur des 50/75 coups, fins
intrinsèques. Version `1.0.0-rc3` (Lean 4.35.0, Mathlib), successeur de Chesslib
Mechanics `1.0.0-rc1.1`.

**Statut : version candidate, non certifiée FIDE.** La fidélité aux Lois des échecs n'a
pas été revue par un tiers indépendant (réserve A2). Limites : section « Limites » du
[README anglais](README.md#limitations) et `CHANGELOG.md`.

**Vérifier soi-même :** [VERIFYING.fr.md](VERIFYING.fr.md) explique, pour des mathématiciens
et des joueurs d'échecs qui ne connaissent pas Lean, comment vérifier les preuves, comment
lire les définitions en regard des Lois et comment faire prouver la légalité de ses propres
parties.

## Compilation

```bash
lake exe cache get      # télécharge Mathlib précompilée
lake build Chesslib     # vérifie toutes les preuves
lake env lean validation/Quickstart.lean   # premiers calculs (#eval)
```

Validation complète : `bash validation/revalidate.sh "$PWD/<dossier>"` (groupes
`lean`, `tools` ou `all` en second argument ; `tools` exige python-chess 1.11.2 et
Stockfish 19).

## Utiliser Chesslib dans votre projet Lean

Déclarer Chesslib comme dépendance Lake, dans `lakefile.toml` :

```toml
[[require]]
name = "Chesslib"
git = "https://github.com/s-geffroy/chesslib"
rev = "v1.0.0-rc3"
```

Puis :

```bash
lake update Chesslib    # résout Chesslib et sa Mathlib
lake exe cache get      # Mathlib précompilée
lake build
```

Conditions :
- votre `lean-toolchain` doit être `leanprover/lean4:v4.35.0`, comme celui de Chesslib ;
- ne déclarez pas une autre révision de Mathlib : votre projet reçoit celle que fixe
  Chesslib.

Choix de l'import :
- `import Chesslib.Mechanics` : les relations FIDE seules (`Article3.LegalStep`,
  `Article5.Checkmate`, `Article9.GameHistory`, `Chess960.LegalStep960`, …) ;
- `import Chesslib.MechanicsQualified` : en plus, les adaptateurs exécutables et leurs
  preuves d'équivalence, la validation de parties (`GameCheck`, `FenCheck`, …) et les mats
  forcés.

Exemple : 1.e4 est un coup légal, énoncé sur la relation FIDE et prouvé par un calcul du
noyau.

```lean
import Chesslib.MechanicsQualified
open Chesslib Article3 OracleMoves TransitionProofs GameCheck

theorem e4_legal : LegalMove initialState (.ordinary (6,4) (4,4) none) := by
  rw [← startInput_state]
  exact (enumerate_orthodox startInput rfl _).mp (by decide +kernel)
```

Un projet complet se trouve dans [`examples/downstream/`](examples/downstream/). Il prouve
aussi une partie terminée par un mat et réutilise un théorème de la bibliothèque. Le
workflow CI `.github/workflows/downstream.yml` le compile à partir de zéro sur un tag de
version.

API publique : les déclarations testées par
[`validation/PublicAPITest.lean`](validation/PublicAPITest.lean), les relations de
`Chesslib.Mechanics` et les théorèmes de validation de parties (`GameCheck.game_*`,
`FenCheck.fen_*`). Les autres noms sont internes et peuvent changer avant `1.0.0`.

Documentation API : <https://s-geffroy.github.io/chesslib/>, générée par
[doc-gen4](https://github.com/leanprover/doc-gen4) depuis la branche `main` (configuration
dans `docbuild/`, workflow `.github/workflows/docs.yml`). Elle affiche les déclarations,
elle ne vérifie rien.

Si vous utilisez Chesslib, merci de la citer (voir [Citer](#citer)). Sa fidélité aux
Règles de la FIDE n'est pas certifiée.

## Utiliser Chesslib depuis d'autres langages

L'exécutable `chesslib` donne aux programmes écrits en Python, JavaScript ou tout autre
langage l'accès au générateur de coups et aux tests de fin de partie de la bibliothèque.
Il lit une FEN et répond en JSON.

```bash
lake build chesslib                       # produit .lake/build/bin/chesslib
chesslib legal  [--960] "<FEN>"           # tableau JSON des coups légaux
chesslib status [--960] "<FEN>"           # échec, mat, pat, coups légaux, …
chesslib play   [--960] "<FEN>" e2e4 ...  # joue les coups, puis comme status
```

Les coups s'écrivent `e2e4`, `e7e8q` (promotion), `O-O` et `O-O-O` (roque, y compris en
Chess960). Le roque UCI (`e1g1`) n'est pas accepté. Avec `--960`, les droits de roque se
lisent en Shredder-FEN ou X-FEN. En cas d'erreur, la sortie est `{"error": …}` avec le
code 1.

```python
import json, subprocess

def chesslib(*args):
    return json.loads(subprocess.run(["chesslib", *args], capture_output=True, text=True).stdout)

start = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
print(chesslib("play", start, "f2f3", "e7e5", "g2g4", "d8h4")["checkmate"])  # True
```

À quoi se fier : l'exécutable appelle les fonctions de la bibliothèque prouvées
équivalentes aux règles (`legalMoves`, `GameCheck.step`, `mateBool`, …), mais sa sortie
dépend du compilateur Lean et de son environnement d'exécution, pas du noyau. La lecture
FEN et la sortie JSON ne sont pas prouvées. `play` applique l'article 3 seulement : sans
historique de partie, il ne s'arrête ni sur une répétition, ni sur la règle des 75 coups,
ni sur une position morte. `deadInsufficientMaterial: true` implique (preuve à l'appui)
une position morte ; `false` ne signifie pas que la position n'est pas morte. Pour un
résultat vérifié par le noyau, utilisez les théorèmes Lean (voir [Valider formellement
une partie](#valider-formellement-une-partie)). L'exécutable est testé sur des sorties
figées et contre python-chess sur des parties aléatoires (contrôles 26 et 27).

## Valider formellement une partie

```bash
python3 -I -B validation/games/pgn2lean.py --name maPartie partie.pgn > MaPartie.lean
lake env lean MaPartie.lean
```

Le fichier produit contient des théorèmes vérifiés par le noyau Lean
(`Chesslib.Validation.GameCheck`) : partie légale depuis la position initiale,
et mat final le cas échéant. python-chess ne sert qu'à lire le PGN ; Lean revérifie
la traduction de chaque coup. Exemples : `validation/games/`.

Options : `--history` (historique complet au sens de l'article 9 : jamais de coup après
mat, pat, position morte, quintuple répétition ou 75 coups ; qualification de la fin) ;
en-tête PGN `[FEN "…"]` (partie depuis une position FEN) ; `--history --reach` (la
partie atteint la position FEN finale).

Chess960 : en-têtes PGN `[Variant "Chess960"]` et `[FEN "…"]` (mêmes options).

## Stockfish : lignes de mat et mat forcé

```bash
python3 -I -B validation/games/stockfish_mates.py --fen "<FEN>" --lines --forced 2 > Mat.lean
lake env lean Mat.lean
```

Stockfish propose ; Lean prouve la ligne de mat (légalité + mat) ou le mat forcé
(`ForcedMateIn`, toutes les défenses légales vérifiées). Une proposition fausse fait
échouer la preuve.

## Où sont les règles

| FIDE 2023 | Module |
|---|---|
| 2.1, 3.2–3.8 (cases, géométrie des pièces) | `Chesslib/Mechanics/Foundations.lean` |
| 1–3 (pièces, coups, roque, en passant, promotion, échec) | `Chesslib/Mechanics/Article3.lean` |
| 2.1–2.3 (échiquier, position initiale) | `Chesslib/Mechanics/Article2.lean` |
| 3.10.3 (positions cohérentes / atteignables) | `Chesslib/Mechanics/Reachability.lean` |
| 1.4–1.5, 5.1.1, 5.2.1–2 (mat, pat, position morte) | `Chesslib/Mechanics/Article5.lean` |
| 9.2, 9.3, 9.6 (répétitions, 50/75 coups) | `Chesslib/Mechanics/Article9.lean` |
| Directives II (Chess960) | `Chesslib/Mechanics/Chess960.lean` |

## Noms et correspondance avec RC1.1

Les déclarations sont dans l'espace `Chesslib.*` (par exemple `Chesslib.Article3.LegalStep`,
`Chesslib.Article5.Checkmate`, `Chesslib.Article9.GameHistory`) ; l'extrait vendu de
Chess.lean est dans `Chesslib.Vendor.Chess` ; les instances de décidabilité partagées
s'activent par `open Chesslib.Instances`.

Les noms de l'archive RC1.1 (`Chesslib.M00.*`, modules `*Candidate`,
`ArticleOneThreeAudit_v026`, …) ont été remplacés le 2026-12-06 (maintenabilité C2), sans
modification d'énoncé. La correspondance complète, ancien nom → nouveau nom, est dans
[`validation/c2/rename_map.json`](validation/c2/rename_map.json) ; la vérification est
décrite dans `Validation_Claude_Code_RC1.1/C2/README.md`.

## Citer

Le logiciel est archivé sur Zenodo :
[doi:10.5281/zenodo.24920025](https://doi.org/10.5281/zenodo.24920025) (toutes versions).
Version `1.0.0-rc3` : [doi:10.5281/zenodo.25088596](https://doi.org/10.5281/zenodo.25088596) ;
version `1.0.0-rc2` : [doi:10.5281/zenodo.24920026](https://doi.org/10.5281/zenodo.24920026).
Rapport technique décrivant la version `1.0.0-rc3` (en anglais) :
[doi:10.5281/zenodo.25089097](https://doi.org/10.5281/zenodo.25089097).
Métadonnées de citation : [`CITATION.cff`](CITATION.cff).

## Licence

- Code original : [Apache-2.0](LICENSE).
- Documentation originale (fichiers `.md`) : [CC BY 4.0](LICENSE-CC-BY-4.0.txt).
- Fichiers de tiers : leurs licences d'origine sont conservées (voir [NOTICE](NOTICE)),
  en particulier `Chesslib/Vendor/Chess/` (Chess.lean, Apache-2.0).
- python-chess (GPL-3.0-or-later) n'est pas inclus ; il sert uniquement d'oracle
  externe aux scripts de `validation/python_rc1.1/`.

Projet indépendant, non affilié à la FIDE.
