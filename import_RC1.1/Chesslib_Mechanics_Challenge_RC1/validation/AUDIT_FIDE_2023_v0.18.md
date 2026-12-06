# Audit normatif mécanique — FIDE 2023 — v0.18

**Statut : audit de traçabilité, pas certification formelle de la norme.** Référentiel anglais authentique approuvé le 7 août 2022 et applicable depuis le 1er janvier 2023 : https://handbook.fide.com/chapter/E012023 (consulté le 2 décembre 2026). Les lignes de cette matrice sont des reformulations, non une traduction officielle. Le périmètre M01–M09 et D1–D6 est conservé. Les preuves vérifient les définitions de Chesslib ; une vérification sémantique humaine des correspondances à la norme reste distincte.

## Matrice de couverture

| Articles / directives | Aspect mécanique | Référence Lean | Qualification / limite |
|---|---|---|---|
| 1.1–1.3 | Échiquier, trait, alternance | `Square`, `State`, `initial_white`, `turn_alternates`, `LegalStep960` | Modélisé, alternance démontrée ; acte physique exclu |
| 1.4–1.4.2 | Mat, protection du roi et interdiction de capture du roi | `Safe`, `EnemyNonKing`, `Checkmate`, `Checkmate960`, `MechanicalStop` | Modélisé et preuves terminales ; résultat de compétition exclu |
| 1.5 et 5.2.2 | Absence de tout mat possible | `MatePossible`, `DeadPosition`, `MatePossible960`, `DeadPosition960`, certificats fermés | Définition relationnelle générale ; certificats vérifiés pour rois, pièces mineures usuelles et barrière ; pas de décideur universel |
| 2.1, 2.4 | Grille, alternance des couleurs, rangées, colonnes, diagonales | `Square`, `square_card`, `LightSquare`, `File`, `Rank`, `DiagonalAligned` | Modélisé ; conventions d'orientation vérifiées |
| 2.2–2.3 | Inventaire et placement initial orthodoxe | `initialMaterial`, `initialState`, `initial_localDomain` | Modélisé et invariants démontrés |
| 3.1–3.1.1 | Occupation, captures | `Available`, `EnemyNonKing`, `Relocate`, `MaterialStep` | Modélisé ; effets vérifiés |
| 3.1.2–3.1.3, 3.9.1 | Contrôle indépendant de la légalité d'une capture | `Control`, `AttackedBy`, `AttacksEnemy`, `InCheck` | Modélisé ; clouage vérifié, oracle des 64 cases v0.17 |
| 3.2–3.5 | Fou, tour, dame, obstacles | `BishopGeometry`, `RookGeometry`, `Clear`, `Between`, `Control` | Modélisé, oracle différentiel |
| 3.6 | Cavalier | `KnightGeometry`, `Control` | Modélisé, oracle différentiel |
| 3.7.1–3.7.2 | Un pas, double pas du pion | `PawnForward`, `NextDouble`, `DoubleCoherent`, `legal_preserves_double` | Modélisé ; cohérence temporelle démontrée |
| 3.7.3 | Capture diagonale | `PawnControl`, `EnemyNonKing`, `OrdinaryShape` | Modélisé ; oracle |
| 3.7.3.1–2 | En passant, uniquement immédiatement après le double pas | `EpWitness`, `NextDouble`, `MaterialStep.enPassant` | Modélisé ; cas de clouage et effets vérifiés |
| 3.7.3.3–5 | Promotion obligatoire, quatre choix, effet immédiat | `Promotion`, `PromotionResult`, `PromotionBudget` | Modélisé, quatre choix et invariants vérifiés |
| 3.8.1 | Déplacement du roi | `KingGeometry`, `OrdinaryShape`, `Safe` | Modélisé |
| 3.8.2 | Roque orthodoxe | `MaterialStep.castle`, `kingHome`, `rookHome`, `kingTransit`, `kingTarget` | Effets et gardes vérifiés ; équivalence interne Chess960 v0.18 |
| 3.8.2.1 | Irréversibilité du droit | `LeavesHome`, `rights_monotone`, `reachable_rights_monotone`, `RightsCoherent` | Démontrée ; la capture de la tour retire son droit ; le retour ou la promotion ne le recrée pas |
| 3.8.2.2 | Couloir libre, sécurité origine/transit/arrivée | `Clear`, `Safe`, `LegalStep`, `orthodox_transit_attack_iff`, `orthodox_path_safe_iff` | Correspondance inspectée ; preuve interne et corpus ciblé v0.18 |
| 3.9.2, 3.10.1–2 | Sécurité finale et légalité | `LegalStep`, `LegalStep960`, `legalMove_orthodox`, `legalMove_960`, `enumerate_orthodox`, `enumerate_960` | Correction/complétude exécutable démontrées relativement au modèle |
| 3.10.3 | Accessibilité historique | `Reachable`, `OrthodoxReachable`, `ReachableFromStart960`, `DomainReachable`, `LocalDomain`, `LocalDomain960` | Accessibilité relationnelle ; invariants nécessaires démontrés, pas réciproque locale ni décideur de rétroaccessibilité |
| 5.1.1 | Arrêt par mat | `Checkmate`, `GameHistory`, `MechanicalStop` et équivalents 960 | Modélisé ; modalités physiques de l'article 4 exclues |
| 5.2.1 | Arrêt par pat | `Stalemate`, `Stalemate960`, `pat_is_dead`, `pat960_is_dead` | Modélisé et démontré |
| 5.1.2, 6.9 | Possibilité unilatérale de mat | `MatePossible`, `MatePossible960` | Prédicat réutilisable ; abandon, drapeau et résultat associé hors périmètre |
| 9.2.1–2 | Troisième occurrence actuelle ou prospective | `Threefold`, `ProspectiveThreefold` et versions 960 | Conditions intrinsèques modélisées ; réclamation exclue |
| 9.2.3.1–2 | Identité, en passant légal, droits de roque | `RepetitionEquivalent`, `RepetitionEquivalent960`, `SameEP`, `SameRights`, `SameRights960` | Équivalences et clés calculables démontrées, validation indépendante ; interprétation de l'identité avec origines actives |
| 9.3.1–2 | 50 coups par joueur actuels ou prospectifs | `Zeroing`, `nextQuiet`, `FiftyMoveGround`, `ProspectiveFifty`, `quietBool_eq` | 100 demi-coups, compteur prouvé ; demande exclue |
| 9.6.1–2 | 5 occurrences ou 75 coups par joueur, priorité du mat | `Fivefold`, `SeventyFiveMoveGround`, `AutomaticDrawGround`, `GameHistory`, versions 960 | 150 demi-coups, priorité et bornes historiques démontrées |
| II.1–II.2.3 | Chess960, règles ordinaires hors roque, inventaire et contraintes de départ | `ValidBackRank`, `InitialPosition`, `validRankSet_card`, `initial960_localDomain`, `fromStart960_localDomain` | Cardinalité 960 démontrée ; tirage aléatoire et procédure de sélection exclus |
| II.3.1 | Un seul roque par couleur, origines historiques | `Origin`, `OriginMatches`, `CastleStep`, `castle_consumes_both`, `legal960_origin` | Modélisé, invariants vérifiés |
| II.3.2.1–4 | Les quatre formes du roque Chess960 | `CastleMode`, `castleMode`, `CastleBoard`, `test960_castle_legal` | Quatre cas petit roque prouvés ; corpus couvrant ailes et couleurs |
| II.3.2.5–6 | Destinations finales | `kt`, `rt`, `castle_board_targets` | Démontré ; protocole de manipulation exclu |
| II.3.2.7 points 2–5 | Une pièce immobile possible, couloirs spécifiques, roque possible tôt | `PathsClear`, `KingPathSafe`, `CastleAllowed`, `CastleBoard`, `InitialPosition` | Modélisé, exemples et oracle ; vérification universelle de tous les scénarios d'attaque hors origines orthodoxes non revendiquée |

