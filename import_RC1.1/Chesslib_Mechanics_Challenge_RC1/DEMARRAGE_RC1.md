> **Complément RC1.1 :** voir `FAIRE_TOURNER_LE_CODE.md` (procédure actuelle), `CHALLENGE_RC1.md` et `RELEASE_NOTES.md`. Les instructions historiques ci-dessous peuvent différer ; privilégier le nouveau guide.

# Chesslib Mechanics RC1 — démarrage et reproduction

## Statut et cible

RC1 est une version candidate, non une certification FIDE. Les huit modules du noyau sont inchangés. Le build Lake et la validation complète v0.19 sont les références historiques. Les deux nouvelles preuves sur la couleur hors trait sont vérifiées par Lean et intégrées au point d'entrée public dans un build Lake incrémental. Voir les journaux RC1 et le rapport de contrôle livré séparément.

## 1. Préparer la machine

- Linux x86-64 (Debian 13 utilisé). Windows x86-64 avec WSL2 Linux est une cible plausible, à qualifier. Mac Apple Silicon / ARM64 : le binaire fourni n'est pas natif ; utiliser une machine/VM Linux x86-64 compatible ou qualifier une chaîne ARM64 Lean 4.15.0 séparément.
- Python >= 3.11 (3.13.5 testé), Bash, tar avec support zstd, zstd, GNU coreutils (`sha256sum`, `tee`) ; grep, find. Sur Debian/Ubuntu, installer avant de se placer hors ligne : `sudo apt install python3 bash tar zstd coreutils grep findutils` (commande indicative, non testée ici sur WSL2).
- 16 Gio de RAM et 20 Gio de stockage libre conseillés ; 32 Gio pour le confort. Ce ne sont pas des minima certifiés. Aucun npm, Git ou Internet nécessaire pour le parcours hors ligne après acquisition des archives.
- Conserver les 13 archives exactes dans un seul dossier, noms d'origine et SHA-256 de `validation/environment-lock.json`. Le ZIP RC1 ne contient pas les binaires ou archives tierces. Les archives sont celles déjà transmises. Le bootstrap refuse toute différence d'empreinte.

## 2. Reconstruire et contrôler

Extraire le ZIP RC1 puis, depuis le répertoire extrait :

```bash
sha256sum -c SHA256SUMS
bash qualify.sh /chemin/archives /chemin/qualification-neuve
```

La commande prépare un runtime neuf, vérifie les archives, génère un workspace Lake local sans anciens `.olean`, exécute `lake --no-cache build`, le test public et `validate.sh`. Les journaux sont déposés dans le dossier de qualification ; les rapports JSON sous `runtime/results`. Ne pas appeler `lake update`. En cas d'interruption du build, reprendre manuellement le workspace avec les commandes de `ENVIRONNEMENT.md`, ou relancer la qualification dans un dossier neuf. Ne pas effacer d'anciens journaux. Le mode `--prepare-only` réalise le bootstrap et la préparation sans prétendre compiler ni valider :

```bash
bash qualify.sh /chemin/archives /chemin/preparation-neuve --prepare-only
```

## 3. Utiliser Lean

Dans le workspace local créé, ouvrir le dossier avec VS Code et l'extension Lean 4, configurée pour Lean 4.15.0. Pour un premier essai sans éditeur :

```bash
cd /chemin/qualification-neuve/lake-workspace
../runtime/lean-4.15.0-linux/bin/lake --no-cache lean validation/PublicAPITest.lean
```

`import Mechanics` : noyau relationnel. `import MechanicsQualified` : adaptateurs et preuves qualifiées. Voir `GUIDE_LEAN.md`. Les espaces de noms historiques restent stables. Ne pas prendre les anciens scripts datés de v0.5 à v0.10 comme procédure actuelle.

## 4. Critères d'acceptation

- Build Lake code 0, tests publics et audits Lean code 0, pas de `sorryAx` dans les déclarations auditées.
- `VALIDATION OK`, six rapports JSON égaux aux références. Le script `qualify.sh` annonce alors `QUALIFICATION TECHNIQUE OK` ; cela n'atteste pas une conformité FIDE indépendante.
- Revue de la convention de transit Chess960 et des trajectoires de mat ; qualification de la machine cible. La classification algorithmique exhaustive des positions mortes n'est pas exigée en phase A.

Lire `LICENCES_PROVENANCE.md`, `validation/REVUE_NORMATIVE_RC1.md` et `ENVIRONNEMENT.md`. Conserver les journaux pour transmettre la preuve de reconstruction à un autre agent.
