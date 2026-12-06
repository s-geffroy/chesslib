# Maintenabilité C2 : renommage des noms historiques (2026-12-06)

Réserve C2 du rapport `../VALIDATION_CLAUDE_CODE_RC1.1.md` : noms historiques
(`*Candidate`, `_v026`, `M00`), espace `ResidualProofs` partagé par deux fichiers,
`nextDouble_iff` à la racine. Traitée à la demande de l'utilisateur (option « renommage
complet », retenue parce qu'une publication est prévue : un renommage après publication
casserait le code des utilisateurs).

Décisions de l'utilisateur (2026-12-06) : table de noms validée telle que proposée ;
extrait Chess.lean placé dans un espace de noms ; commit de référence local avant
renommage (`31fe5bc`, sans push) ; numéro de version fixé à la publication.

Aucun énoncé modifié, aucune preuve modifiée, aucun axiome ajouté ; `lakefile.toml`,
`lean-toolchain`, `lake-manifest.json` et `.lake` non modifiés. Aucun commit après `31fe5bc`.

## Correspondance

Source unique : [`validation/c2/rename_map.json`](../../validation/c2/rename_map.json).

| Avant | Après |
|---|---|
| `Chesslib/Mechanics/FoundationsCandidate.lean` | `Chesslib/Mechanics/Foundations.lean` |
| `Chesslib/Mechanics/ArticleOneTwoCandidate.lean` | `Chesslib/Mechanics/Article2.lean` |
| `Chesslib/Mechanics/Article3Candidate.lean` | `Chesslib/Mechanics/Article3.lean` |
| `Chesslib/Mechanics/ArticleOneThreeAudit_v026.lean` | `Chesslib/Mechanics/Reachability.lean` |
| `Chesslib/Mechanics/Article5Candidate.lean`, `Article9Candidate.lean`, `Chess960Candidate.lean` | `Article5.lean`, `Article9.lean`, `Chess960.lean` |
| `Chesslib/Mechanics/Decidable.lean`, `Decidable960.lean` | `Instances.lean`, `Instances960.lean` |
| `Chesslib/Validation/OracleBridgeCandidate.lean` | `Chesslib/Validation/OracleBridge.lean` |
| espace `Chesslib.M00.*` | `Chesslib.*` |
| `Chesslib.M00.ArticleOneTwo` | `Chesslib.Article2` |
| `Chesslib.M00.ArticleOneThreeV026` | `Chesslib.Reachability` |
| `Chesslib.M00.OracleBridgeCandidate` | `Chesslib.OracleBridge` |
| `Chesslib.M00.Decidable` (instances `scoped`) | `Chesslib.Instances` |
| `Chesslib.M00.DeadCandidate` (`¬ MatePossible`, générique) | `Chesslib.MateImpossible` |
| `Chesslib.M00.ResidualProofs.*` déclarés dans `Chess960Closure.lean` (10) | `Chesslib.Chess960Closure.*` |
| `nextDouble_iff` (racine) | `Chesslib.OracleMoves.nextDouble_iff` |
| extrait Chess.lean à la racine (`Side`, `Piece`, `Position`, `Coords`, …) | `Chesslib.Vendor.Chess.*` |

Inchangés : les autres noms de modules et d'espaces (`Article3`, `Chess960`, `GameCheck`,
`ResidualProofs` pour `ResidualProofs.lean`, …), à la suppression de `M00` près. Les
catégories de syntaxe du plateau vendu restent globales (Lean ne les place pas dans un
espace de noms).

## Procédure

