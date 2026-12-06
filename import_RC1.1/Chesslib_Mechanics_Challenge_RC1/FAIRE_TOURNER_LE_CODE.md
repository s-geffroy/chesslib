# Chesslib Mechanics RC1.1 — faire tourner le code dans Lean

## 0. Ce que tu vas exécuter

Chesslib Mechanics est une **bibliothèque Lean 4**, pas une application graphique ni un moteur d'analyse. `import Mechanics` expose les relations mathématiques ; `import MechanicsQualified` expose aussi les adaptateurs calculables, les preuves et les certificats. Les commandes `#eval` calculent ; `#check` affiche un type ; `#print axioms` indique les dépendances logiques. La compilation vérifie les preuves ; elle ne certifie pas à elle seule une interprétation du texte FIDE.

Version candidate `1.0.0-rc1.1` ; ne pas mettre à jour Lean ou Mathlib à l'aveugle. Le dossier `validation/` contient les tests historiques et les tests actifs. Le noyau est inchangé par rapport à RC1. Pour une qualification formelle, utiliser une copie intacte du ZIP, son empreinte extérieure et `SHA256SUMS`. Pour modifier ou expérimenter, faire une copie de travail distincte.

## 1. Choisir la voie adaptée à ta machine

| Voie | Usage | Niveau de qualification |
|---|---|---|
| Linux x86-64, hors ligne | Reproduire exactement les tests de référence à partir des 13 archives verrouillées | Parcours de référence, RC1 originale intégralement éprouvée ; voir bordereau de RC1.1 |
| Mac M4 ARM64, Lean installé via elan | Lire, compiler, démontrer et exécuter les exemples avec Lean natif | Voie recommandée pour le développement quotidien ; build Git natif non testé sur ce matériel |
| Windows x86-64 + WSL2 | Qualification Linux sur une machine Windows | Non testé sur WSL2 |

Le binaire fourni `lean-4.15.0-linux.tar.zst` ne peut pas être exécuté nativement sous macOS ARM64. Ne pas remplacer un binaire Linux dans le lot verrouillé par une archive macOS en espérant faire passer les empreintes. Pour la qualification de référence depuis un Mac M4, utiliser un environnement Linux x86-64 accessible (machine distante ou VM émulation x86-64 compatible) ; une VM ARM64 seule n'est pas suffisante. Prévoir 16 à 32 Gio RAM et 20 Gio disque à titre indicatif, non minima certifiés. Le build Linux original a été effectué avec 3 threads et Python 3.13.5 ; le module Chess960 est particulièrement coûteux.

## 2. Sur ton Mac M4 (ou autre machine avec Lean et accès Git)

### 2.1 Vérifier l'installation existante, sans la modifier inutilement

Dans le Terminal :

```sh
uname -sm
command -v elan
elan --version
elan toolchain list
command -v lake
```

Si elan ou VS Code manque, suivre https://lean-lang.org/install/ et https://lean-lang.org/install/manual/. Installer l'extension officielle `leanprover.lean4`. L'extension permet d'installer Lean via elan. Sous macOS, Git peut nécessiter les outils en ligne de commande Xcode (`xcode-select --install` si nécessaire). Ne pas installer une version Homebrew de Lean à la place du toolchain épinglé sans justification.

### 2.2 Préparer un dossier local

Télécharger le ZIP RC1.1 depuis le dossier Drive du challenge. Ne pas compiler directement dans un dossier Drive synchronisé. Décompresser dans un répertoire local, par exemple `~/dev/chesslib/`. Vérifier le fichier extérieur `SHA256` livré avec le ZIP, puis :

```sh
cd ~/dev/chesslib/Chesslib_Mechanics_Challenge_RC1
shasum -a 256 -c SHA256SUMS       # macOS
cat lean-toolchain               # leanprover/lean4:v4.15.0
elan toolchain install leanprover/lean4:v4.15.0
lean --version
lake --version
```

