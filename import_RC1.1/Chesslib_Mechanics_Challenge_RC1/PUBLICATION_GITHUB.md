# Chesslib Mechanics RC1.1 — procédure de publication

## 1. Stratégie recommandée

Utiliser **GitHub pour le code** et **Google Drive pour les archives de qualification, la mémoire et les documents internes**. Commencer par un dépôt privé, faire une revue par un autre développeur Lean et un arbitre, puis décider explicitement de la publication. Le nom proposé est `chesslib-mechanics`, à vérifier dans ton compte ou organisation. Aucune publication, modification de visibilité ou licence n'est autorisée par la seule existence de cette procédure.

La version `1.0.0-rc1.1` est une candidate : ni certification FIDE ni version 1.0 définitive. Ne pas l'appeler simplement `v1.0.0`. Ne pas remplacer la RC1 historique, déplacer un tag publié ou écraser une release.

## 2. Préparer les droits et le contenu avant de rendre public

- Relire `LICENCES_PROVENANCE.md`, `UPSTREAM.md` et l'inventaire `validation/licences_RC1.json`. Chess.lean et Mathlib relèvent d'Apache-2.0 ; Lean comporte des notices tierces ; Cli est MIT. Conserver les licences et mentions amont intactes. Le code d'exemples upstream contient des `sorry` : le module importé est Chess.Basic, pas l'intégralité des exemples. Ne pas annoncer « zéro sorry dans tous les fichiers vendus ».
- python-chess 1.11.2 reste un oracle externe sous GPL ; ne pas copier ses sources dans la bibliothèque ni republier ses archives avec celle-ci sans revue des obligations. Ne pas embarquer les binaires Lean, les archives Mathlib, les `.olean`, les ressources JS de release ou les dépendances npm. Les récupérer séparément selon leurs licences.
- Choix recommandé à soumettre à ton accord : **Apache-2.0 pour le code original**, cohérent avec Chess.lean/Mathlib ; pour la documentation originale, CC BY 4.0 si tu souhaites une licence distincte. Aucune licence globale n'est encore adoptée. Ne pas appliquer une licence originale aux fichiers de tiers ; les droits antérieurs et leurs notices sont préservés. Vérifier la titularité des contributions et les éventuelles obligations contractuelles avant de choisir. Sans licence globale validée, rester privé.
- Les journaux, archives de qualification et corpus historiques peuvent contenir des chemins locaux, identifiants, notes de travail et métadonnées. Inspecter le contenu destiné au public. Ne jamais publier de clés, tokens, `.env`, identifiants Drive ou données personnelles. Le texte intégral de la FIDE n'est pas nécessaire : liens, références et reformulations suffisent. Ne pas présenter le projet comme officiel.

## 3. Créer le dépôt privé sans écraser un dépôt existant

Télécharger/extraire le ZIP dans un **nouveau dossier local hors Drive**, vérifier les empreintes, conserver une copie intacte. La procédure de qualification s'applique à cette copie, pas à un checkout modifié. Sur une deuxième copie de travail :

```sh
cd ~/dev/chesslib/Chesslib_Mechanics_Challenge_RC1
# Vérifier si le dossier se trouve déjà dans un dépôt Git.
git rev-parse --show-toplevel 2>/dev/null || true
```

Si ce dossier est déjà dans un dépôt (par exemple Chesslib plus large), **ne pas lancer git init ni remplacer sa racine**. Choisir une branche dédiée et une intégration explicite. Pour un nouveau dépôt indépendant :

```sh
git init -b main
git status --short --untracked-files=all
```

Le `.gitignore` fourni ignore les principaux fichiers générés. Il ne dispense pas de contrôler les fichiers ajoutés. Ajouter d'abord uniquement les sources et configurations, puis les tests et la documentation après revue :

```sh
git add .gitignore lean-toolchain lakefile.lean lake-manifest.json Lean vendor
# Les tests et leurs références doivent rester ensemble si qualify.sh est conservé.
# Examiner la liste, puis ajouter les scripts/documents approuvés.
git add bootstrap.sh build.sh validate.sh qualify.sh validation
git add FAIRE_TOURNER_LE_CODE.md PUBLICATION_GITHUB.md GUIDE_LEAN.md ENVIRONNEMENT.md README.md UPSTREAM.md LICENCES_PROVENANCE.md
```

Pour un dépôt privé reproduisant **exactement** la release, ajouter tous les fichiers du manifeste après inspection (`git status`, `git diff --cached --stat`, `git diff --cached`). Inclure les documents et `SHA256SUMS` restants. Si certains fichiers sont exclus pour la publication, la copie Git n'est plus byte-identique au ZIP : préparer une nouvelle release avec manifeste adapté, documenter la différence et relancer tous les contrôles. Ne pas supprimer des fichiers du ZIP figé ou prétendre qu'un manifeste incomplet vérifie la même release.

```sh
git diff --cached --name-only
git diff --cached --stat
# Examiner notamment les secrets et les chemins privés avant tout push.
git commit -m "Import Chesslib Mechanics 1.0.0-rc1.1 candidate"
```

