> **Complément RC1.1 :** voir `FAIRE_TOURNER_LE_CODE.md` (procédure actuelle), `CHALLENGE_RC1.md` et `RELEASE_NOTES.md`. Les instructions historiques ci-dessous peuvent différer ; privilégier le nouveau guide.

# Environnement de travail RC1 — lire DEMARRAGE_RC1.md en priorité

Les versions verrouillées ne changent pas. `qualify.sh` est la procédure de reconstruction standard en une commande. Les sections suivantes retracent les essais successifs ; ne pas confondre les anciennes réserves historiques avec les résultats de la RC1.

# Environnement reproductible — inventaire provisoire v0.11

## Environnement observé

- Debian GNU/Linux 13 (trixie), x86-64.
- Lean 4.15.0, commit 11651562caae, distribution Linux x86-64 ; Lake 5.0.0-1165156.
- Python 3.13.5 ; python-chess 1.11.2 depuis les sources ZIP, sans installation de dépendances Python supplémentaires pour l'oracle utilisé.
- Mathlib 4.15.0 et huit dépendances Git verrouillées : voir `validation/environment-lock.json` pour les révisions, URLs, archives originales et SHA-256.
- ProofWidgets4 v0.0.48 : archive binaire utilisée pour ses fichiers JavaScript précompilés.
- Chess.lean : copie exacte des sources amont dans `vendor/Chess.lean`, révision dans le lock et `UPSTREAM.md`.

La distribution Lean extraite occupe environ 1,3 Gio et le répertoire des `.olean` ciblés environ 302 Mio dans l'environnement d'essai. Ces chiffres ne sont pas des besoins minimum. Pour une installation locale, prévoir à titre indicatif 16 Gio de RAM et 20 Gio d'espace libre ; ces seuils ne sont pas des exigences mesurées. Sous Windows, WSL2 Linux x86-64 est recommandé pour reproduire les commandes Bash. WSL2 n'a pas encore été testé ici.

## Rejeu de la validation indépendante (testé)

Une fois les modules Mechanics et leurs dépendances compilés, utiliser les chemins locaux appropriés :

```bash
export LEAN=/chemin/lean-4.15.0-linux/bin/lean
export LEAN_PATH=/chemin/olean-mechanics:/chemin/olean-dependances:/chemin/olean-chess
export PYTHONPATH=/chemin/python-chess-1.11.2
bash validation/replay_oracle.sh /chemin/resultats
```

`LEAN_PATH` contient des répertoires, non les fichiers `.olean`. `PYTHONPATH` contient le répertoire parent du paquet `chess`. Le script compile OraclePrelude, génère les entrées à partir de python-chess puis exécute Lean, enregistre les données, la sortie brute et le rapport. Il échoue si une divergence est détectée. Rejoué deux fois avec Python 3.13.5 et Lean 4.15.0 ; les JSON de corpus et résultats sont identiques (`cmp`). Référence : `validation/oracle_results.json` et `validation/oracle_corpus.json`.

## Ce qui reste à livrer avant 1.0

Les scripts historiques de compilation conservent des chemins absolus de la machine de travail et ne constituent pas une installation portable. Le graphe ciblé a été compilé directement par Lean, pas par un `lake build` standard qualifié. Le lock décrit les archives effectivement fournies ; leurs empreintes ne sont pas des signatures éditeur. Aucun cache compilé, binaire Lean ou code python-chess n'est inclus dans cette archive. Il reste à fournir un script de bootstrap à partir de zéro, une procédure en ligne et hors ligne, un build Lake validé, l'audit automatisé des axiomes et les tests complets, puis à essayer la reconstruction dans un répertoire neuf. Les instructions définitives seront livrées avec la version qualifiée, pas présentées comme déjà validées.

## v0.12 — Rejeu des transitions (testé)

Les mêmes variables LEAN, LEAN_PATH et PYTHONPATH sont nécessaires. Exécuter :

```bash
WORKERS=5 BATCH_SIZE=8 bash validation/replay_moves.sh ./resultats-moves
```

