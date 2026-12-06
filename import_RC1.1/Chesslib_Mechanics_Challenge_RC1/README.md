# Chesslib Mechanics — RC1.1 (challenge RC1)

**Index actuel :** `RELEASE_NOTES.md`, `CHALLENGE_RC1.md`, `FAIRE_TOURNER_LE_CODE.md`, `PUBLICATION_GITHUB.md`. Le noyau et les décisions antérieures sont conservés. Les rapports de qualification RC1.1 sont livrés séparément ; les journaux antérieurs de ce ZIP sont des références historiques, non des résultats de la révision. `qualify.sh` constitue le parcours officiel d'acceptation. Les anciens scripts de build direct et de reprise sont des diagnostics historiques, pas une garantie de reconstruction vierge.

---

# Chesslib Mechanics — RC1 (candidate)

3 décembre 2026. D1–D6, M01–M09 et G-REPRO maintenus. Les huit modules de production restent identiques à v0.19 ; deux théorèmes de qualification sur les possibilités de la couleur hors trait sont ajoutés (`NormativeClosure`). Le point d’entrée public `MechanicsQualified` les importe ; build Lake incrémental et test public réussis, deux preuves auditées sans sorryAx. Aucune nouvelle dépendance. Pour la reconstruction indépendante, lire en premier `DEMARRAGE_RC1.md` et utiliser `qualify.sh`. Licences : `LICENCES_PROVENANCE.md`. Revue normative : `validation/REVUE_NORMATIVE_RC1.md`. Les résultats historiques ci-dessous ne sont pas des rejeux de cette RC1. G-FIDE et G-REPRO sur machine cible restent ouverts ; consulter le rapport de contrôle RC1 livré séparément pour les essais sur l’archive exacte. Pas de changement de licence globale ni de périmètre.

## Historique v0.19 et antérieur

# Chesslib Mechanics — v0.19 (candidate)

## État courant — 3 décembre 2026

M01–M09, D1–D6, mécanique intrinsèque en phase A et G-REPRO maintenus. Les huit modules du noyau et toutes les preuves Lean antérieures sont inchangés. Nouveau point d’entrée `MechanicsQualified` et test `PublicAPITest.lean` ; aucune nouvelle règle ni dépendance. Le guide pédagogique `GUIDE_LEAN.md` expose le rôle des modules et les principales distinctions mathématiques.

**Build Lake standard réussi hors ligne** : depuis les 13 archives vérifiées, nouveau workspace Linux x86-64, sans anciens `.olean`, avec les dépendances verrouillées. Le build a été interrompu et repris par lots ; le dernier `lake --no-cache build` retourne 0. Les deux bibliothèques et leurs 20 modules propres au projet sont compilés. `lake --no-cache lean validation/PublicAPITest.lean` réussit : 15 contrôles de noms, un exemple prouvé et quatre audits d’axiomes ciblés. `lake --no-cache --no-build build` retourne 0. Les seuls avertissements observés dans les journaux concernent notamment les linters amont. Voir `validation/lake_build_v0.19.txt` et `validation/public_api_v0.19.txt`.

Le script `prepare_lake.py` génère un workspace local à partir d’un bootstrap neuf, sans téléchargements. Il conserve les sources Lean amont ; seules deux options de build de ProofWidgets sont adaptées dans la copie (pas de release distant, pas d’appel npm ; ressources JS verrouillées). Le manifeste standard fixe les révisions Git exactes, et le manifeste local les remplace par des chemins. Un second bootstrap et la préparation stricte du workspace ont été vérifiés ; les configurations générées sont identiques à celles du workspace compilé. Le build en ligne utilisant Git n’a pas été exécuté. L’environnement décrit dans `ENVIRONNEMENT.md` permet de choisir le build Lake ou le build ciblé.

**Validation globale réussie** : `validate.sh --work ... --lake-workspace ...` utilise les artefacts Lake et retourne `VALIDATION OK` (exit 0). Le premier essai a révélé un filtre qui traitait le répertoire `vendor/Chess.lean` comme un fichier ; corrigé avant le rejeu complet. Treize audits/tests Lean, 352 déclarations distinctes auditées (dont 251 théorèmes du noyau et 9 théorèmes des tests terminaux), aucun `sorryAx`. Six rapports JSON identiques octet pour octet aux références, y compris les 1 484 décisions de roque et les 12 480 transitions de la barrière. Journaux et résumé machine lisible dans `validation/qualification_v0.19.json`, `validation/validate_v0.19.txt`, `validation/axioms_v0.19.txt`.

Relecture ciblée de FIDE 2023 : `validation/REVUE_NORMATIVE_v0.19.md` complète la matrice v0.18 et précise les points d'interprétation ouverts. Revue effectuée par le même agent, pas expertise indépendante. Pas de nouvelle licence globale décidée. La classification algorithmique de toutes les positions mortes reste hors objectif de phase A.

**Statut : candidate, G-BUILD (Lake local Linux x86-64) réussie, G-AXIOMS et G-ORACLES réussies sur les sources testées.** G-FIDE, essai de l’archive finale décompressée sans aucun cache et test sur machine cible restent ouverts ; G-REPRO n’est pas close. Le ZIP final inclut les journaux ajoutés après l’essai ; il n’a pas été reconstruit dans son intégralité depuis un second environnement vierge. Ne pas annoncer une RC1 certifiée avant clôture des portes. Prochaine tranche : contrôle de la reproductibilité du ZIP livré, revue normative finale, correction éventuelle des écarts et préparation RC1.

## Historique des versions précédentes

# Chesslib Mechanics — v0.18 (candidate)

## État courant — 2 décembre 2026

M01–M09, D1–D6, périmètre mécanique (phase A) et G-REPRO maintenus. Les huit modules Lean de production (251 théorèmes) et le fournisseur Chess.lean restent identiques à la v0.17. Aucun nouveau composant externe. Le module auxiliaire `validation/WallProofs.lean` contient treize théorèmes publics audités avec Lean 4.15.0, sept sur la barrière de pions et six sur le roque, sans `sorryAx` (axiomes usuels propext, Classical.choice, Quot.sound). Les lemmes privés sous-jacents sont couverts par l'audit des conclusions. Les résultats restent relatifs au modèle.

### Barrière de pions et positions mortes

`WallBoard` fixe les huit pions (a4/c4/e4/g4 blancs, a5/c5/e5/g5 noirs), n'autorise que des rois du bon côté ailleurs ; `WallState` impose également l'absence de double pas antérieur. Les pions se bloquent frontalement, aucune diagonale de capture n'est accessible, les cases intermédiaires sont contrôlées par les pions adverses. Les rois restent confinés dans les trois rangées de leur côté. `wall_closed`, `wall_dead`, `wall960_closed`, `wall960_dead` prouvent la fermeture et l'impossibilité du mat sur toutes les trajectoires abstraites, orthodoxes et Chess960. Les états du prédicat ne sont pas tous supposés historiquement valides ; si un mat était atteint, son prédicat exige l'unicité des rois, qui permet de démontrer leur sécurité. L'exemple `wallExample` a exactement deux rois et huit pions, `7k/8/8/p1p1p1p1/P1P1P1P1/8/8/7K w - - 0 1`. `wallExample_wall`, `wallExample_dead`, `wallExample_move` sont prouvés. Le mouvement h1–g1 appartient à la relation abstraite, mais l'historique de partie ne peut être prolongé après une position morte. Pas de preuve de rétroaccessibilité de cette FEN, ni de décideur universel des positions mortes.

### Roque et audit normatif

`attacked_put_target_iff` prouve l'invariance du contrôle par changement de contenu de la case visée ; `orthodox_transit_attack_iff` justifie la convention de transit. `orthodox_paths_clear_iff`, `orthodox_castleBoard_eq`, `orthodox_path_safe_iff`, `orthodox_castle_iff_960` établissent l'équivalence des roques orthodoxes et Chess960 aux origines standard. Le dernier théorème concerne tous les états représentés. La matrice `validation/AUDIT_FIDE_2023_v0.18.md` couvre le périmètre mécanique des articles 1, 2, 3, 5, 9 et directives II (ainsi que la possibilité de mat pertinente pour 5.1.2/6.9) ; elle distingue la règle, sa représentation, les preuves, l'oracle et les exclusions. Inspection des conventions d'occupation de python-chess 1.11.2. L'équivalence interne et les tests n'établissent pas une fidélité universelle FIDE, notamment pour l'interprétation de tous les cas de sécurité Chess960.

### Validation et reproduction