Sous Linux, remplacer `shasum -a 256 -c` par `sha256sum -c`. La version de Lean attendue est exactement 4.15.0, commit `11651562caae`, Lake 5.0.0-1165156. Le fichier `lean-toolchain` sélectionne la version locale sans changer le défaut de tous les projets. Si une commande passe par un autre Lean, vérifier `which lean`, `which lake`, `elan show` ; ne pas poursuivre avec une version différente.

### 2.3 Compiler le workspace Git normal (accès Internet requis)

La configuration racine contient la révision exacte de Mathlib et le fournisseur local `vendor/Chess.lean`. Conserver `lake-manifest.json` : il verrouille aussi huit dépendances indirectes. Lancer :

```sh
lake --no-cache build
lake env lean validation/PublicAPITest.lean
lake env lean validation/EnvironmentAxiomAudit.lean
lake env lean validation/Quickstart.lean
```

Le premier build peut télécharger les sources et construire Mathlib. ProofWidgets peut demander sa release GitHub ou, selon la configuration et la plateforme, Node/npm. En cas d'échec, conserver le journal ; ne pas supprimer le manifeste, exécuter `lake update`, modifier la version de Mathlib ou désactiver les erreurs. La variante hors ligne de la section 3 évite le build npm grâce aux ressources JS verrouillées. Le parcours Git en ligne ci-dessus n'a pas été exécuté dans notre environnement isolé ; c'est une procédure à qualifier, pas une promesse de compatibilité Mac. La version native du binaire doit réellement être disponible via elan sur ta machine. Si la récupération du toolchain échoue, utiliser la voie Linux de référence et documenter le message exact.

### 2.4 Premier calcul et première preuve

Le fichier `validation/Quickstart.lean` est fourni. Il a été testé sous Linux sur le workspace Lake : affiche 20, la liste des 20 coups initiaux et `true` pour e2-e4. Pour lire et modifier : ouvrir le dossier contenant `lakefile.lean` dans VS Code (`code .` si commande installée, sinon Fichier > Ouvrir un dossier). Ouvrir `validation/Quickstart.lean`. Dans l'InfoView, placer le curseur sur `#eval` ou `#check`. Créer tes propres fichiers dans une copie de développement, par exemple :

```lean
import MechanicsQualified

open Chesslib.M00 Article3 OracleMoves TransitionProofs CastleAudit

def start : Input :=
  ⟨initialMaterial, .white, (fun _ _ => true), none,
    (fun _ => orthodoxOrigin), false⟩

#eval (legalMoves start).length
#eval (legalMoves start).map moveName
#eval (legalEffect start (.ordinary (6,4) (4,4) none)).isSome

#check enumerate_orthodox
#check Chesslib.M00.ResidualProofs.validRankSet_card
example : Chesslib.M00.ResidualProofs.validRankSet.card = 960 :=
  Chesslib.M00.ResidualProofs.validRankSet_card
```

Enregistrer dans `Essai.lean` et lancer `lake env lean Essai.lean` depuis la racine. Coordonnées : `(0,0)=a8`, `(7,7)=h1`, `(6,4)=e2`. Les résultats de `#eval` sont calculés ; le dernier `example` est une preuve vérifiée par le noyau. `Input` n'est pas une preuve de rétroaccessibilité : utiliser `LocalDomain`/`Reachable` pour les propriétés qui l'exigent.

## 3. Reproduire la qualification de référence Linux x86-64 hors ligne

### 3.1 Prérequis

Debian 13, Bash, GNU tar avec zstd, zstd, coreutils, grep, findutils, Python >= 3.11 (3.13.5 testé). Sur Debian/Ubuntu :

```sh
sudo apt update
sudo apt install python3 bash tar zstd coreutils grep findutils
```

À faire avant de se placer hors ligne. Aucun npm, Git, ni réseau requis pour cette voie après acquisition des archives. Ne pas exécuter en root. Les archives sont des entrées de confiance ; contrôler leurs empreintes depuis un bordereau obtenu indépendamment.

Conserver les **13 fichiers exacts** de `validation/environment-lock.json`, dont `mathlib4-4.15.0 (1).zip`, `ProofWidgets4.tar.gz`, `Chess.lean-main.zip`, `lean-4.15.0-linux.tar.zst` et `python-chess-1.11.2.zip`. Les autres noms et SHA-256 sont dans ce JSON. Ne pas renommer ou remplacer les archives. Le code Python suivant affiche l'inventaire :