Par défaut le script utilise quatre travailleurs et huit positions par lot ; le rejeu testé utilise cinq travailleurs. Aucun chemin absolu n'est inscrit dans ce script. Pour valider les lemmes de l'adaptateur, ajouter le répertoire des résultats à LEAN_PATH puis exécuter `"$LEAN" validation/OracleMoveProofs.lean`. Le rejeu suppose la compilation préalable des dépendances et du noyau Mechanics. La porte G-REPRO reste ouverte : aucun bootstrap neuf complet ni build Lake standard n'est encore validé.

## v0.13 — reconstruction depuis les archives d'origine

Prérequis de la procédure hors ligne : Linux x86-64, Python >= 3.11 (testé 3.13 dans la session précédente ; version réellement utilisée dans le journal courant), bash, tar avec support zstd, zstd, sha256sum. Aucun dépôt Git ni accès Internet requis. Installer ces outils système avant de passer hors ligne. Les noms et les empreintes exactes des 13 archives figurent dans `validation/environment-lock.json`. Les fichiers ZIP doivent rester intacts ; le bootstrap refuse une archive non conforme. Le dossier de travail doit être neuf et séparé des sources Mechanics. Ne pas modifier le projet ou les dépendances pendant une reconstruction. Un dossier de travail généré est lié au chemin du projet et à son manifeste, donc non portable tel quel.

```bash
bash bootstrap.sh --archives /chemin/archives --work ./runtime
bash build.sh --work ./runtime --jobs 3
bash validate.sh --work ./runtime
```

La compilation ciblée par `lean` a été réalisée dans un répertoire neuf (553 modules, puis OracleHistoryCounter compilé séparément, soit 554 modules). Le module Chess960 a été compilé isolément avec `lean -j 3` après une interruption imposée par la durée maximale de l'outil ; le reste de la chaîne a été repris via le script. Le script final utilise ce réglage pour Chess960. Le mode `--seconds 12` permet des lots interrompus proprement entre modules : code 2 = incomplet, 1 = échec, 0 = complet. Une tâche déjà lancée peut durer au-delà de cette limite indicative. Relancer la même commande de build après une interruption ; les reçus locaux permettent la reprise. La validation refuse un graphe incomplet. Les anciens journaux sont conservés à titre historique.

Les trois commandes sont maintenant fournies, mais leur exécution intégrale en séquence depuis le ZIP final dans un second dossier vierge n'est pas encore qualifiée. Les tests de non-régression Lean et le nouvel oracle de compteur ont réellement été exécutés sur la reconstruction. Les anciens oracles complets de contrôle et transitions n'ont pas été rejoués dans cette session. La compilation Lake standard et le test WSL2 restent ouverts ; G-REPRO n'est donc pas clôturée. Les sources de production sont inchangées par rapport à v0.12. Cette procédure ne prétend pas installer une version récente : elle reproduit strictement l'environnement verrouillé du projet.

## v0.14 — vérification des transitions et répétitions

Aucun changement des versions ni des 13 archives verrouillées. Les nouveaux modules `TransitionProofs` et `RepetitionProofs` sont inclus dans le graphe ciblé. Le script `validate.sh` exécute leurs audits et appelle le nouvel oracle. Pour rejouer uniquement celui-ci après un build complet :

```bash
export LEAN_PATH=/chemin/runtime/olean
export PYTHONPATH=/chemin/runtime/sources/python-chess-1.11.2
python3 validation/oracle_repetition.py --lean /chemin/runtime/lean-4.15.0-linux/bin/lean --out ./resultats-repetitions --workers 3
```

Les entrées Lean et journaux par cas sont générés dans le dossier de résultats. L'oracle échoue si un cas manque, si Lean échoue, si la version de python-chess diffère ou si les comptes divergent. Référence : `validation/repetition_results.json`. Le cache de v0.13 a été utilisé pour la qualification incrémentale v0.14. Le build Lake standard, WSL2 et la reconstruction vierge du ZIP final demeurent non qualifiés.