1. Commit de référence `31fe5bc` (état E5 complet, revalidé).
2. `validation/c2/apply_rename.py` (une seule exécution) : `git mv` des 10 modules,
   règles textuelles sur `Chesslib.lean` et `Chesslib/**/*.lean`, trois modifications
   structurelles ciblées (espace de `Chess960Closure.lean`, espace de `nextDouble_iff`,
   espace de l'extrait vendu + `open Chesslib.Vendor.Chess` dans 20 modules). 34 fichiers.
   `lake build` : 763 tâches, mêmes 2 avertissements qu'avant.
3. `validation/c2/apply_rename_tools.py` : mêmes règles sur 49 fichiers de validation
   (`validation/*.lean`, parties, scripts Python) ; deux ouvertures inutiles (mot
   `Position` en commentaire) retirées à la main.
4. Adaptés à la main :
   - `validation/CompareSources.lean` : fichiers d'origine RC1.1 comparés aux fichiers
     renommés, après application des `source_rules` aux lignes d'origine ;
     `validation/c2/check_rules.py` vérifie que `source_rules` (sous-chaînes) et
     `text_rules` (regex) donnent le même texte sur les 33 sources RC1.1 (0 écart) ;
   - `validation/python_rc1.1/replay_rc11.py` : les tests RC1.1 rejoués reçoivent, en plus
     de la réécriture des `import`, les `text_rules` (garantie élargie, documentée) ;
   - `validation/DeclarationFingerprint.lean` : deux modes facultatifs, renommage inverse
     (`CHESSLIB_FP_RENAME_BACK`) et effacement des littéraux (`CHESSLIB_FP_ERASE_LITERALS`) ;
     mode par défaut inchangé.
5. Documentation : README (table des règles, section « Noms »), `CLAUDE.md`,
   `Chesslib/Vendor/Chess/NOTICE.md` (modification 7), rapport principal (C2, point 9) ;
   note de renvoi ajoutée en tête des documents datés (`PORTAGE_RC1.1.md`, rapports A3,
   C1_C3_C4, C5_B4, GameCheck, GameCheck_extensions), sans réécrire leur contenu.

## Vérifications

### Empreintes des déclarations (`fingerprints/`)

- **Renommage inverse**, comparé à l'empreinte E5
  (`GameCheck_extensions/E5_stockfish/logs/15_fingerprint.txt`) :
  1331 communes, 0 supprimée, 0 ajoutée, 0 changement de module ;
  **1289 identiques** (types, valeurs, formes normalisées) ;
  42 différentes (`diff_E5_vs_new_rename_back.txt` : 41 par la valeur, dont 6 aussi par le
  type, et `VendorPort.legacyGet!.eq_def`, théorème, par le type seulement).
- **Cause des 42 écarts** : des littéraux contenant un nom renommé, que le renommage
  inverse (qui porte sur les constantes et projections) ne traduit pas :
  - chaînes des `Repr` dérivés (nom complet des constructeurs : `Article3.Promotion`,
    `Wing`, `Move`, `Chess960.CastleMode`, `Side`, `Piece`) ;
  - message et numéro de ligne du `panic!` de `VendorPort.legacyGet!` (`eq_def`) ;
  - littéraux de noms (`Name.mkStr*`) et chaînes des macros et de `FromJson` de l'extrait
    vendu (29 déclarations) ;
  - nom hygiénique du paramètre d'univers des `noConfusion`/`noConfusionType`
    d'énumérations, qui inclut le nom du module (`v._@.Chesslib.Mechanics.Article3…`).
- **Preuve sur les 42** : l'arbre a été remis temporairement à `31fe5bc` (sauvegarde,
  `git stash`, compilation, calcul, restauration vérifiée) et l'outil final, mode
  effacement (chaînes → `""`, entiers littéraux → `0`, littéraux de noms →
  `Name.anonymous`, univers numérotés par position), y a été exécuté ; même calcul sur
  l'arbre renommé avec renommage inverse : **0 différence sur 1331**
  (`diff_old_vs_new_erase_literals.txt`). L'outil appliqué aux deux arbres est le même
  fichier (vérifié par `cmp`) ; sur l'ancien arbre, son mode par défaut reproduit
  exactement l'empreinte E5.

Conclusion : les termes élaborés sont identiques au renommage près ; seules diffèrent
des chaînes et noms affichés.

### Revalidation complète (`logs/`, `bash validation/revalidate.sh`)

21 contrôles, tous `exit=0` (1094 s) ; résumé identique à E5 hors durées :

- build ; élaboration de tous les modules ; audit d'environnement
  (`modules=35 declarations=2120 theorems=1104 excluded_unsafe_partial=13`, axiomes
  standards) ; scan des sources ; `CompareSources` (0 ligne de déclaration d'origine
  absente) ;
- rejeu RC1.1 (tests autonomes et 4 fichiers générés identiques aux références) ;
  API publique ; Quickstart ; rapport d'axiomes ; différentiel ;
- oracles Python : 15/15 fichiers identiques octet par octet aux références RC1.1
  (leurs sorties ne contiennent aucun nom) ;
- parties : 88 `#print axioms`, tous standards ; régénération par `pgn2lean.py`,
  `fen_check.py`, `fen960_check.py`, `stockfish_mates.py` identique aux fichiers
  renommés ; différentiel Chess960 : 0 divergence.

Comparaison des journaux avec E5, après traduction des anciens noms : 14 journaux
identiques ; `03` (audit), `11` (API publique), `13` (rapport d'axiomes) identiques après
normalisation des retours à la ligne et de l'ordre des axiomes dans les listes, aux noms
qualifiés affichés près (`Chesslib.Vendor.Chess.Side.white`,
`Chesslib.OracleMoves.nextDouble_iff`). `CompareSources` : par rapport à E5, seulement
10 lignes `namespace`/`end` d'origine de `Chess960Closure` (espace déplacé) et les lignes
ajoutées (`open Chesslib.Vendor.Chess`, espaces de `nextDouble_iff` et de l'extrait vendu).

## Conséquences observables et limites

- Rupture d'API voulue : tout code écrit contre les noms RC1.1 doit être adapté ; aucun
  alias de compatibilité (aucune publication antérieure). La table JSON permet la
  traduction mécanique (c'est ce que fait `replay_rc11.py`).
- `repr`/`#eval` affichent les nouveaux noms qualifiés ; les messages d'erreur de
  `FromJson` de l'extrait vendu citent `Chesslib.Vendor.Chess.Coords`/`Position`.
- `CompareSources` et le rejeu RC1.1 reposent désormais sur la table de correspondance
  (couche de traduction supplémentaire, elle-même contrôlée par `check_rules.py`).
- Les noms cités dans les documents datés antérieurs restent les anciens (note de renvoi).
- Le numéro de version (`1.0.0-rc1.1` dans l'archive) reste à fixer à la publication.

## Reproduction

```bash
python3 validation/c2/check_rules.py
bash validation/revalidate.sh "$PWD/<dossier>"
CHESSLIB_FP_RENAME_BACK=validation/c2/rename_map.json \
  lake env lean validation/DeclarationFingerprint.lean > new_back.txt
python3 validation/python_rc1.1/fingerprint_diff.py \
  Validation_Claude_Code_RC1.1/GameCheck_extensions/E5_stockfish/logs/15_fingerprint.txt new_back.txt -v
```

Comparaison en mode effacement : exécuter l'outil avec `CHESSLIB_FP_ERASE_LITERALS=1` sur
l'arbre `31fe5bc` (sans renommage inverse) et sur l'arbre courant (avec), puis
`fingerprint_diff.py`.