- Build incrémental 562/562, 561 réutilisés et `WallProofs` compilé (6,24 s) ; treize nouveaux théorèmes audités. Les douze audits/tests Lean de `validate.sh` ont été exécutés séparément et réussis.
- Les cinq rapports historiques sont reproduits octet pour octet : contrôles (172032 couples et 960 rangées), coups (4689 transitions, 198 positions, 253 roques), compteur (273 demi-coups), répétitions (133 positions), exemples terminaux (7 contrôles). Le nouveau script `oracle_castle_wall.py` compare 742 positions (30 orthodoxes, 712 Chess960), soit 1484 décisions de roque et 798 autorisations, aucune divergence. Le premier lancement a dépassé la limite outil ; les lots complets de la même exécution ont été repris, les lots incomplets recalculés, tous les identifiants et résultats comparés. La région de pions est parcourue indépendamment par python-chess : 2304 états (deux variantes, deux traits, 24 x 24 positions des rois) et 12480 transitions, aucune sortie de région ni échec, aucune position reconnue par `is_insufficient_material`. Ceci ne signifie pas que python-chess décide DeadPosition : le certificat Lean est distinct.
- `validate.sh` intègre désormais `WallProofs`, l'oracle des roques/barrière et le contrôle terminal de v0.17. La commande globale modifiée n'a pas été exécutée d'un seul tenant ; chaque composant a été validé séparément. Voir `validation/build_v0.18.txt`, `validation/validate_v0.18.txt`, `validation/new_axioms_v0.18.txt`, `validation/castle_wall_results.json`, `validation/castle_corpus.json`, `validation/CastleOracleGenerated.lean` et `validation/castle_raw.txt`. Rejeu à partir de la reconstruction v0.13 et des caches v0.17, non d'un environnement vierge. Le numéro de version Lake est aligné sur 0.18.0 ; le build Lake standard n'a pas encore été testé.

### Prochaine reprise (v0.19)

1. Consolider le point d'entrée de bibliothèque pour exposer de façon simple les définitions et théorèmes qualifiés, sans dupliquer les définitions ni intégrer l'oracle externe au noyau.
2. Qualifier `lake build` avec Lean/Mathlib verrouillés et le fournisseur Chess.lean. Vérifier les dépendances, imports, erreurs de compilation, licences et provenance.
3. Revue indépendante de la matrice normative, traiter les écarts éventuels de sémantique du roque Chess960, des historiques et fins, puis audit final sans `sorryAx`. Pas d'exigence artificielle de classification algorithmique de toutes les positions mortes en phase A.
4. G-REPRO : reconstruire une seconde fois depuis le ZIP final et les 13 archives, exécuter la commande globale et contrôler les références ; documenter Linux/WSL2, limites et installation reproductible sur la machine utilisateur.

La v0.18 demeure candidate. Les sections suivantes sont historiques ; les obligations de barrière citées dans l'état v0.17 sont désormais résolues pour la famille définie, pas pour toutes les formes de blocage. Aucune modification du périmètre validé.

---

# Chesslib Mechanics — v0.17 (candidate)

## État courant — 2 décembre 2026

M01–M09, D1–D6, phase A mécanique exclusivement et G-REPRO maintenus. Les huit modules de production (251 théorèmes) et le fournisseur Chess.lean restent strictement identiques à v0.16. Aucune nouvelle dépendance. Le nouveau module auxiliaire `validation/DeadPositionProofs.lean` contient 14 théorèmes publics audités avec Lean 4.15.0 ; aucun sorryAx, uniquement propext, Classical.choice et Quot.sound. Les lemmes privés sont couverts par les dépendances des conclusions publiques.

### Résultats nouveaux

- `BishopsOn` : uniquement rois et fous sur des cases d'une même parité. `LoneKnight` : uniquement rois et au plus un cavalier total. Les deux prédicats sont fermés par les effets matériels, y compris les captures, sans promotion possible ; l'absence de tour exclut le roque. Les certificats `bishopsOn_dead`, `loneKnight_dead`, `bishopsOn960_dead`, `loneKnight960_dead` démontrent l'impossibilité de mat pour les deux couleurs sur toute trajectoire abstraite, sous l'hypothèse `Safe` pour le roi hors trait (qui inclut son unicité). Si un mat était atteint, l'autre roi serait unique aussi. La preuve construit une fuite orthogonale hors de portée du roi adverse. Les fous conservent la parité, le cavalier change de parité à chaque saut. Le certificat n'est pas une caractérisation exhaustive de DeadPosition ni un décideur de toutes les positions mortes.
- `two_knights_mate`, `two_knights_not_dead`, `two_knights_mate_step`, `two_knights_mate_possible` : mat synthétique à deux cavaliers (Ra8 noir, Rc7 blanc, Cc6 et Cb6 blancs), et coup légal Cd5-b6# menant à ce mat.
- `branch_capture_legal`, `branch_cooperate_legal`, `branch_mate_legal`, `branch_capture_dead`, `branch_mate_checkmate`, `possible_with_dead_reply` : FEN initiale `2N5/kN6/8/8/K7/8/8/8 b - - 0 1`. Le choix noir Ra7xb7 laisse deux rois et un cavalier, position morte ; Ra7-a6 permet Cb7-c5#. Les deux suites sont vérifiées par les relations de production. Le mat blanc est donc possible mais aucune stratégie blanche ne peut garantir le mat contre toutes les réponses légales depuis cet état, puisque les Noirs au trait peuvent choisir la branche morte. Le théorème formel énonce la possibilité de mat et l'existence d'une réponse légale vers une position morte, sans introduire de sémantique de stratégie. Aucune rétroaccessibilité des exemples synthétiques n'est affirmée.
- `validation/terminal_examples.py` contrôle indépendamment sept cas avec python-chess 1.11.2 ; les quatre configurations de matériel insuffisant, le mat à deux cavaliers et les deux branches de l'exemple concordent avec les résultats attendus. `is_insufficient_material()` ne décide pas toutes les positions mortes. Le script est un contrôle complémentaire séparé de `validate.sh` ; il a été rejoué deux fois et les JSON sont identiques.

### Validation et reproduction

Build incrémental 561/561 (560 modules réutilisés, `DeadPositionProofs` compilé exit=0 en 7,64 s). Les onze audits/tests Lean inclus dans `validate.sh` sont terminés et sans sorryAx. Rejeu complet `validate.sh` exit=0, `VALIDATION OK` ; les quatre JSON des oracles sont identiques octet pour octet aux références : 172032 couples source-destination et 960 rangées Chess960 ; 4689 transitions sur 198 positions dont 253 roques ; 273 demi-coups ; 133 positions de répétition. Le dernier rejeu interrompu en v0.16 est désormais remplacé par ce rejeu réussi en v0.17. Aucun nouveau résultat d'accessibilité historique n'est revendiqué. Voir `validation/build_v0.17.txt`, `validation/build_status_v0.17.json`, `validation/new_axioms_v0.17.txt`, `validation/validate_v0.17.txt`, `validation/terminal_examples_results.json`.

### Prochaine reprise (v0.18)

1. Certificat concret de position morte par barrière de pions bloqués, avec mouvements de roi encore possibles ; ne pas assimiler matériel insuffisant à position morte.
2. Qualification normative exhaustive des roques et traçabilité FIDE 2023 du périmètre mécanique ; traiter les divergences comme anomalies, pas en ajoutant des hypothèses qui cachent les défauts.
3. Consolidation du point d'entrée de production/qualification, build Lake standard, et G-REPRO (ZIP final depuis un second environnement vierge, WSL2 non encore testé).

La classification exhaustive/algorithmique des positions mortes n'est pas démontrée. La version demeure candidate. Les sections suivantes sont des états historiques, non l'état courant.

---

# Chesslib Mechanics — v0.12 (candidate)

## Validation différentielle des transitions

M01–M09, D1–D6 et le périmètre mécanique orthodoxe/Chess960 sont maintenus. Les huit modules de production et les sources Chess.lean sont strictement identiques à v0.11 ; les 251 théorèmes de production conservent leur dernier audit v0.10. La v0.12 ajoute un adaptateur de validation exécutable, **non encore certifié dans son ensemble** par une équivalence avec `LegalStep`/`LegalStep960`. Il ne constitue ni un moteur de jeu de production ni une preuve de conformité exhaustive FIDE.

`validation/OracleMoves.lean` emploie les prédicats Lean existants (géométrie, obstacles, contrôle, sécurité, témoin en passant, roque Chess960) via des instances de décidabilité et calcule les effets matériels et les métadonnées de chaque coup. Il énumère les sources occupées du joueur au trait, les destinations, les choix de promotion nécessaires, les prises en passant candidates et les deux roques. Les représentations de sortie sont normalisées en chaînes ; le script Python ne fournit pas les coups attendus à Lean. Les origines Chess960 sont conservées depuis la position initiale des trajectoires, et explicites pour les positions synthétiques.