Le rejeu intégral de `validate.sh` a désormais produit `VALIDATION OK` sur l'environnement incrémental v0.14. Les quatre rapports JSON de référence sont identiques. Les preuves et tests Lean ont également été rejoués. Le graphe comporte 558 modules, dont 554 réutilisés de la reconstruction v0.13 et 4 recompilés. Voir `validation/validate_v0.14.txt`. Cela ne clôt pas G-REPRO : le test du ZIP final depuis un environnement vierge et le build Lake standard demeurent ouverts.

## v0.15 — nouvelles preuves résiduelles

Le module `validation/ResidualProofs.lean` est maintenant un objectif du build ciblé et de l'audit `validate.sh`. Les mêmes 13 archives, versions et commandes restent applicables. Aucun nouveau logiciel ou archive n'est requis. La v0.15 est qualifiée de manière incrémentale à partir des dépendances compilées de v0.14, et non depuis un second environnement vierge. Le ZIP final devra encore être reconstruit intégralement et testé sur la machine cible, notamment sous WSL2 si retenu.
Le rejeu intégral de `validate.sh` sur le graphe incrémental de 559 modules retourne `VALIDATION OK`. Les quatre rapports JSON sont identiques aux références. Les scripts et journaux sont inclus ; le ZIP final n'a pas été reconstruit dans un second dossier vierge. Aucun changement de toolchain.

## v0.16 — cardinalité et domaine initial Chess960

Les trois commandes et les 13 archives restent inchangées. `validation/Chess960Closure.lean` est désormais inclus dans le graphe du build ciblé et dans les audits de `validate.sh`. Les neuf théorèmes publics sont acceptés par Lean 4.15.0 sans sorryAx. Aucune dépendance externe nouvelle. Le build courant est incrémental ; le test indépendant du ZIP final depuis un environnement vierge, le build Lake standard et le test WSL2 restent ouverts.

Qualification incrémentale : 560 modules (559 réutilisés, un nouveau compilé). Trois oracles rejoués ; l'oracle des transitions et la commande globale ont dépassé les limites d'exécution de cette session. Le script complet reste fourni pour la reproduction locale sans limite de temps arbitraire.

## v0.17 — certificats terminaux

Les versions verrouillées et les 13 archives restent inchangées. Le module `validation/DeadPositionProofs.lean` est maintenant un objectif du build ciblé et de l'audit `validate.sh`. Build incrémental 561/561, 14 nouveaux théorèmes publics audités ; les onze audits/tests Lean et les quatre oracles antérieurs sont passés (VALIDATION OK). Le contrôle complémentaire de sept exemples terminaux peut être rejoué séparément après bootstrap :

```bash
PYTHONPATH=./runtime/sources/python-chess-1.11.2 \
  python3 validation/terminal_examples.py --out ./resultats-terminaux.json
cmp ./resultats-terminaux.json validation/terminal_examples_results.json
```

Ce contrôle n'est pas inclus dans le script global : le rapport de référence et la commande autonome sont fournis. Le build Lake standard, le test WSL2 et la reconstruction du ZIP final depuis un second environnement vierge restent ouverts.


## v0.18 — barrière de pions et qualification du roque

Aucun nouvel outil. Les 13 archives verrouillées, Lean 4.15.0, Mathlib 4.15.0 et python-chess 1.11.2 restent nécessaires. Le nouveau module `validation/WallProofs.lean` est intégré au graphe du build et aux audits. Build incrémental 562/562 (561 repris, un compilé) ; douze audits/tests Lean et six oracles/contrôles passés séparément. `validate.sh` est étendu ; le test monolithique de cette nouvelle commande, le build Lake standard, le test WSL2 et la reconstruction vierge finale restent ouverts.

