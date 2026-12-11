# Vérifier Chesslib soi-même

*[English version](VERIFYING.md)*

Ce guide s'adresse à un mathématicien, à un joueur d'échecs ou à tout lecteur curieux qui
ne veut pas croire Chesslib sur parole. Aucune connaissance de Lean n'est supposée.

Vérifier Chesslib, c'est répondre à deux questions différentes :

1. **Les preuves sont-elles correctes ?** Lean y répond mécaniquement. Chaque théorème est
   contrôlé par le *noyau* de Lean, un petit programme dont le seul rôle est de vérifier
   des preuves. Inutile de lire les preuves : il suffit de lancer le vérificateur et de
   s'assurer que rien n'a été sauté (partie 2).
2. **Les définitions disent-elles ce que disent les Lois de la FIDE ?** Lean **ne peut pas**
   y répondre. Si `Checkmate` était mal défini, Lean prouverait sans broncher des choses
   fausses à son sujet. C'est là qu'un lecteur humain est irremplaçable (partie 3). Aucune
   revue indépendante de cette question n'a encore abouti : c'est pourquoi Chesslib est une
   version candidate, *non certifiée conforme aux Lois de la FIDE*.

La partie 4 permet d'essayer soi-même : faire prouver la légalité d'une vraie partie, puis
la modifier et voir la preuve échouer.

Référence : [Lois des échecs de la FIDE, en vigueur au 1er janvier 2023](https://handbook.fide.com/chapter/E012023)
(texte anglais faisant foi).

---

## 1. Obtenir un environnement de travail

Trois possibilités, au choix.

### A. Sans rien installer : lire les résultats de la CI publique

Chaque envoi sur le dépôt est vérifié de zéro sur une machine GitHub vierge.

1. Ouvrir l'[onglet Actions](https://github.com/s-geffroy/chesslib/actions).
2. Ouvrir la dernière exécution de **Lean proofs** (ou **Oracles and tools**) sur `main`.
3. Descendre jusqu'à **Artifacts** et télécharger `revalidation-lean` (ou
   `revalidation-tools`). GitHub ne conserve ces fichiers qu'un temps limité ; les
   exécutions anciennes peuvent ne plus les avoir.
