# Relecture ciblée de la matrice normative — v0.19

Référentiel figé : FIDE Laws of Chess applicables depuis le 1er janvier 2023,
https://handbook.fide.com/chapter/E012023 (consulté le 3 décembre 2026).
La matrice détaillée `AUDIT_FIDE_2023_v0.18.md` reste la référence de traçabilité.
La présente relecture est une revue de conception, effectuée par le même agent ;
ce n'est pas une expertise normative indépendante ni une nouvelle preuve Lean.

| Point | Constat sur les sources | Statut |
|---|---|---|
| 3.10.3 — positions illégales | `Reachable` et `ReachableFromStart960` portent sur les transitions abstraites depuis le départ ; `LocalDomain` n'en est qu'une condition nécessaire. Une partie effective est représentée séparément par `GameHistory`. | Distinction documentée ; ne pas assimiler accessibilité abstraite et historique de compétition. |
| 5.2.2 — positions mortes | `MatePossible`/`MatePossible960` quantifient existentiellement sur une trajectoire légale abstraite ; `DeadPosition` exclut les deux couleurs. Les certificats matériels ne sont pas une caractérisation nécessaire. | Définition générale ; conventions de trajectoire à faire relire. Aucun solveur universel requis en phase A. |
| 9.2.3 — identité | `RepetitionEquivalent` conserve le placement, le trait, les droits et les prises en passant effectivement légales. Les preuves d'équivalence des ensembles de coups portent sur le trait courant ; la mention normative des deux couleurs mérite une justification sémantique explicite, en tenant compte des droits historiques. En Chess960 les origines actives sont conservées. | Correspondance interne démontrée ; revue externe encore ouverte. |
| 9.6 — nulles automatiques | `AutomaticDrawGround` exclut le mat et utilise les seuils de cinq occurrences ou 150 demi-coups. `GameHistory.push` interdit une suite après un arrêt intrinsèque. Les réclamations facultatives sont exclues des arrêts automatiques. | Correspondance de lecture ; preuves et oracles historiques v0.18. |
| II.3.2 — roque Chess960 | `PathsClear` impose la vacuité des deux segments hors origines ; `CastleBoard` retire les deux pièces avant de poser leurs destinations. `KingPathSafe` conserve la tour d'origine pour les cases non finales et contrôle la destination sur le plateau final. | Concordance avec les conventions de python-chess et le corpus v0.18, preuve d'équivalence orthodoxe aux origines standard ; la convention d'occupation de transit n'est pas spécifiée aussi formellement par la FIDE. Relecture indépendante nécessaire. |

Aucune définition de règle n'a été modifiée à cette étape. Les commentaires
historiques des sources peuvent décrire un ancien état de qualification ; le
guide de lecture et les journaux versionnés précisent le niveau actuel.
Ne pas annoncer « conformité intégrale FIDE » sur la seule base des tests.

## Portes de sortie RC1

1. G-BUILD : compilation standard Lake des deux bibliothèques et test de l'import
   public (code de sortie 0, journal complet).
2. G-AXIOMS : réaudit des preuves publiques et des tests sur la version livrée,
   sans `sorryAx` ; distinguer avertissement de linter et erreur du noyau.
3. G-ORACLES : rejeu intégral des six rapports de validation, comparer au contenu
   de référence sans attribuer à python-chess une décision générale de position morte.
4. G-FIDE : revue explicite de tous les points de la matrice et des conventions
   interprétatives ci-dessus ; garder les exclusions procédurales.
5. G-REPRO : ZIP final, 13 archives verrouillées, bootstrap dans un répertoire
   vierge, build et validation ; test sur la machine cible, WSL2 si retenu.
6. G-DOC : documentation française du modèle, mode d'emploi et provenance/licences.
   La licence de la copie Chess.lean (Apache-2.0) est conservée ; les licences des
   archives tierces restent celles des projets amont. Ne pas redistribuer l'oracle
   GPL dans le noyau Lean. Aucune nouvelle licence globale n'est choisie sans
   validation explicite de l'utilisateur.

Les portes sont des critères de livraison, pas des résultats acquis.