Hors périmètre : article 4 (manipulation et toucher), 5.1.2/5.2.3 (événements humains), 6–8 (horloges, irrégularités, notation), 9.1/9.4/9.5 (accord/réclamation), 10–12 (points, conduite, arbitrage), annexes et directives non mécaniques. La règle 6.9 utilise bien une possibilité de mat, sans importer la procédure de temps. La notion `LegalStep` reste la relation abstraite et `GameHistory` empêche la continuation après une fin intrinsèque. Les réclamations facultatives ne font pas partie de cette définition de fin automatique.

## Audit spécifique de la sécurité du roque

- Orthodoxe : `Clear` examine toutes les cases strictement entre roi et tour ; la sécurité du roi est exigée avant, sur la case de transit et après l'effet du roque. `orthodox_paths_clear_iff`, `orthodox_castleBoard_eq`, `orthodox_path_safe_iff` et `orthodox_castle_iff_960` ferment la correspondance avec Chess960 aux origines standard.
- Chess960 : `PathsClear` impose la vacuité de l'union des deux segments inclusifs, excepté les deux origines. `KingPathSafe` vérifie le départ sur le plateau initial, les cases non finales sur le plateau sans le roi d'origine (tour conservée), puis la sécurité sur le plateau final simultané. Il vérifie même le roi immobile avant et après le roque. `attacked_put_target_iff` justifie l'indépendance du contenu de la case contrôlée.
- Inspection indépendante de python-chess 1.11.2, `chess/__init__.py`, méthode `generate_castling_moves`, lignes 3738–3766 de l'archive verrouillée : test de l'union des chemins avec roi et tour retirés, contrôle du départ/transit avec roi retiré, contrôle de la destination avec les deux origines retirées et la tour finale posée. Ce sont les mêmes conventions d'occupation que les prédicats du modèle pour les états valides, le contenu de la cible étant indifférent au contrôle. Ceci est une correspondance de lecture du code et non une preuve formelle du code Python.
- Oracle v0.18 : 742 états synthétiques valides pour python-chess, 30 orthodoxes et 712 Chess960, 1484 décisions petit/grand roque, 798 autorisées, zéro divergence. 114 bases (tous les 56 triplets par couleur et deux bases orthodoxes), 390 attaques de tour supplémentaires, 122 obstacles, 114 pertes de droits, 2 cas de tour masquant une attaque horizontale, dont un roi immobile. Les états synthétiques ne sont pas déclarés historiquement accessibles. L'échantillon ne couvre pas toutes les combinaisons de pièces ni d'attaques ; ce n'est pas une preuve d'exhaustivité normative.
- Aucune correction de règle de production n'a été imposée par cet audit. Les treize nouveaux théorèmes de v0.18 restent dans le module de qualification. L'assertion forte « conformité FIDE intégrale » reste interdite avant revue de toutes les correspondances sémantiques et clôture des portes de qualification.

## Décisions techniques et obligations ouvertes

Conserver le modèle relationnel de position morte, qui exprime déjà la condition générale. Les certificats prouvés en v0.10, v0.17 et v0.18 sont suffisants, pas nécessaires ; une classification de toutes les positions mortes ou un solveur n'est pas requis pour exprimer la règle en phase A. L'absence de solveur doit rester explicite. La barrière v0.18 a été vérifiée indépendamment sur 2304 états (24 x 24 x 2 traits x 2 variantes) et 12480 transitions, sans échec, franchissement ou déplacement de pion. `is_insufficient_material` ne détecte aucun de ces états.

Prochaine priorité : rendre les résultats de qualification accessibles via un point d'entrée de bibliothèque, qualifier le build Lake standard avec les dépendances verrouillées et tester l'archive finale depuis un second environnement vierge. Revue indépendante de la matrice normative, des éventuelles différences de sémantique de roque sur Chess960 et des frontières entre mécanique et procédure. G-REPRO et test WSL2 restent ouverts. Le code de python-chess est oracle externe uniquement ; ne pas le redistribuer dans les sources de production.