4. Les fichiers sont numérotés comme les contrôles de `validation/revalidate.sh`. Les plus
   utiles : `00_summary.txt`, `01_lake_build.txt` (compilation),
   `03_environment_axiom_audit.txt` (axiomes), `04_source_scan.txt` (mots interdits) et
   `22_games.txt` (parties d'exemple).

Cette option fait confiance aux machines de GitHub. Pour relancer les contrôles sous votre
propre compte : créez un *fork* du dépôt, ouvrez l'onglet **Actions** du fork, activez les
workflows, puis **Lean proofs** → **Run workflow**.

### B. Dans le navigateur : GitHub Codespaces

Le dépôt contient une configuration (`.devcontainer/`) qui prépare tout.

> **Pas encore testée.** Cette configuration n'a pas encore été essayée dans un vrai
> Codespace ; elle sera validée plus tard. D'ici là, préférez l'option A ou C, et signalez
> tout problème dans une *issue*.

1. Sur la [page du dépôt](https://github.com/s-geffroy/chesslib), cliquer sur **Code** →
   **Codespaces** → **Create codespace on main**. Il faut un compte GitHub ; Codespaces est
   gratuit dans la limite d'un quota mensuel (voir la documentation de GitHub pour les
   limites en vigueur).
2. Attendre la fin de la préparation. Elle installe Lean, télécharge la bibliothèque
   Mathlib précompilée (plusieurs Go), compile Chesslib et installe python-chess. Compter
   10 à 20 minutes la première fois.
3. On obtient VS Code dans le navigateur, avec un terminal en bas. Toutes les commandes
   ci-dessous se tapent dans ce terminal.

Les fichiers Lean ouverts dans cet éditeur sont vérifiés en direct : survoler un nom
affiche sa définition, et *Ctrl-clic* (*Cmd-clic* sur macOS) y mène.

### C. Sur votre ordinateur

Il faut `git`, environ 10 Go d'espace libre et une connexion internet.

1. Installer `elan`, le gestionnaire de versions de Lean, selon les
   [instructions officielles](https://lean-lang.org/install/). Le projet fixe sa version
   de Lean (4.35.0, dans le fichier `lean-toolchain`) ; `elan` la télécharge tout seul.
2. Puis :

   ```bash
   git clone https://github.com/s-geffroy/chesslib.git
   cd chesslib
   lake exe cache get      # télécharge Mathlib précompilée (plusieurs Go)
   lake build Chesslib     # compile et vérifie toutes les preuves de la bibliothèque
   ```

3. Facultatif, pour la partie 4 (vos propres parties) et les contrôles `tools` : Python 3
   et python-chess 1.11.2
   (`pip install --require-hashes -r validation/ci/requirements-tools.txt`).

Pour lire le code confortablement : VS Code avec l'extension `lean4`.

---

## 2. Vérifier que les preuves sont complètes

### 2.1 La compilation

```bash
lake build Chesslib
```

La dernière ligne doit annoncer que la compilation a réussi (`Build completed
successfully`), et la commande doit se terminer sans erreur. Lean a alors vérifié **toutes
les preuves de la bibliothèque**. Deux avertissements proposant d'ajouter `module` à
`Chesslib/Mechanics/Foundations.lean` sont attendus et sans conséquence : ils concernent la
façon d'importer les fichiers de Mathlib, pas les preuves.

### 2.2 Quels axiomes sont utilisés

Une preuve ne vaut que ce que valent les axiomes sur lesquels elle repose. Lean les affiche
avec `#print axioms`. Créez un fichier `Check.lean` à la racine du dépôt :

```lean
import Chesslib.MechanicsQualified

#print axioms Chesslib.Article2.initial_e2e4_legal
#print axioms Chesslib.TransitionProofs.enumerate_orthodox
#print axioms Chesslib.GameCheck.game_mate
```

et lancez `lake env lean Check.lean`. Chaque ligne affichée ne doit citer que certains de :

- `propext` (deux propositions équivalentes sont égales) ;
- `Classical.choice` (l'axiome du choix) ;
- `Quot.sound` (les quotients se comportent comme attendu).

Ce sont les trois axiomes standards de Lean, utilisés dans toute Mathlib. Si vous voyez
**`sorryAx`**, la preuve est incomplète ; tout autre nom d'axiome signale une hypothèse
supplémentaire.

Pour auditer toute la bibliothèque, et pas seulement quelques théorèmes :

```bash
lake env lean validation/EnvironmentAxiomAudit.lean
```

Le script parcourt chaque déclaration de chaque module de Chesslib. La dernière ligne doit
être
`ENVIRONMENT_AUDIT_OK modules=35 declarations=2120 theorems=1104 excluded_unsafe_partial=13`.
Les 13 constantes exclues sont des copies auxiliaires que Lean engendre automatiquement pour
exécuter des fonctions récursives en code compilé (par exemple
`Chesslib.GameCheck.play._unsafe_rec`) ; les fonctions elles-mêmes sont incluses dans
l'audit.

### 2.3 Aucun raccourci interdit dans les sources

```bash
lake env lean validation/SourceScan.lean
```

Ce script cherche dans toutes les sources `sorry`, `admit`, `native_decide`, `axiom`,
`unsafe`, `implemented_by` et autres échappatoires. Il affiche `SCAN files=77 hits=15`. Les
15 occurrences se trouvent toutes dans les deux scripts d'audit eux-mêmes
(`validation/SourceScan.lean` et `validation/EnvironmentAxiomAudit.lean`), qui doivent
contenir les mots interdits pour pouvoir les chercher. La sortie permet de le constater.

Vous pouvez aussi chercher vous-même, par exemple `grep -rn "sorry" Chesslib/`, qui ne
trouve rien.

### 2.4 Pourquoi les calculs sont dignes de confiance

Beaucoup de théorèmes, comme « cette partie est légale », sont prouvés par *calcul* : un
générateur de coups exécutable rejoue la partie. Chesslib ne demande pas de faire confiance
à ce générateur : il est prouvé équivalent aux définitions des règles.

- `Chesslib.TransitionProofs.legalMove_orthodox` : le générateur accepte un coup **si et
  seulement si** ce coup est légal au sens de `Chesslib.Article3.LegalMove` ;
- `Chesslib.TransitionProofs.enumerate_orthodox` : la liste des coups qu'il énumère contient
  **exactement** les coups légaux. Quand il ne trouve aucun coup légal, il n'y en a donc
  vraiment aucun.

Les calculs sont exécutés par le noyau lui-même (`decide +kernel`). Chesslib n'utilise
jamais `native_decide`, qui ferait confiance à du code compilé plutôt qu'au noyau.

### 2.5 La vérification complète (facultatif)

```bash
bash validation/revalidate.sh "$PWD/ma-verification" lean    # environ 30 minutes
```

Ce script exécute les 14 contrôles du groupe `lean` (le projet compte 24 contrôles
numérotés) : compilation, audit des axiomes, recherche de mots interdits, comparaison avec
les sources RC1.1, rejeu des tests RC1.1, empreintes des déclarations, toutes les parties
d'exemple, l'exemple de projet tiers et les sorties figées de l'exécutable `chesslib`. Il
se termine par `REVALIDATION_OK`, ou par `REVALIDATION_FAILED` avec un code de sortie non
nul. Le groupe `tools` (`… tools`) demande en plus python-chess 1.11.2 et Stockfish 19.

---

## 3. Vérifier que les définitions disent ce que disent les Lois

C'est la partie qu'aucune machine ne peut faire à votre place. On lit une définition, on lit
l'article des Lois, et on se demande : *disent-ils la même chose, dans tous les cas ?*

### 3.1 Le minimum de Lean pour lire les définitions

| Lean | Se lit |
|---|---|
| `def X : Prop := …` | « X est défini comme l'énoncé … » |
| `A ∧ B`, `A ∨ B`, `¬ A` | A et B ; A ou B (ou les deux) ; non A |
| `A → B`, `A ↔ B` | si A alors B ; A si et seulement si B |
| `∀ x, …`, `∃ x, …`, `∃! x, …` | pour tout x ; il existe un x ; il existe un unique x |
| `s ≠ t` | s est différent de t |
| `b s = none`, `b s = some p` | la case s est vide ; la case s porte la pièce p |
| `⟨.white, .king⟩` | la pièce « roi blanc » |
| `.natAbs` | valeur absolue |
| `inductive … where \| a … \| b …` | définition par cas : les seules façons d'obtenir l'objet sont les constructeurs énumérés |
| `structure State where …` | un enregistrement à champs nommés |
| `-- …`, `/-- … -/` | commentaires (le second documente la définition qui suit) |

**Cases.** Une case est une paire `(rangée, colonne)` de nombres de 0 à 7 :

- `colonne` 0 à 7 correspond aux colonnes **a** à **h** ;
- `rangée` 0 est la **8e** rangée (rangée de départ des Noirs) et `rangée` 7 la **1re**
  (rangée de départ des Blancs), comme un diagramme lu de haut en bas.

Ainsi e2 s'écrit `(6,4)`, e4 `(4,4)`, e1 `(7,4)` et h4 `(4,7)`. Les pions blancs avancent
vers la rangée 0, d'où `forward .white = -1`.

**États.** Un `State` (`Chesslib/Mechanics/Article3.lean`) enregistre l'échiquier, le camp
au trait, les droits de roque et le dernier double pas de pion (nécessaire pour la prise en
passant). Les droits de roque sont des *jetons historiques* : une fois perdus, ils ne
reviennent jamais, même si le roi et la tour regagnent leurs cases.

**Coups.** Un `Move` est un coup ordinaire d'une case vers une case (avec un choix de
promotion quand un pion atteint la dernière rangée), une prise en passant, ou un roque
(petit ou grand).

### 3.2 La définition centrale : `LegalStep`

```lean
def LegalStep (st : State) (m : Move) (next : State) : Prop :=
  UniqueKings st.board ∧ MaterialStep st m next.board ∧
  UniqueKings next.board ∧ Safe next.board st.turn ∧
  next.turn = other st.turn ∧
  (∀ c w, next.rights c w ↔ st.rights c w ∧ ¬ LeavesHome st m c w) ∧
  NextDouble st m next.previousDouble
```

Se lit : jouer `m` dans `st` mène légalement à `next` lorsque

1. il y a exactement un roi de chaque couleur, avant et après ;
2. les pièces se déplacent comme les règles de marche le permettent (`MaterialStep`) ;
3. après le coup, le roi du joueur n'est pas attaqué (`Safe`, articles 3.9 et 3.10) ;
4. le trait passe à l'adversaire ;
5. un droit de roque subsiste exactement s'il existait et que le coup ne l'a pas supprimé
   (`LeavesHome` : le roi ou la tour a bougé, ou une prise a eu lieu sur la case de cette
   tour) ;
6. le double pas enregistré est mis à jour (`NextDouble`).

Un coup est *légal* (`LegalMove`) quand un tel `next` existe.

### 3.3 Guide de lecture, article par article

Pour chaque ligne : ouvrir le fichier, trouver la définition (chercher son nom), la lire en
regard de l'article et se poser la question proposée. Les numéros d'articles renvoient aux
Lois FIDE 2023 et aux directives Chess960 (annexe « Guidelines II »).

**Échiquier et position initiale** — `Chesslib/Mechanics/Foundations.lean`, `Article2.lean`, `Article3.lean`

| Lois | Lean | Questions à se poser |
|---|---|---|
| 2.1, 2.4 | `Square`, `Article2.LightSquare`, `Article2.File`, `Article2.Rank` | h1 est-elle une case claire ? (`Article2.h1_light`) Y a-t-il 64 cases ? (`square_card`) |
| 2.2–2.3 | `Article3.backRankKind`, `Article3.initialMaterial`, `Article3.initialState` | Les 32 pièces sont-elles à leur place ? La dame sur sa couleur ? Trait aux Blancs, quatre droits de roque, pas de prise en passant ? |

**Marche et attaque des pièces** — `Foundations.lean`, `Article3.lean`

| Lois | Lean | Questions à se poser |
|---|---|---|
| 3.1 | `Available`, `EnemyNonKing`, `Relocate` | Une pièce peut-elle aller sur une case occupée par son propre camp ? Un roi peut-il être pris ? |
| 3.1.2–3.1.3, 3.9.1 | `Control`, `AttackedBy` | Une pièce clouée attaque-t-elle encore (`Article2.pinned_rook_controls`) ? Un pion attaque-t-il la case devant lui ? |
| 3.2–3.5 | `BishopGeometry`, `RookGeometry`, `Between`, `Clear`, `Control` | Un fou, une tour, une dame peuvent-ils sauter par-dessus une pièce ? |
| 3.6 | `KnightGeometry` | Le cavalier peut-il sauter ? (Il le doit.) |
| 3.7.1–3.7.2 | `PawnForward`, `NextDouble` | Deux cases seulement depuis la rangée de départ, et seulement si les deux cases sont vides ? |
| 3.7.3 | `OrdinaryShape` (branche du pion), `PawnControl` | Le pion prend-il seulement en diagonale vers l'avant, et ne se déplace-t-il jamais en diagonale sans prendre ? |
| 3.7.3.1–3.7.3.2 | `EpWitness`, `MaterialStep.enPassant` | Prise en passant seulement **immédiatement** après le double pas (`Article2.ep_without_double`) ? Quel pion disparaît ? |
| 3.7.3.3–3.7.3.5 | `Promotion`, `PromotionResult` | La promotion est-elle obligatoire (`Article2.promotion_required`), seulement en dame, tour, fou ou cavalier, de même couleur ? |
| 3.8.1 | `KingGeometry`, `Safe` | Le roi peut-il se mettre en échec ? |
| 3.8.2 | `MaterialStep.castle`, `kingHome`, `rookHome`, `kingTransit`, `kingTarget` | Cases entre roi et tour vides ? Roi ni en échec, ni traversant une case attaquée, ni arrivant en échec (`Article2.castle_attacked_transit_illegal`) ? |
| 3.8.2.1 | `LeavesHome`, `rights_monotone` | Le droit est-il perdu quand le roi ou cette tour bouge, ou quand cette tour est prise ? Peut-il revenir ? |
| 3.9, 3.10.1–3.10.2 | `LegalStep`, `LegalMove`, `Safe` | Un coup qui laisse son propre roi attaqué est-il illégal (`Article2.pinned_rook_illegal`, `Article2.ep_pinned_illegal`) ? |
| 3.10.3 | `Article3.Reachable`, `OrthodoxReachable`, `Chesslib/Mechanics/Reachability.lean` | Une « position légale » est une position atteignable depuis la position initiale par des coups légaux. |

**Fin de partie** — `Chesslib/Mechanics/Article5.lean`

| Lois | Lean | Questions à se poser |
|---|---|---|
| 1.4, 5.1.1 | `InCheck`, `NoLegalMove`, `Checkmate` | En échec et aucun coup légal ? |
| 5.2.1 | `Stalemate` | Pas en échec et aucun coup légal ? |
| 1.5, 5.2.2 | `MatePossible`, `DeadPosition` | « Aucun joueur ne peut mater par une suite quelconque de coups légaux » : est-ce exactement `DeadPosition` ? |

**Répétition et compteurs** — `Chesslib/Mechanics/Article9.lean`

| Lois | Lean | Questions à se poser |
|---|---|---|
| 9.2.3 | `RepetitionEquivalent`, `SameRights`, `SameEP` | « Même position » = mêmes pièces sur les mêmes cases, même trait, mêmes droits de roque, mêmes possibilités de prise en passant ? |
| 9.2.1–9.2.2 | `occurrences`, `Threefold`, `ProspectiveThreefold` | La position actuelle est-elle comptée ? |
| 9.3 | `Zeroing`, `nextQuiet`, `FiftyMoveGround`, `ProspectiveFifty` | Le compteur est-il remis à zéro exactement par les coups de pion et les prises (prise en passant comprise, roque non) ? 50 coups par joueur = 100 demi-coups ? |
| 9.6.1–9.6.2 | `Fivefold`, `SeventyFiveMoveGround`, `AutomaticDrawGround`, `mate_excludes_automatic_draw` | 75 coups = 150 demi-coups ? Le mat au dernier coup a-t-il la priorité ? |
| 5.1.1, 5.2, 9.6 | `MechanicalStop`, `GameHistory` | Un historique de partie s'arrête-t-il au mat, au pat, à la position morte, à la quintuple répétition et aux 75 coups, et nulle part ailleurs ? |

**Chess960** — `Chesslib/Mechanics/Chess960.lean` (Guidelines II)

| Directives | Lean | Questions à se poser |
|---|---|---|
| II.1–II.2 | `ValidBackRank`, `InitialPosition`, `Chess960Closure.validRankSet_card` | Roi entre les tours, fous sur des couleurs opposées ? Exactement 960 positions ? |
| II.3 | `Origin`, `castleMode`, `CastleBoard`, `PathsClear`, `KingPathSafe`, `CastleAllowed`, `CastleStep` | Après le roque, roi et tour sont-ils sur les mêmes cases qu'aux échecs orthodoxes ? Toutes les cases parcourues par le roi et la tour sont-elles vides (sauf les leurs) ? Quelles cases ne doivent pas être attaquées ? |
| — | `LegalStep960`, `CastleAudit.orthodox_castle_iff_960` | Sur la disposition orthodoxe, le roque Chess960 coïncide-t-il avec le roque orthodoxe ? (Celui-ci est prouvé.) |

### 3.4 Théorèmes de contrôle

Le module `Chesslib/Mechanics/Article2.lean` prouve de petits faits concrets, à lire comme
des cas de test des définitions, par exemple :

- `initial_e2e4_legal` : 1.e4 est légal depuis la position initiale ;
- `initial_matches_chesslean` : la position initiale coïncide case par case avec celle de
  la bibliothèque indépendante Chess.lean ;
- `pinned_rook_illegal` : une tour clouée ne peut pas quitter la ligne du clouage ;
- `ep_pinned_illegal` : une prise en passant qui découvre son propre roi est illégale ;
- `castle_attacked_transit_illegal` : roquer en traversant une case attaquée est illégal ;
- `promotion_required` : un pion ne peut pas rester pion sur la dernière rangée.

Ils ne prouvent pas que les définitions sont fidèles en général. Ils montrent qu'elles se
comportent comme attendu dans les situations testées.

### 3.5 Points qui demandent du jugement

Voici les choix de modélisation et les points ouverts de cette version. Ce sont les
endroits les plus utiles à examiner :

- **Position morte (5.2.2).** `DeadPosition` porte sur *toutes* les suites de coups légaux
  depuis un état, indépendamment de la manière dont cet état a été atteint. Des certificats
  vérifiés par la machine n'existent que pour certains cas (rois seuls, matériel
  insuffisant) ; il n'y a pas de procédure de décision générale.
- **Répétition (9.2.3).** `RepetitionEquivalent` compare les *droits* de roque (jetons
  historiques) et les prises en passant *réellement légales*. Que cela coïncide avec les Lois
  sur toute position atteignable n'est pas prouvé.
- **Roque Chess960.** Les cases traversées par le roi sont testées en retirant le roi et en
  laissant la tour du roque en place, et la case d'arrivée est testée sur l'échiquier
  final. Cette convention concorde avec python-chess sur 742 positions de test et avec le
  roque orthodoxe sur la disposition standard, mais elle n'a pas été déduite du texte des
  directives.
- **Périmètre.** L'article 4 (pièce touchée), les pendules, les réclamations, les
  propositions de nulle, l'abandon et l'arbitrage ne sont pas modélisés. Les positions
  utilisent des coordonnées bornées.

### 3.6 Signaler ce que vous trouvez

Si une définition semble contredire les Lois, ouvrez une *issue* sur
[GitHub](https://github.com/s-geffroy/chesslib/issues) en indiquant le numéro d'article, le
nom Lean et, si possible, une position concrète où ils divergent. Un contre-exemple concret
est la contribution la plus précieuse.

---

## 4. Essayer soi-même

### 4.1 Une partie célèbre, prouvée légale et terminée par un mat

```bash
lake env lean validation/games/Opera.lean
```

C'est la « partie de l'Opéra » de Morphy (Paris, 1858). Le fichier contient :

- les coups, sous la forme `.ordinary (rangée, colonne) (rangée, colonne) promotion` ou
  `.castle .long` ;
- `opera_names` : les coups retraduits en notation usuelle (`"e2e4"`, `"O-O-O"`, …), pour
  les comparer à la feuille de partie ;
- `opera_mate`, le théorème principal :

  ```lean
  theorem opera_mate : ∃ j, GameCheck.play startInput opera = some j ∧
      Reachable initialState j.state ∧ Checkmate j.state
  ```

  Se lit : rejouer les coups listés depuis la position initiale réussit, la position
  obtenue est atteignable par des coups légaux (`Reachable`), et c'est un mat
  (`Checkmate`). `play` applique les coups un par un, et `GameCheck.step_sound` prouve que
  chaque coup qu'il accepte est un `LegalStep`.

La sortie est la liste des axiomes utilisés, qui doit être celle des trois axiomes
standards.

### 4.2 Faire échouer la preuve

Créez un fichier `FoolsMate.lean` à la racine du dépôt :

```lean
import Chesslib.MechanicsQualified
open Chesslib Article3 Article5 GameCheck

-- 1. f3 e5 2. g4 Qh4#
def foolsMate : List Move :=
  [.ordinary (6,5) (5,5) none,   -- f2-f3
   .ordinary (1,4) (3,4) none,   -- e7-e5
   .ordinary (6,6) (4,6) none,   -- g2-g4
   .ordinary (0,3) (4,7) none]   -- Qd8-h4#

theorem foolsMate_is_mate :
    ∃ j, play startInput foolsMate = some j ∧
      Reachable initialState j.state ∧ Checkmate j.state :=
  game_mate foolsMate (by decide +kernel)

#print axioms foolsMate_is_mate
```

Lancez `lake env lean FoolsMate.lean`. La sortie est
`'foolsMate_is_mate' depends on axioms: [propext, Classical.choice, Quot.sound]`.

Changez maintenant le dernier coup :

- en `(0,3) (3,7)` (Dd8-h5 : légal, mais pas mat), ou
- en `(0,3) (5,7)` (Dd8-h3 : ce n'est même pas un coup de dame).

Relancez. Les deux fois, Lean signale une erreur sur `decide +kernel` :
`(kernel) application type mismatch … decide (Option.any mateBool (play startInput foolsMate) = true) = true`.
Cela signifie que le noyau a évalué l'affirmation « cette partie est légale et se termine
par un mat » et l'a trouvée **fausse**. La liste des axiomes contient alors `sorryAx` : le
théorème n'est pas prouvé.

Pour voir ce qui échoue, ajoutez ces lignes (de simples calculs, pas des preuves) :

```lean
#eval (play startInput foolsMate).isSome          -- tous les coups étaient-ils légaux ?
#eval (play startInput foolsMate).any mateBool    -- la position finale est-elle un mat ?
```

### 4.3 Poser une question directement

On peut énoncer un fait sur les règles et laisser le noyau le décider. Par exemple, depuis
la position initiale, le roi ne peut pas sauter de e1 à e3 :

```lean
example : ¬ LegalMove initialState (.ordinary (7,4) (5,4) none) :=
  startInput_state ▸ step_none rfl (by decide +kernel)
```

(À placer dans un fichier qui commence par les deux mêmes lignes que `FoolsMate.lean`.)
`validation/games/GameCheckNegative.lean` contient d'autres exemples de coups refusés et
d'affirmations fausses.

### 4.4 Votre propre partie

Avec python-chess installé (Codespaces s'en charge) :

```bash
python3 -I -B validation/games/pgn2lean.py --name maPartie partie.pgn > MaPartie.lean
lake env lean MaPartie.lean
```

python-chess ne fait que lire le fichier PGN. Lean revérifie chaque coup, et le théorème
`maPartie_names` engendré permet de comparer les coups avec votre feuille de partie. Avec
`--history`, la partie est aussi vérifiée selon les règles de l'article 9 (répétitions,
50/75 coups). Voir le [README](README.fr.md) pour les positions FEN et le Chess960.

---

## 5. Ce qu'établit une vérification réussie

Si la compilation réussit, que les axiomes sont les trois standards et que la recherche de
mots interdits est propre, alors :

- **c'est établi :** chaque théorème de Chesslib découle logiquement de ses définitions,
  comme l'a vérifié le noyau de Lean ; en particulier, les parties d'exemple sont légales
  *au sens de ces définitions* et se terminent comme annoncé ;
- **Lean ne l'établit pas :** que les définitions sont une lecture fidèle des Lois de la
  FIDE. C'est l'objet de la partie 3, et c'est encore ouvert pour cette version.

Vous faites encore confiance au noyau de Lean, à votre installation de Lean (téléchargée
par `elan` depuis les versions officielles de Lean) et à votre ordinateur.