Authentification : GitHub CLI `gh auth login`, ou SSH/HTTPS selon ton installation (ne pas mettre un token en clair dans l'URL). Vérifier que le compte et l'organisation sont corrects : `gh auth status`.

Option CLI pour un nouveau dépôt, après avoir choisi explicitement le nom et confirmé qu'il n'existe pas :

```sh
gh repo create chesslib-mechanics --private --source=. --remote=origin --push
```

Option interface web : créer un dépôt vide **privé**, sans README ni licence ni `.gitignore` auto-générés, puis utiliser l'URL SSH ou HTTPS affichée :

```sh
git remote -v
git remote add origin URL_DU_DEPOT_PRIVE
git push -u origin main
```

Si `origin` existe déjà, examiner `git remote -v` et ne pas le remplacer automatiquement. Si le serveur contient des commits, ne jamais faire `push --force` : cloner, intégrer sur une branche, relire la différence et ouvrir une PR. Vérifier dans GitHub la liste des fichiers, le commit et la visibilité privée.

## 4. Qualification du dépôt

Dans un clone neuf, avec elan et la version de Lean épinglée, suivre `FAIRE_TOURNER_LE_CODE.md`. Comparer les sources du clone avec celles de la release. Pour la qualification de référence, exécuter le ZIP intact hors ligne avec les 13 archives ; garder le rapport JSON, les journaux et le hash du commit/ZIP. Le build Git en ligne et le Mac natif ne sont pas encore qualifiés. Ne pas considérer un simple `lake build` comme un contrôle différentiel complet.

Recommandation CI : un job de build Lean avec `lake --no-cache build`, `lake env lean validation/PublicAPITest.lean` et `lake env lean validation/EnvironmentAxiomAudit.lean`, sur une image Linux définie et un toolchain fixé par `lean-toolchain`. Ajouter un job différentiel quand la fourniture sécurisée des 13 archives ou un parcours natif reproduisant leurs références est qualifiée. Les actions CI doivent être choisies et épinglées à des commits audités ; ne pas créer un workflow non testé avec des permissions d'écriture. Limiter les permissions par défaut à `contents: read`. Aucun workflow distant n'a été exécuté par cette revue.

## 5. Publier une pré-release traçable, après accord

Préconditions : revue des licences/titularité, revue des secrets et données privées, code compilé depuis un clone, audit d'axiomes, tests des oracles, limites normatives écrites, validation explicite de la visibilité. Le nom de version, le commit exact, le hash de l'archive et le rapport de qualification doivent correspondre. Si le dépôt public est filtré par rapport à cette archive, lui donner son propre bordereau et refaire ses tests. Le tag de la RC1.1 ne doit être créé que sur le commit qui correspond effectivement à la RC1.1.

```sh
git status --porcelain
git rev-parse HEAD
git tag -a v1.0.0-rc1.1 -m "Chesslib Mechanics RC1.1 candidate"
git push origin v1.0.0-rc1.1
# Brouillon d'abord ; ne publier qu'après inspection des pièces jointes.
gh release create v1.0.0-rc1.1 --draft --prerelease --title "Chesslib Mechanics RC1.1" --notes-file RELEASE_NOTES.md
```

Créer `RELEASE_NOTES.md` d'après le rapport de challenge : version Lean/Mathlib, import public, couverture, résultats, limites et absence de certification officielle FIDE. Attacher seulement une archive effectivement autorisée à la redistribution, son hash et son rapport expurgé si nécessaire :

```sh
gh release upload v1.0.0-rc1.1 CHEMIN_ARCHIVE_AUTORISEE CHEMIN_SHA256 CHEMIN_RAPPORT_PUBLIC
```

Puis vérifier le brouillon dans l'interface GitHub ; publier en pré-release après accord. Pour toute correction, créer un nouveau tag (`v1.0.0-rc1.2`, etc.) plutôt que de réécrire la release. Une version stable exige clôture de la réception machine et de la revue normative selon les critères retenus.

## 6. Alternatives

- **GitLab / Codeberg** : hébergement Git alternatif, même stratégie de tags et d'artefacts ; vérifier les modalités CI, de visibilité et de licences avant publication. Pas de migration nécessaire si GitHub convient.
- **Zenodo** : après autorisation de publication, dépôt d'une version figée pour DOI et citation scientifique (archive publique, métadonnées et licence compatibles). Ne pas remplacer Git par Zenodo. Conserver aussi le commit et le SHA-256 ; éviter une publication irréversible de contenus privés.
- **Lean Reservoir** : étape ultérieure si la bibliothèque est stabilisée et devient un package public réutilisable ; vérifier alors les exigences de la version de Lean et le manifeste.

## Sources officielles (consultées pour la procédure)

- GitHub Docs : https://docs.github.com/en/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github
- GitHub Docs — licences : https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository
- GitHub Docs — releases : https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository
- Lean : https://lean-lang.org/install/ ; https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/