```sh
python3 - <<'PY'
import json
from pathlib import Path
for x in json.loads(Path('validation/environment-lock.json').read_text())['archives']:
    print(x['sha256'], x['filename'])
PY
```

### 3.2 Qualification en une commande

Extraire le ZIP intact dans un dossier local neuf. Garder les archives tierces dans `~/chesslib-archives`, et le dossier de qualification **en dehors** de l'arbre de la release. Il ne doit pas déjà exister. Exemple :

```sh
cd ~/dev/chesslib/Chesslib_Mechanics_Challenge_RC1
sha256sum -c SHA256SUMS
LEAN_NUM_THREADS=3 bash qualify.sh "$HOME/chesslib-archives" "$HOME/chesslib-qualification-rc1.1"
```

Le script vérifie les fichiers exacts, bootstrappe, prépare le workspace local Lake, compile et vérifie les preuves, compare les résultats **et les corpus** aux références puis rejoue les contrôles complémentaires. Il annonce `QUALIFICATION TECHNIQUE OK` seulement en fin de chaîne. Les reçus SHA-256 détectent une modification des sources/configurations entre étapes, pas une attaque sur la machine entière. Si tu veux seulement préparer le runtime, ajouter `--prepare-only` ; ce mode ne qualifie pas la compilation.

### 3.3 Utiliser Lean dans le workspace hors ligne

```sh
cd "$HOME/chesslib-qualification-rc1.1/lake-workspace"
LAKE="$HOME/chesslib-qualification-rc1.1/runtime/lean-4.15.0-linux/bin/lake"
"$LAKE" --no-cache env lean validation/Quickstart.lean
"$LAKE" --no-cache env lean validation/EnvironmentAxiomAudit.lean
```

Ouvrir **ce workspace** dans VS Code sur Linux (ou VS Code Remote dans la VM/WSL) avec le toolchain 4.15.0 correspondant. Si VS Code nécessite elan : `elan toolchain link chesslib-rc1.1 "$HOME/chesslib-qualification-rc1.1/runtime/lean-4.15.0-linux"`, puis, uniquement dans une copie de développement, sélectionner ce toolchain local dans l'éditeur ; ne pas modifier la copie de qualification. Le CLI absolu reste la référence. Ne pas exécuter `lake update` dans le workspace hors ligne.

### 3.4 Interruption et journaux

Garder les journaux `environment.txt`, `bootstrap.log`, `prepare.log`, `build.log`, `public-api.log`, `validate.log`, `status.txt`. Les résultats bruts sont sous `runtime/results`. Une nouvelle qualification doit avoir un dossier neuf. La reprise d'un build interrompu est possible manuellement, mais n'est pas un rebuild vierge ; consulter `ENVIRONNEMENT.md` pour les commandes, ne pas recycler un répertoire `results` ancien. Ne pas effacer de preuves de test. Pour revenir au test officiel, refaire `qualify.sh` dans un autre dossier.

## 4. Acceptation

- Version exacte Lean/Lake et intégrité des 13 archives et du manifeste.
- Build code 0, audit automatique sans axiome logique non autorisé (liste : propext, Classical.choice, Quot.sound), tests Lean et `Quickstart` réussis.
- Résultats des six oracles historiques et des cinq corpus figés identiques, trois contrôles complémentaires conformes ; tests négatifs d'intégrité passés.
- Conserver les journaux et l'empreinte du ZIP. Retourner les résultats dans le dossier du projet ; cela permet de qualifier ta machine sans prétendre une certification FIDE externe.

## Sources utiles

- Installation : https://lean-lang.org/install/ ; https://lean-lang.org/install/manual/
- Elan : https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Managing-Toolchains-with-Elan/
- Lake : https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/
- Versions exactes : `lean-toolchain`, `lake-manifest.json`, `validation/environment-lock.json` (les docs en ligne peuvent viser une version plus récente).