- 198 positions valides selon python-chess 1.11.2 : 35 prélevées dans cinq trajectoires déterministes, 11 cas spéciaux et 152 positions synthétiques Chess960 (56 triplets d'origines par couleur, plus 40 positions avec attaque supplémentaire). La validité de l'oracle n'est pas une preuve d'accessibilité depuis une partie FIDE.
- 18 orthodoxes, 180 Chess960. 4 689 transitions comparées, dont 253 roques, 16 promotions et 2 prises en passant ; neuf positions en échec, un mat et un pat. Comparaison des enregistrements complets (ensemble de coups, échiquier, quatre droits, double pas et trait) et du statut d'échec. Mat et pat se lisent sur l'absence de coups et le statut d'échec ; les prédicats relationnels terminaux ne sont pas directement décidés par cet adaptateur.
- Aucun écart observé. 25 lots Lean, tous réussis. Rejeu dans un second répertoire : corpus et sorties brutes identiques.
- Quatre lemmes de l'adaptateur sont vérifiés sans `sorryAx` : `enemy_iff`, `ep_iff`, `promote_iff`, `nextDouble_iff`. Les trois premiers dans OracleMoves, le dernier dans OracleMoveProofs. Les preuves sont distinctes du compte de 251 théorèmes de production.

## Rejeu

Avec Lean 4.15.0 et les `.olean` des dépendances et de Mechanics déjà disponibles, ainsi que python-chess 1.11.2 sur PYTHONPATH (voir ENVIRONNEMENT.md) :

```bash
WORKERS=5 BATCH_SIZE=8 bash validation/replay_moves.sh ./resultats-moves
```

Le script compile les deux modules auxiliaires, génère le corpus et les lots Lean et s'arrête en cas de compilation en erreur, sortie manquante ou divergence. Le rapport et les données de référence figurent dans `validation/move_results.json`, `move_corpus.json`, `move_lean_raw.txt`, `MoveOracleGenerated.lean`, `move_replay.txt` et `move_repro_check.txt`. Audit des quatre lemmes : `move_axioms.txt`. Aucun `.olean` ni code python-chess n'est redistribué.

## Obligations restantes

1. Démontrer correction et complétude de l'adaptateur vis-à-vis des transitions relationnelles ; vérifier la couverture de l'énumération et la conversion des métadonnées, puis les historiques/répétitions/compteurs sur des trajectoires indépendantes. La validation de positions mortes par python-chess doit être limitée à son détecteur d'insuffisance matérielle, qui ne décide pas toutes les positions mortes FIDE.
2. Clore les obligations Chess960 (dédoublonnage formel, domaine local, sécurité du roque), les certificats de positions mortes et la traçabilité normative. Qualifier les autres sources scientifiques seulement pour les besoins non couverts, conformément au principe de réutilisation maximale.
3. G-REPRO : scripts de reconstruction depuis les archives, installation sur Linux/WSL2, build Lake standard et reconstruction vierge complète. Le rejeu testé de v0.12 ne lève pas cette porte.

---

## Historique des versions (états antérieurs, non actuels)
# Chesslib / Mechanics — v0.10

28 novembre 2026 — **candidat compilé : conditions terminales et certificats d'impossibilité du mat**. M01–M09 = D,D,D,D,C,C,C,B,D ; D1–D6 maintenues ; phase A, mécanique seulement. v0.9 et précédentes conservées.

## Résultats

- 22 nouveaux théorèmes de production : 11 dans `Article5Candidate.lean` et 11 dans `Chess960Candidate.lean`. Aucun changement des définitions mécaniques ; aucun nouveau module de production ni dépendance externe. Six autres modules et sources Chess.lean inchangés.
- Sous unicité des rois, `inCheck_iff_not_safe` relie l'échec orthodoxe à l'absence de sécurité. `no_move_iff_mate_or_pat` et sa version Chess960 caractérisent les positions sans coup légal par le mat ou le pat. `no_move_reachable_eq` et sa version Chess960 montrent qu'une trajectoire issue d'un état sans coup légal ne peut atteindre un état différent. Le pat satisfait la définition de position morte par impossibilité de mat ; cela ne confond pas les qualifications normatives FIDE 5.2.1 et 5.2.2. Un mat réalisé exclut le caractère mort, y compris en Chess960.
- `mate_possible_predecessor` / `mate960_possible_predecessor` : une suite abstraite suivie d'une suite menant au mat fournit un témoin de possibilité du mat. `dead_reachable` et `dead960_reachable` établissent l'invariance de la propriété de position morte dans toute trajectoire abstraite.
- `no_mate_iff_closed_certificate` et `no_mate960_iff_closed_certificate` : l'impossibilité d'un mat de couleur donnée équivaut à l'existence d'une région contenant l'état initial, fermée sous tous les coups légaux et disjointe du mat de cette couleur. Le sens nécessaire utilise la région des états accessibles ; il ne construit pas un certificat exécutable ni une procédure de décision.
- `KingsOnly` : toute pièce présente est un roi. `king_geometry_symm`, `kingsOnly_not_check`, `material_preserves_kingsOnly` prouvent la symétrie du contrôle royal, l'absence d'échec si le roi hors trait est en sécurité, et la conservation du matériel exclusivement royal. `kingsOnly_dead` exclut toutes les trajectoires vers un mat sous ces hypothèses ; `kingsOnly960_dead` requiert en plus l'unicité des rois et réutilise les effets ordinaires et en passant, en excluant les roques par absence de tour. La formulation orthodoxe ne suppose pas l'unicité du roi au trait ; les applications aux positions localement valides satisfont naturellement cette condition.
- `validation/TerminalTests.lean` : 9 théorèmes nommés et 3 exemples anonymes. Mat avec roi noir a8, roi blanc c6, dame blanche b7 ; pat avec dame c7 ; deux rois seuls a8/h1, position morte avec mouvement abstrait h1–g1 démontré légal. Les exemples sont artificiels, sans preuve d'accessibilité depuis l'état initial. Le témoin de possibilité de mat est un mat déjà réalisé, donc une trajectoire de longueur zéro. Les preuves de non-existence de coup traitent les trois catégories de coups.

## Vérification effective

Lean 4.15.0, compilation directe des huit sources consolidées dans `/tmp/mech10_olean` avec les dépendances locales compilées : 8/8, codes retour 0. Audit de 251 théorèmes nommés de production (229 + 22) et 9 théorèmes nommés de validation : seuls `propext`, `Classical.choice` et `Quot.sound` ; aucun `sorryAx` ni `Lean.ofReduceBool`. Les 3 exemples anonymes terminaux et les 11 exemples temporels antérieurs sont acceptés. Journaux `validation/recompile_v0.10.txt`, `validation/axioms_v0.10.txt`, `validation/terminal_tests_v0.10.txt`, `validation/temporal_regression_v0.10.txt`. Le script `validation/recompile_v0.10.sh` utilise les chemins locaux, à adapter si nécessaire. Build Lake standard non qualifié.

## Limites et suite

Les certificats matériels K+B/K, K+N/K, fous de même couleur et positions mortes avec pièces bloquées ne sont pas encore établis. Pas de procédure de décision générale, ni de preuve d'un mat possible par une suite non vide dans cette livraison. Pas de preuve de stratégie ou de mat forcé (hors périmètre). Les obligations Chess960 v0.8, l'unicité du compteur, la fidélité normative exhaustive FIDE 2023, les fonctions exécutables reliées aux relations, le build Lake standard et l'oracle indépendant restent ouverts. Prochaine tranche indicative v0.11 : validation indépendante et contre-exemples. Le module Python `chess` n'est pas installé dans l'environnement actuel ; l'oracle devra être acquis avant la comparaison effective. Référentiel officiel : https://handbook.fide.com/chapter/E012023 (art. 1.4, 5.1.1, 5.2.1–2).

## Historique conservé — v0.9 et antérieures

# Chesslib / Mechanics — v0.9

28 novembre 2026 — **candidat compilé : propriétés temporelles orthodoxes et Chess960 démontrées**. M01–M09 = D,D,D,D,C,C,C,B,D ; D1–D6 maintenues ; phase A, mécanique seulement. v0.8 et précédentes conservées.

## Changements et résultats

- 34 théorèmes nouveaux dans `Article9Candidate.lean`, 27 dans `Chess960Candidate.lean`, 61 au total. Aucun changement des définitions mécaniques ; aucun nouveau module de production ni nouvelle dépendance externe. Un import interne `ArticleOneTwoCandidate` réutilise les exemples et le lemme `ep_without_double`. Les six autres modules et le dépôt Chess.lean sont identiques à v0.8.
- FIDE 9.2.3 : `nonEP_legal_unchanged_double` prouve que la métadonnée du double pas ne change pas les coups ordinaires et les roques. `repetition_same_legal_moves` et `repetition_iff_same_moves` établissent la caractérisation de la répétition orthodoxe par disposition, trait, droits historiques et ensemble des coups légaux. Ce n'est pas une preuve indépendante de la fidélité exhaustive de `LegalStep` aux règles FIDE. En Chess960 : symétrie et transitivité de `RepetitionEquivalent960`, origine historique commune et comparaison des droits conservés ; l'équivalence complète par l'ensemble des coups reste à démontrer.
- FIDE 9.2.3.1–2 : différence de droits ou de prise en passant légale implique non-équivalence ; `ep_example_not_repetition` démontre le cas où e5–d6 est réellement légal. `unavailable_ep_repetition` établit l'équivalence à une copie sans double pas lorsqu'aucune prise en passant n'est légale. Les tests démontrent deux cas concrets d'équivalence : après e2–e4 sans pion noir capable de prendre, et lorsque la seule prise candidate exposerait le roi par clouage.
- FIDE 9.2, 9.6.1 : comptage borné par la longueur de l'historique, invariance par équivalence, ajout d'une occurrence et distinction des états consécutifs orthodoxes. `prospective_threefold_iff` et `prospective960_threefold_iff` caractérisent le seuil prospectif : un coup légal vers une classe déjà rencontrée au moins deux fois. Le compteur est non calculable au sens de Lean (`Classical`), et aucune procédure décisionnelle certifiée n'est revendiquée.
- FIDE 9.3 et 9.6.2 : réutilisation du compteur des demi-coups pour le Chess960 ; remise à zéro par pion (promotion comprise), capture et en passant ; incrément par roque. `prospective_fifty_iff` et `prospective960_fifty_iff` caractérisent le seuil prospectif par un coup légal sans remise à zéro et au moins 99 demi-coups précédents. Les bornes 100 et 150 concernent les demi-coups, soit 50 et 75 coups par joueur. Les procédures de réclamation restent hors périmètre.
- `history_reachable`, `history_member_reaches`, `history_quiet_bound` et analogues Chess960 : origine valide, accessibilité, tête courante et borne du compteur par le nombre de coups. Constance des origines Chess960 le long de l'historique. `GameHistory` / `GameHistory960` impliquent les historiques abstraits correspondants ; `gameHistory_prior_nonterminal` et `gameHistory960_prior_nonterminal` certifient que chaque état antérieur était non terminal avec son vrai suffixe et un compteur compatible avec l'historique. Les lemmes n'établissent pas ici l'unicité du compteur à partir de la seule liste d'états.
- `gameHistory_quiet_le`, `gameHistory_all_occurrences_le` et analogues Chess960 établissent pour tout historique respectant l'arrêt intrinsèque les bornes 150 demi-coups et cinq occurrences de n'importe quelle classe de répétition. Les bornes strictes 150 et cinq valent avant la fin. Le mat exclut la nulle automatique dans les deux variantes. Ces résultats sont conditionnels aux définitions d'arrêt ; l'existence d'historiques atteignant précisément ces seuils n'est pas démontrée ici.

## Vérification effective

Lean 4.15.0, compilation directe à partir des huit sources consolidées avec les dépendances .olean locales : huit modules, huit codes retour 0. `validation/TemporalTests.lean` : 11 exemples anonymes acceptés (quatre seuils de demi-coups, quatre seuils de répétition sur listes synthétiques, deux cas de prise en passant et un test prospectif). Les listes synthétiques ne sont pas revendiquées comme atteignables. Audit des 229 théorèmes nommés (168 précédents + 61 nouveaux) : aucune dépendance à `sorryAx`, `Lean.ofReduceBool` ou axiome propre ; seuls `propext`, `Classical.choice` et `Quot.sound`. Voir `validation/recompile_v0.9.txt`, `validation/axioms_v0.9.txt`, `validation/recompile_v0.9.sh` et `validation/AxiomCheck.lean`. Build Lake standard non qualifié. Sources et licence de Chess.lean conservées. Le script de reproduction nécessite les dépendances .olean locales déjà construites.

## Limites et suite

Les propriétés temporelles sont démontrées dans le modèle relationnel, pas sa fidélité normative exhaustive. Restent notamment la qualification complète des fins (mat, pat, position morte et mat possible), l'unicité éventuelle du compteur, les témoins de longues trajectoires atteignant les seuils, la décision exécutable reliée aux relations, les obligations Chess960 laissées ouvertes en v0.8 (cardinalité formelle, domaine local, sécurité du roque), python-chess comme oracle indépendant et le build Lake. Prochaine tranche indicative v0.10 : conditions terminales intrinsèques. Référentiel officiel : https://handbook.fide.com/chapter/E012023 (art. 9.2, 9.3, 9.6 consultés).

## Historique conservé — v0.8 et antérieures

# Chesslib / Mechanics — v0.8

28 novembre 2026 — **candidat compilé ; énumération Chess960 valide et complète au sens relationnel, invariants du roque et des droits historiques démontrés**. M01–M09 = D,D,D,D,C,C,C,B,D ; D1–D6 maintenues ; phase A exclusivement. Mécanique orthodoxe et Chess960 ; commentaires français, simplicité, réemploi maximal. v0.7 et RC1 préservées.

## Résultats nouveaux

38 théorèmes ajoutés à `Lean/Chess960Candidate.lean` ; les sept autres modules et les fichiers amont Chess.lean sont identiques à la v0.7. Aucun changement aux définitions normatives candidates existantes. Import interne supplémentaire de `ArticleOneTwoCandidate` pour réutiliser les preuves de sécurité et de localisation des rois. Pas de dépendance externe nouvelle.

- FIDE 2023, directives II.2 : `backRankCodes` énumère le fou de colonne paire, celui de colonne impaire, la dame, les deux cavaliers dans l'ordre croissant, puis place tour-roi-tour sur les trois colonnes libres. `backRankCodes_length` prouve la longueur 960 par `decide` dans le noyau. `codesForBishop_valid` vérifie les codes par blocs de colonne ; `rankOfCode_valid` et `enumeratedRanks_sound` relient ces contrôles à `ValidBackRank`. `eight_files_cover` et `remainingFiles_rooks_king` utilisent Mathlib ; `backRankCodes_complete` démontre que toute rangée valide est représentée dans l'énumération, en ordonnant les cavaliers et en distinguant les fous par parité. `validBackRank_iff_enumerated` assemble les deux sens. `validBackRank_has_initial` construit un état initial pour toute rangée valide. Les deux `#eval` donnent 960 entrées et 960 rangées distinctes après conversion en Finset. **Le nombre de rangées distinctes est un résultat de calcul, pas encore un théorème de cardinalité de l'ensemble des rangées valides.** Les tentatives de preuve d'absence de doublons par `decide` direct ou par tri ont échoué (temps de réduction ou réduction bloquée). Aucun `native_decide` n'a été employé.
- FIDE II.3.2 et II.3.2.6–7 : `castle_board_targets` et `castle_board_other` établissent les effets matériels sur les destinations et les cases extérieures. `castle_board_preserves_kings` établit l'unicité des rois indépendamment de la sécurité finale ; `castle_board_count` conserve exactement chaque effectif par couleur et type à partir de `pieceCount_put_balance`, avec les origines distinctes, les deux pièces d'origine et les segments libres. `castle_board_preserves_budget` en découle. Les quatre formes sont testées par `test_castle_mode` et `test960_castle_legal` : petits roques blancs, double déplacement, permutation, roi seul, tour seule. Le roi noir est isolé en b8 ; les exemples ne revendiquent pas une accessibilité depuis une position initiale. Ils ne qualifient pas à eux seuls les attaques de transit pour toutes les positions. La convention `KingPathSafe` reste candidate et inchangée.
- FIDE II.3.1 et article 3.8.2 : `legal960_origin` et `reachable960_origin` établissent la constance des origines ; `legal960_rights_monotone` et `reachable960_rights_monotone` établissent l'irréversibilité des droits. `legal960_rightsCoherent` prouve la conservation matérielle des pièces requises pour les droits conservés dans les trois catégories de coups ; `fromStart960_rightsCoherent` généralise aux positions atteignables depuis une origine valide. L'invariance complète de `LocalDomain960` n'est pas encore démontrée.

## Vérification effective

Lean 4.15.0, compilation directe `lean -o` des huit modules, code retour 0 pour chacun. Le module Chess960 consolidé a nécessité une exécution plus longue que le délai de deux tentatives initiales ; la dernière exécution a terminé avec un code retour 0. `Mechanics.lean` a été compilé ensuite avec le nouvel objet. Audit de 168 noms distincts (`#print axioms`) : seuls `propext`, `Classical.choice` et `Quot.sound`, aucune dépendance à `sorryAx`. Voir `validation/recompile_v0.8.txt` et `validation/axioms_v0.8.txt`. `validation/recompile_v0.8.sh` reprend le script direct de la v0.7 avec l'audit actualisé. Les dépendances précompilées doivent être disponibles ; `lake build` standard n'est toujours pas qualifié.

## Limites et suite

La fidélité normative globale (notamment sécurité de transit Chess960 dans des cas adverses), l'invariance complète du domaine Chess960, la cardinalité formelle sans doublons, la validation différentielle python-chess, les historiques et fins mécaniques restent à compléter. Les cas artificiels n'établissent pas à eux seuls l'accessibilité. Prochaine tranche : historiques, répétitions et compteurs, en conservant ces obligations ouvertes. Référentiel officiel : https://handbook.fide.com/chapter/E012023 (directives II.2–II.3, consultées pour cette tranche).

## Historique conservé — v0.7 et antérieures

# Chesslib / Mechanics — v0.7

28 novembre 2026 — **candidat compilé ; invariants orthodoxes du domaine local démontrés**. M01–M09 = D,D,D,D,C,C,C,B,D ; D1–D6 maintenues ; phase A exclusivement. Mécanique orthodoxe et Chess960 ; commentaires français, simplicité, réemploi maximal. v0.6 et RC1 préservées.

## Résultats scientifiques nouveaux

38 théorèmes ajoutés dans `Lean/ArticleOneThreeAudit_v026.lean`. Aucun nouveau module ni aucune nouvelle dépendance externe. Les définitions des règles et de `LocalDomain` sont inchangées. Un import interne d'`ArticleOneTwoCandidate` réutilise les preuves de sécurité et d'unicité initiales. Les preuves réutilisent les lemmes v0.5/v0.6, la représentation de Chess.lean et les Finset de Mathlib.

- FIDE 3.7 : aucune pièce de type pion sur les rangées terminales après un effet matériel orthodoxe, par analyse des coups ordinaires, de la prise en passant et du roque. `orthodox_pawnRanks` établit l'invariant depuis l'origine.
- FIDE 3.7.3 : `legal_preserves_double` démontre la cohérence complète de la métadonnée du dernier double pas lorsque celle-ci existe (couleur, rangée source, amplitude, colonne, source vide, destination occupée par le pion, chemin libre). Ne suppose pas l'invariant précédent.
- FIDE 3.8.2 : `material_preserves_rightHomes`, `legal_preserves_rightsCoherent` et `reachable_rightsCoherent` établissent qu'un droit conservé reste matériellement compatible avec le roi et la tour sur leurs cases d'origine. L'irréversibilité des droits était démontrée en v0.6 ; la cohérence matérielle n'est pas en soi une preuve de l'identité historique des pièces.
- FIDE 3.7.3.3–5 : `pieceCount_put_balance` établit la variation exacte d'un effectif par mise à jour d'une case. `pieceCount_relocate_balance` traite le déplacement et la capture. `material_preserves_budget` établit la conservation de la borne du budget de promotion pour les deux couleurs et pour chacun des trois constructeurs de `MaterialStep`. Le budget compte les pions et les surplus au-delà de l'inventaire initial ; ce n'est pas un historique des promotions individuelles. `initial_promotionBudget` vérifie la borne sur les deux couleurs.
- FIDE 3.10.3 : `initial_localDomain`, `legal_preserves_localDomain`, `orthodox_reachable_localDomain`, `domainStep_iff_legal`, `domainReachable_iff_orthodox` démontrent l'invariance du domaine local et l'équivalence entre les deux relations d'accessibilité définies par le projet. L'équivalence ne signifie ni que toute position localement valide est atteignable, ni que le modèle relationnel est déjà démontré fidèle à la FIDE. Le domaine de sortie est une conclusion, pas une hypothèse. La sécurité du roi du joueur est, en revanche, une condition constitutive de `LegalStep`, et non une propriété de tous les effets matériels.

## Vérification effective

Lean 4.15.0 ; recompilation directe des huit modules, avec les dépendances .olean locales : 8/8 retours 0. 130 théorèmes nommés audités (92 antérieurs, 38 nouveaux), aucune dépendance à `sorryAx` ou à un axiome propre au projet ; seulement `propext`, `Classical.choice`, `Quot.sound`. Journaux : `validation/recompile_v0.7.txt`, `validation/axioms_v0.7.txt`. Rejouer avec `validation/recompile_v0.7.sh`, en renseignant LEAN_BIN et DEPS_PATH. `lake build` standard non qualifié ; le graphe de dépendances locales précédemment compilées reste utilisé.

## Suite prioritaire

1. Chess960 : qualification des 960 configurations initiales, roques avec recouvrement des cases, droits d'origine et invariants adaptés au Chess960 (ne pas transposer directement les invariants orthodoxes aux tours et rois non orthodoxes).
2. Cas spéciaux encore manquants, notamment témoins noirs et cas de roque Chess960 où le roi ou la tour ne change pas de case.
3. Historique, répétitions, compteurs et conditions terminales ; possibilité du mat et positions mortes, sans confusion avec le mat forcé.
4. Qualification normative, validation indépendante python-chess, traçabilité mécanique FIDE 2023 et build Lake reproductible. Les autres piliers restent à qualifier proportionnellement aux lacunes. Pas de v1.0 avant qualification.

## Historique conservé — v0.6 et antérieures

# Chesslib / Mechanics — v0.6

28 novembre 2026 — **candidat compilé, qualification mécanique partielle**. M01–M09 = D,D,D,D,C,C,C,B,D et D1–D6 maintenues. Phase A exclusivement ; mécanique orthodoxe et Chess960 ; réutilisation maximale, commentaires français et architecture simple. RC1 et v0.5 conservées.

## Résultats nouveaux (FIDE 3.7, 3.8)

- `Article3Candidate.lean` : extraction du lemme commun `relocation_preserves_unique_kings` à partir de la preuve v0.5 (sans modification de l'énoncé de `ordinary_preserves_unique_kings`). Preuves de conservation des rois par suppression d'une pièce non royale, en passant, roque orthodoxe et, par analyse des trois constructeurs de `MaterialStep`, tout effet matériel orthodoxe. Aucune hypothèse d'unicité à l'arrivée. Géométrie des quatre cas couleur/aile du roque orthodoxe, perte des deux droits après un roque, irréversibilité de tout droit de roque le long d'une trajectoire `Reachable`.
- `ArticleOneTwoCandidate.lean` : quatre promotions possibles sur la rangée finale (pour les deux couleurs), promotion obligatoire et interdiction hors rangée finale, quatre transitions légales de promotion avec capture sur une position blanche artificielle, prise en passant e5–d6 légale et effets matériels sur les trois cases (trois nouveaux exemples), impossibilité sans métadonnée du dernier double pas, impossibilité si la prise expose le roi, petit et grand roques blancs légaux sur une position artificielle, obstruction du roque initial, absence de droit, transit attaqué. Les positions artificielles ne sont pas déclarées atteignables. Les deux roques noirs ne font pas encore l'objet de témoins complets ; leur géométrie et la conservation des rois sont couvertes par les théorèmes généraux.
- Aucun changement des définitions mécaniques ni du graphe d'import ; huit modules, sources de Chess.lean intactes, aucune nouvelle dépendance. La preuve commune est réutilisée sans dupliquer sa logique.

## Validation effective

Recompilation des huit modules par `lean -o`, Lean 4.15.0, sur les dépendances .olean locales précédemment compilées. Les huit retours sont 0. `validation/recompile_v0.6.sh` rejoue la compilation sur ces dépendances ; `validation/recompile_v0.6.txt` en conserve les sorties. `validation/AxiomCheck.lean` audite les 92 théorèmes nommés (60 anciens, 32 nouveaux ; 9 dans Article3 et 23 dans ArticleOneTwo) ; `validation/axioms_v0.6.txt` contient les 92 résultats, aucune dépendance à sorryAx ou axiome spécifique au projet. Les seuls axiomes apparaissant sont propext, Classical.choice, Quot.sound. Trois nouveaux exemples anonymes vérifient les cases modifiées par l'en passant. Ce n'est pas un build Lake standard ni une preuve de fidélité intégrale aux règles FIDE.

## Suite prioritaire

Invariance historique de `LocalDomain`, notamment droits d'origine (capture de tour, retour sur la case), `DoubleCoherent`, rangées de pions et budget de promotion ; correspondance et non-vacuité du domaine local et des trajectoires. Compléter les effets exacts des coups spéciaux, autres cas négatifs, témoins noirs et promotions sans capture ; Chess960 (960 configurations, roques avec recouvrement des cases et droits d'origine) ; répétitions, compteurs et conditions terminales, impossibilité du mat, oracle python-chess indépendant. Qualification des autres piliers seulement en fonction des besoins ; traçabilité mécanique FIDE et build Lake à vérifier. Les théorèmes sur `LegalStep` prouvent des conséquences de ce contrat ; ne pas les confondre avec la fidélité normative. Pas de v1.0 à ce stade.

## Historique préservé

# Chesslib / Mechanics — v0.5

28 novembre 2026 — **candidat compilé, non qualifié intégralement**. M01–M09 = D,D,D,D,C,C,C,B,D et D1–D6 maintenues. Phase A, mécanique orthodoxe et Chess960 uniquement. Simplicité, réemploi maximal et commentaires français. RC1 et v0.4 préservées.

## Changements

Deux modules existants enrichis, sans changer la sémantique de référence ni ajouter de module Lean :
- `Article3Candidate.lean` : 9 théorèmes nouveaux (alternance des couleurs, effet exact du déplacement, exclusion de capture du roi, conservation de la couleur et du statut de roi lors d’une promotion, unicité des rois conservée par un coup ordinaire). `ordinary_preserves_unique_kings` ne suppose pas l’unicité à l’arrivée ; ses hypothèses sont l’unicité initiale, `OrdinaryShape` et `PromotionResult`.
- `ArticleOneTwoCandidate.lean` : 14 théorèmes nouveaux, dont configuration initiale identique à Chess.lean sur chacune des 64 cases, unicité et sécurité initiales des rois, réduction équivalente de `AttackedBy` à une recherche finie des sources, transition légale e2–e4, clouage absolu (contrôle de d2 et impossibilité de jouer e2–d2). 21 exemples supplémentaires vérifiés au noyau : géométrie des six pièces, obstacles, contrôle du pion sur case vide, double pas et blocage. Les échiquiers artificiels ne sont pas déclarés atteignables.
- `Mechanics.lean` et configuration Lake : version mise à jour. Aucune règle modifiée, aucun nouveau paquet. Les instances de décision sont locales au module de qualification ; aucune promesse de générateur complet. Ressources de réduction ajustées (`maxRecDepth`, `maxHeartbeats`) sans désactiver la vérification.

## Résultats réels

Recompilation directe des huit modules avec Lean 4.15.0, sur les dépendances locales qualifiées en v0.4. Audit de 60 théorèmes nommés (37 anciens + 23 nouveaux) avec `#print axioms` : aucune dépendance à `sorryAx`, uniquement `propext`, `Classical.choice`, `Quot.sound` pour les preuves qui en nécessitent. 21 exemples nouveaux acceptés. Les fichiers `validation/build_v0.5.txt` et `validation/axioms_v0.5.txt` contiennent les sorties réelles. L'audit porte sur les théorèmes nommés du projet, pas sur chaque déclaration du code amont. Le build standard Lake n’a pas été vérifié ; les preuves vérifiées ne prouvent pas à elles seules la fidélité de chaque règle FIDE.

## Reprise

Priorité : preuves indépendantes des effets de prise en passant et roque (unicité, droits, historiques, absence de capture du roi) ; cas limites dont prise en passant exposant le roi et promotion avec capture ; invariance de `LocalDomain` (budget, rangées, droits, double pas), 960 configurations et équivalence normative du roque Chess960. Puis fins, répétitions et possibilité du mat, validation indépendante python-chess, qualification des piliers restants à proportion de leur utilité. Conserver les 8 modules et les sources amont inchangées. Ne pas déclarer la v1.0 avant qualification. Le script de compilation v0.5 permet de reconstruire les 8 modules sur les .olean des dépendances déjà compilées. Pour un environnement neuf, installer les versions exactes du manifeste, reprendre le script historique de v0.4 en adaptant les chemins et vérifier `lake build`.

## Historique conservé — v0.4 et antérieures

# Chesslib / Mechanics — v0.4

**Première compilation réussie des huit modules Lean (candidat scientifique).** Date : 28 novembre 2026. M01–M09 = D,D,D,D,C,C,C,B,D et D1–D6 maintenues. Phase A exclusivement, mécanique orthodoxe et Chess960, commentaires français, réutilisation maximale sans infrastructure supplémentaire. v0.3 et RC1 préservées.

## Modifications

- Remplacement de l'import global Mathlib par `Mathlib.Data.Fintype.Prod` et `Mathlib.Logic.Relation`, suffisants pour les sources actuelles.
- `h1_light` et `a8_light` : dépliage explicite de `LightSquare` et des coordonnées avant `decide`, correction de la synthèse `Decidable`.
- Mise à jour des commentaires de statut et de la version Lake. Aucun affaiblissement d'énoncé, aucun contournement du noyau.
- Utilisation des sources locales de Chess.lean et des dépendances exactes du manifeste Mathlib. L'archive officielle ProofWidgets4 v0.0.48 a fourni les 19 ressources JS manquantes, sans import de ses artefacts Lean précompilés.

## Résultats effectifs

`Mechanics.lean` et ses sept modules internes compilent avec Lean 4.15.0. Le graphe ciblé reconstruit comprend 550 modules (542 dépendances transitives et 8 modules Mechanics), en plus de `Chess.Basic` déjà compilé séparément. Ce résultat a été obtenu par compilation directe `lean -o` et `LEAN_PATH`, non par `lake build`. La totalité de Mathlib n'a pas été reconstruite. Les 37 théorèmes nommés ont été audités par `#print axioms`, sans `sorryAx` ni axiome propre au projet ; seules les dépendances fondamentales `propext`, `Classical.choice`, `Quot.sound` apparaissent. Une compilation réussie n'établit pas que la définition est fidèle à la FIDE.

Les journaux exacts sont dans `validation/` ; `build_resume.py` est le script effectivement employé dans le bac à sable, dont les chemins absolus doivent être adaptés en cas de reprise ailleurs. `AxiomCheck.lean` permet de rejouer l'audit après compilation. Le SHA256SUMS couvre les sources et les journaux. Les archives de dépendances fournies ne sont pas dupliquées dans ce ZIP ; Chess.lean demeure inclus et intact. Avec un environnement connecté, les commandes Lake du README historique restent à essayer, le succès Lake n'étant pas revendiqué ici.

## Reste à faire (mécanique exclusivement)

1. Vérifier la non-vacuité de l'état initial, produire des témoins concrets de transitions et des contre-exemples (dont attaque de case vide par un pion, clouage, prise en passant exposant le roi, promotion et roque).
2. Démontrer les invariants historiques de `LocalDomain` et leur conservation indépendamment des conditions déjà incorporées à `LegalStep`. `legal_preserves_king_safety` et `legal_requires_unique_kings` extraient des conjonctions du contrat, et ne suffisent pas à prouver que les effets matériels préservent les propriétés.
3. Qualifier la sémantique du roque Chess960 et les 960 configurations, les conditions terminales, la répétition et la possibilité du mat, puis établir les correspondances avec le corpus FIDE. Les décisions calculables, lorsque pertinentes, devront être reliées aux relations de référence. python-chess n'a pas encore été utilisé comme oracle indépendant. Les autres piliers restent à qualifier selon le besoin réel.

## Historique (état antérieur, non actuel)

# Chesslib / Mechanics — v0.3

**Candidat non compilé.** Réception et intégration locale de Chess.lean, sans changement de périmètre M01–M09 ni des décisions D1–D6. Les 19 fichiers amont sont inchangés et leur identité Git vérifiée. Voir `UPSTREAM.md`. La configuration Lake déclare désormais Chess comme dépendance locale, mais Mathlib et ses dépendances restent à acquérir. Ajout d'une conversion bornée `Square ↔ Coords` avec énoncé de rétraction et exemple de rejet, non compilés. Pas de prétention de conformité complète.

## Compilation (Lean 4.15.0)

Dans le dossier extrait, avec Elan installé et un accès Internet aux dépendances :

```sh
lake --version
lake update
lake exe cache get
lake build
```

Conserver les sorties et le manifeste. Ne pas confondre un build réussi avec la preuve de fidélité FIDE. Les nouvelles définitions et les preuves de v0.3 restent candidates. La présence du dépôt Chess.lean dans `vendor/` ne prouve pas sa compilation. Le manifeste amont identifie les autres dépendances à qualifier, sans les inclure dans cette archive.

## Continuité v0.2 (historique)

# Chesslib / Mechanics — v0.2

**Candidat non compilé, non qualifié.** M01–M09 : D,D,D,D,C,C,C,B,D ; D1–D6 conservées, phase A uniquement. Orthodoxe et Chess960, règles mécaniques exclusivement. RC1 et Mechanics v0.1 préservés.

## Changements

- Réemploi direct candidat des types `Side` et `Piece`, et de `Side.other` de Chess.lean, via `import Chess.Basic`. La dépendance est déclarée au SHA de commit `4f0c2887128b6c669509df8647fd8c98012e28af`, obtenu via l'API GitHub. La consultation effective de `Chess/Basic.lean` et de la configuration de la branche main indique Lean/Mathlib v4.15.0. Aucun clone ni build n'a réussi : le SHA des blobs consultés n'a pas été revalidé localement. Aucun code tiers recopié dans cette livraison ; dépendance Apache-2.0, [dépôt](https://github.com/dwrensha/Chess.lean).
- Conserver les coordonnées bornées, les droits historiques et la sémantique relationnelle RC1. Chess.lean représente des coordonnées Nat, une position par listes de listes, sans droits de roque. Ses fonctions de déplacement restent candidates à réutilisation : `valid_moves_from_src` ne génère pas le roque, `square_is_threatened` ne reconnaît pas le contrôle d'un pion sur une case vide, et l'en passant nécessite de vérifier son domaine historique. `ForcedWin` comporte une lacune de pat signalée par son auteur et sort du périmètre.
- Chess960 : domaine local candidat, accessibilité depuis une rangée initiale valide, identité pour la répétition avec droits d'origine, historique et compteurs, conditions 3/5 occurrences, 50/75 coups, nulle automatique et conditions prospectives. Réemploi des prédicats de RC1 et du compteur orthodoxe, sans duplication.
- Orthodoxe et Chess960 : distinguer trajectoire abstraite et historique arrêté lors d'une fin intrinsèque ; condition prospective de nulle sans exécution du coup annoncé. Aucune procédure humaine ajoutée.
- Commentaires en français ; nouvelles preuves candidates élémentaires, non compilées.

Référentiel [FIDE 2023](https://handbook.fide.com/chapter/E012023) : articles 1–3, 5, 9.2–9.3, 9.6, directives II. [RC1](https://drive.google.com/drive/folders/1cnJ7I1rBrmD7_DVA5BlGi7Aeu5BRRDuj).

## Limites et reprise

1. Télécharger les sources exactes de Chess.lean au commit indiqué et installer Lean/Lake/Mathlib v4.15.0. `lake update`, `lake exe cache get`, `lake build`. Conserver les logs et le manifeste ; vérifier les dépendances et les licences. L'alias direct est conditionné au build.
2. Démontrer la correspondance des coordonnées bornées et qualifier les fonctions amont avant adoption ; corriger/compléter les règles absentes sans reconstruire inutilement. Comparer avec python-chess externe. Évaluer KRK Isabelle, LeanLTL et Lentil seulement sur un besoin concret ; pas d'infrastructure supplémentaire.
3. Prouver cohérence locale et invariance historique, équivalence du roque orthodoxe et Chess960 aux règles, cardinalité 960, identité des répétitions, décision calculable et équivalence lorsque pertinente. Vérifier la priorité des fins, l'accessibilité et la définition de position morte ; ne pas confondre mat possible et forcé. Ajouter exemples et contre-exemples vérifiés.
4. Audit des axiomes, compilation de tous les modules, traçabilité des fragments mécaniques FIDE. Aucun théorème nouveau n'est certifié, aucune couverture exhaustive revendiquée. Voir `BUILD_STATUS.txt`.

## v0.11 — première tranche de validation externe (candidate)

Sources de production strictement identiques à v0.10, dont les journaux de compilation et d'audit sont conservés. Aucun nouveau théorème de production revendiqué. Python-chess 1.11.2 est un oracle externe non redistribué. Le script `validation/oracle.py` utilise une graine fixe 20261128 ; 35 positions issues de trajectoires de l'oracle (orthodoxes et quatre configurations Chess960), sept positions synthétiques valides selon l'oracle, soit 42 positions. Sur chacune, 64 masques source sont comparés (2688 masques, 172032 couples source/destination représentés, y compris sources vides). Le contrôle est calculé à partir du prédicat `Control` existant, non depuis Chess.lean ou python-chess. La conversion de la représentation et le masque restent un adaptateur de test non certifié formellement. Les ensembles des 960 rangées sont égaux et les 960 rangées calculées sont distinctes ; ce test ne prouve pas `Nodup` dans le noyau Lean. Résultats rejoués à l'identique. Ce n'est pas encore un test exhaustif des coups légaux, des transitions, des répétitions ou des positions mortes. Voir `ENVIRONNEMENT.md` et `validation/environment-lock.json` pour le premier inventaire de reproductibilité et les limites du bootstrap actuel.

# v0.13 — reconstruction indépendante et ponts de validation

- Reconstruction réelle hors ligne depuis les 13 archives verrouillées, 553 modules de la chaîne Mechanics + adaptateurs précédents compilés dans un environnement neuf. OracleHistoryCounter compilé séparément ; le graphe final comprend 554 modules. Aucun cache de session antérieure n'a été utilisé. Compilation isolée de Chess960 après interruption, puis reprise. Voir validation/bootstrap_v0.13.txt, rebuild_v0.13.txt et build_status_v0.13.json.
- Sept nouveaux théorèmes hors production, tous compilés et audités sans sorryAx : voir OracleBridgeCandidate.lean et OracleHistoryCounter.lean, new_axioms_v0.13.txt.
- Test différentiel du compteur : 13 séquences, dont 7 synthétiques, 273 demi-coups, 117 remises à zéro, aucune divergence observée. Le script oracle_history.py utilise une projection exacte des deux cases consultées par Zeroing ; les coups et les compteurs attendus sont issus de python-chess. Cela ne démontre ni la légalité des trajectoires dans Chesslib ni le comptage des répétitions. Les données FEN, le fichier Lean généré et la sortie brute sont conservés.
- Les 8 modules de production restent identiques à v0.12 ; audit AxiomCheck (251 commandes) et tests TemporalTests, TerminalTests, OracleMoveProofs exécutés à nouveau. Les oracles complets v0.11/v0.12 n'ont pas été réexécutés dans cette session.
- Scripts bootstrap.sh, build.sh et validate.sh, documentés dans ENVIRONNEMENT.md. La chaîne complète depuis le ZIP final et Lake standard restent à qualifier. Les équivalences générales de l'adaptateur et les répétitions exécutables restent ouvertes : voir validation/BRIDGE_STATUS.md.

## v0.14 — correspondance exécutable et répétitions

Les huit modules de production restent identiques octet pour octet à v0.13. Deux modules de validation ajoutés, `TransitionProofs.lean` et `RepetitionProofs.lean`, démontrent 29 nouveaux théorèmes (15 + 14). Les résultats s'appliquent aux entrées `Input` de l'adaptateur, avec le drapeau de variante correct ; ils ne supposent pas `LocalDomain`. La correspondance avec `LegalStep`/`LegalStep960` porte sur le plateau, le trait, les droits (équivalence propositionnelle), le dernier double pas et, pour Chess960, les origines. L'énumération filtrée a exactement les mêmes membres que la relation de légalité ; l'absence de doublons et la qualification générale de la sérialisation des transitions restent ouvertes.

Les clés structurelles de répétition comparent les 64 cases, le trait, les quatre droits (et les origines des droits actifs en Chess960), puis les 4096 couples de cases via la légalité effective de la prise en passant. Il ne s'agit pas d'un hachage : aucune collision probabiliste. Les compteurs exécutables sont prouvés égaux aux compteurs classiques pour des listes d'entrées de la variante appropriée. Les performances n'ont pas été optimisées ; cette représentation exhaustive sert de référence. Ni la fidélité normative totale ni la validité historique des listes arbitraires ne découlent de ces théorèmes.

Le nouvel oracle indépendant `oracle_repetition.py` a comparé 133 positions dans 18 cas (7 trajectoires légales d'après python-chess, dont deux positions de départ synthétiques, et 11 paires synthétiques indépendantes), 40 positions orthodoxes et 93 Chess960, avec 26 troisièmes et 5 cinquièmes occurrences, zéro divergence. Pour les trajectoires, les comptages de référence sont en outre vérifiés contre `Board.is_repetition`. Pour les paires synthétiques, on compare les clés et non une histoire de jeu. Aucun code python-chess n'est intégré à la production. Données et sorties dans `validation/repetition_*.{json,txt}`.

`build.sh` et `validate.sh` couvrent désormais les deux nouveaux modules et le nouvel oracle. La reconstruction v0.13 a fourni les dépendances compilées réutilisées dans v0.14 ; ce n'est pas une nouvelle reconstruction vierge. L'audit ciblé des 29 théorèmes a réussi sans sorryAx. G-REPRO, build Lake standard, cardinalité sans doublons Chess960, domaine local complet Chess960 et qualification normative exhaustive restent ouverts. Les décisions M01–M09 et D1–D6 sont maintenues ; cette version reste candidate. Aucun nouveau composant externe.

### Rejeu intégral incrémental effectivement terminé

Le graphe cible est de 558 modules : 554 réutilisés avec vérification des reçus et 4 recompilés (OracleMoveProofs, OracleBridgeCandidate, TransitionProofs, RepetitionProofs). `validate.sh --work /tmp/mech14work` a produit `VALIDATION OK` avec les 4 rapports identiques aux références : 42 positions et 960 rangées pour les contrôles, 198 positions et 4689 transitions pour les coups, 273 demi-coups pour le compteur, 133 positions pour les répétitions. Les audits et tests Lean ont été rejoués, sans `sorryAx` dans les 251 théorèmes de production et les 29 nouveaux théorèmes. L'appel outil a dépassé son délai d'attente, mais le processus de validation s'est terminé pendant la session et son journal final a été relu. Voir `validation/validate_v0.14.txt` et `validation/build_status_v0.14.json`. Ce n'est pas une reconstruction vierge et le build Lake standard reste à qualifier.

### Reprise conseillée v0.15

1. Démontrer l'absence de doublons des coups filtrés et de l'énumération des rangées Chess960.
2. Achever la preuve d'invariance de LocalDomain960 et la correspondance par ensemble de coups légaux avec droits historiques.
3. Vérifier les conditions de fin et certificats de positions mortes non couverts, en distinguant mat possible et mat forcé.
4. Achever la traçabilité FIDE 2023 ; ne pas assimiler correction interne de l'adaptateur à la fidélité normative exhaustive.
5. Qualifier la reconstruction du ZIP final sur un environnement neuf et `lake build`, sans nouveaux outils non justifiés.

## v0.15 — obligations résiduelles (2 décembre 2026)

Les décisions M01–M09 et D1–D6 ainsi que G-REPRO restent maintenues. Les huit fichiers Lean de production et le fournisseur Chess.lean restent identiques à v0.14. Un seul module auxiliaire `validation/ResidualProofs.lean` contient les 16 nouveaux théorèmes, et le script `validation/offline.py` l'inclut dans le graphe ainsi que dans les audits de validation. Les preuves sont acceptées avec Lean 4.15.0. Les axiomes autorisés observés sont propext, Classical.choice et Quot.sound ; aucun sorryAx dans les 16 nouveaux théorèmes.

- `noncastle_to_orthodox` construit un témoin orthodoxe auxiliaire en conservant placement, trait et dernier double pas. Les droits de roque de ce témoin sont ceux de la règle orthodoxe, pas les droits Chess960. Ce pont réutilise les preuves orthodoxes pour les seuls coups ordinaires et en passant.
- `legal960_preserves_localDomain` et `reachable960_localDomain` démontrent l'invariance de toutes les composantes du domaine Chess960 sur une transition puis une trajectoire, conditionnellement au domaine de départ. Le cas initial général `InitialPosition -> LocalDomain960` reste à démontrer. Le roque emploie les preuves spécifiques Chess960 et ne transite pas par l'effet orthodoxe.
- `nodup_flatMap_key` et les lemmes sur les blocs de cases et de promotions démontrent `candidates_nodup` et `legalMoves_nodup` pour tout Input. Aucune déduplication n'est appliquée : il s'agit de la liste d'origine. Le théorème concerne les constructeurs Move, pas les chaînes de notation.
- `ordinary960_transfer`, `castleAllowed_transfer`, `legalCastle960_iff`, `repetition960_same_legal_moves`, `repetition960_iff_same_moves` établissent la caractérisation par placement, trait, droits historiques et ensemble des coups légaux. L'ordre des origines est requis pour l'implication directe : il est une garde du roque. L'équivalence finale est formulée sur deux états LocalDomain960. Ne pas étendre sans justification aux entrées arbitrairement mal formées.

Obligations non clôturées : preuve autonome d'absence de doublons des rangées Chess960 et donc cardinalité de l'ensemble, domaine local de toutes les positions initiales Chess960, certificats supplémentaires de positions mortes, sécurité de roque exhaustive / fidélité normative FIDE, build Lake standard, reconstruction complète du ZIP final et WSL2. Les essais de cardinalité par tri et par partition binaire n'ont pas abouti dans le budget d'exécution ; aucun énoncé non vérifié n'est intégré. Les résultats des oracles v0.14 sont conservés comme références historiques. L'absence de divergence sur les corpus ne constitue pas une preuve normative universelle.

Validation consolidée : le graphe incrémental comporte 559 modules, dont 558 réutilisés depuis v0.14 ; `ResidualProofs` a été compilé avec succès. `validate.sh` a été exécuté jusqu'à `VALIDATION OK` (code 0), avec les audits Lean et les quatre oracles. Les quatre rapports JSON de référence sont identiques octet pour octet. Voir `validation/build_v0.15.txt`, `validation/validate_v0.15.txt`, `validation/new_axioms_v0.15.txt` et `validation/build_status_v0.15.json`. Le test depuis un répertoire vierge du ZIP final n'a pas été effectué. Prochaine priorité : caractérisation des configurations initiales du domaine Chess960, preuve de cardinalité structurelle (éviter la réduction monolithique), puis certificats terminaux supplémentaires et qualification normative / reproductibilité. Les tentatives de cardinalité ne sont pas incluses dans les sources qualifiées.

## v0.16 — clôture combinatoire et domaine initial Chess960 (2 décembre 2026)

M01–M09, D1–D6 et G-REPRO maintenus. Les huit modules de production restent inchangés. Le nouveau module auxiliaire `validation/Chess960Closure.lean` contient neuf théorèmes publics audités : `backRankCodes_nodup`, `backRankCodes_canonical`, `rankOfCode_injective_on`, `enumeratedRanks_nodup`, `enumeratedRanks_card`, `initial960_localDomain`, `fromStart960_localDomain`, `mem_validRankSet`, `validRankSet_card`. Aucun sorryAx ni native_decide ; les axiomes observés sont propext, Classical.choice et Quot.sound. Les lemmes privés sous-jacents sont couverts par l'audit des conclusions. Les résultats restent des preuves relatives au modèle.

La cardinalité est établie par injection sur les codes canoniques et absence de doublons des blocs indexés, en réutilisant `nodup_flatMap_key` de v0.15 et `backRankCodes_length`, `all_codes_valid`, `backRankCodes_complete` de v0.8. Le roi et la dame sont uniques, les fous sont distingués par parité, les tours par leur position de part et d'autre du roi, les cavaliers par leur ordre. `validRankSet` est un Finset non calculable de fonctions de rangée ; la liste originale `enumeratedRanks` reste calculable. Il ne s'agit pas d'une nouvelle bijection explicite avec un produit de Fin : le résultat exact est obtenu sans en introduire une. `mem_validRankSet` donne l'équivalence avec ValidBackRank, et `validRankSet_card` donne 960.

Le domaine local initial est démontré pour chaque rangée valide. Le budget de promotion utilise des bornes d'effectifs par listes de cases. La sécurité requise concerne le roi noir (hors trait initial) : les pièces à courte portée ne l'atteignent pas ; une case de la rangée blanche de pions bloque tout rayon glissant reliant les rangées de départ. Deux lemmes de géométrie finie portant sur 64 couples de colonnes sont prouvés par `decide`, sans énumération des 960 échiquiers. La conservation depuis v0.15 donne `fromStart960_localDomain`. La réciproque n'est pas affirmée. Aucun changement de règle ni de dépendance externe.

Prochaine priorité : certificats terminaux additionnels (roi+fou, roi+cavalier, fous de même couleur, positions bloquées), traçabilité FIDE 2023 et sécurité des roques, reproductibilité G-REPRO sur environnement vierge et build Lake standard. Les anciennes sections sont des états historiques ; les deux obligations Chess960 citées comme ouvertes en v0.15 sont résolues en v0.16. Cette version demeure candidate.

Validation v0.16 : build incrémental 560/560, 559 modules repris du cache v0.15, `Chess960Closure` compilé (exit=0, 5,76 s). Le script global a été interrompu par une limite volontaire de 15 s ; les audits Lean restants ont été terminés séparément. Trois oracles indépendants ont été rejoués : contrôles de 172032 couples et 960 rangées, 273 demi-coups, 133 positions de répétition. Les trois rapports JSON sont identiques aux références. Le rejeu des 4689 transitions a été interrompu au bout de 18 s et n'est pas revendiqué pour v0.16. Le dernier rejeu intégral réussi demeure celui de v0.15. Voir `validation/build_v0.16.txt`, `validation/new_axioms_v0.16.txt` et `validation/validate_v0.16.txt`. Aucune reconstruction vierge de cette version n'a été effectuée.