Rejeu autonome du nouveau corpus, après `bootstrap.sh` et `build.sh` (adapter `runtime` à l'emplacement local) :

```bash
export LEAN_PATH="$PWD/runtime/olean"
export PYTHONPATH="$PWD/runtime/sources/python-chess-1.11.2"
python3 validation/oracle_castle_wall.py \
  --lean "$PWD/runtime/lean-4.15.0-linux/bin/lean" \
  --out ./resultats-roque-barriere --workers 3 --batch-size 12
cmp ./resultats-roque-barriere/castle_wall_results.json validation/castle_wall_results.json
```

Le rapport de référence contient 742 positions de roque, 1484 décisions, aucune divergence, ainsi que 2304 états et 12480 transitions de la barrière. Le corpus de roque est synthétique, sans preuve de rétroaccessibilité. Par défaut le script recalcule chaque lot ; l'option `--resume` est réservée à la reprise de la même exécution interrompue, avec le même compilateur et les mêmes modules compilés, et réutilise uniquement les sorties complètes dont les identifiants correspondent aux sources générées inchangées. Ne pas l'utiliser comme preuve de reconstruction vierge.

## v0.19 — voie Lake standard hors ligne

Le projet propose deux cibles par défaut, `Mechanics` et `MechanicsQualified`.
Le nouveau `lake-manifest.json` fixe toutes les révisions (Mathlib et ses huit
paquets ; Chess.lean local). Ne pas exécuter `lake update` si l'on souhaite
conserver ce verrouillage. Le build ciblé `build.sh` reste disponible.

### Procédure locale recommandée

Sur Linux x86-64, disposer des 13 archives exactes du verrou, puis extraire le
ZIP de Chesslib. Depuis le répertoire extrait :

```bash
sha256sum -c SHA256SUMS
bash bootstrap.sh --archives /chemin/archives --work ./runtime
python3 validation/prepare_lake.py --work ./runtime --dest ./lake-workspace
LAKE="$PWD/runtime/lean-4.15.0-linux/bin/lake"
(cd lake-workspace && LEAN_NUM_THREADS=3 "$LAKE" --no-cache build)
(cd lake-workspace && "$LAKE" --no-cache lean validation/PublicAPITest.lean)
bash validate.sh --work ./runtime --lake-workspace ./lake-workspace
```

La préparation crée une copie neuve des sources dans `lake-workspace/`,
ainsi que des dépendances en chemins locaux. Les seules adaptations amont
concernent les options de construction de ProofWidgets (pas de release
distant, pas d'appel à npm) : les JS sont restaurés depuis l'archive
verrouillée. Les sources Lean des dépendances ne sont pas modifiées. Ne pas
lancer `lake update` dans la copie locale. `lake --no-cache build` est le
build standard de Lake ; `--no-cache` désactive la récupération des artefacts
précalculés distants, non la reprise des artefacts construits localement.
Les fichiers `.olean` de l'ancien build direct ne sont pas copiés.

Pour le mode validation Lake, le script vérifie les sources du workspace,
refuse un build incomplet (`lake --no-build build`) et récupère `LEAN_PATH`
auprès de Lake. Les tests utilisent python-chess de l'environnement bootstrap.
Les anciens rapports restent des références ; ne pas assimiler leur présence
à un rejeu. Les résultats de chaque tranche sont documentés dans le journal
courant. Les procédures ciblée et Lake sont des alternatives de compilation :
une seule est nécessaire avant une validation réussie.

### Portabilité

L'archive Lean fournie est Linux x86-64. WSL2 x86-64 est une cible plausible,
non testée. Sur une machine ARM64 (y compris Apple Silicon), ne pas prétendre
que cette archive est native : il faut une VM Linux x86-64 compatible ou
qualifier un toolchain natif de la même version et les mêmes dépendances.
La porte G-REPRO exige un essai sur la machine cible. Aucune obligation de
mettre en place un conteneur, une VM ou un nouveau logiciel tiers si le
système est déjà compatible.

### Résultat de qualification v0.19

La reconstruction Lake à partir des 13 archives est réussie en Linux x86-64
avec Lean 4.15.0. Les interruptions de lots sont dues aux limites d'exécution,
non à des erreurs Lean. Le dernier build retourne 0 ; le test public et
`lake --no-build build` retournent 0. Le script de validation en mode Lake
retourne 0 après correction du filtre des fichiers (le dossier `Chess.lean`
n'est pas un fichier). Les six rapports sont identiques octet pour octet aux
références, 13 audits/tests Lean réussis, 352 déclarations distinctes sans
`sorryAx`. Les journaux sont conservés dans `validation/`. Aucun cache .olean
n'est fourni dans l'archive. Le build Git en ligne, le rejeu du ZIP final
complet et le test sur la machine cible ne sont pas encore qualifiés.
