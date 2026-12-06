# Chesslib Mechanics RC1 — dossier pour relecture normative indépendante

## Objet et périmètre

RC1 figée : `Chesslib_Mechanics_RC1.zip`, SHA-256 `fb200acc5ec02e46b01ff7baaa2c55d689d2d3f133f464ceedf03b1b7d6100fc`. Aucune source du formalisme n'est modifiée par ce dossier. D1–D6, M01–M09 et G-REPRO restent applicables. La relecture ci-dessous est une analyse interne supplémentaire, non une validation émise par un arbitre indépendant.

Sources normatives :
- [FIDE Laws of Chess applicables au 1er janvier 2023](https://handbook.fide.com/chapter/E012023), art. 3.8.2, 3.10, 5.2.2, 9.2.3 et 9.6 ; Guidelines II.3.
- [FIDE Arbiters' Manual, mai 2025](https://arbiters.fide.com/wp-content/uploads/Publications/Manual/Arbiters_Manual_2025.pdf), p. imprimées 8 et 19 (PDF indices 16 et 27) : exemples d'impossibilité du mat et conditions terminales. Le manuel reprend notamment une position morte avec barrière. Il n'apporte pas de décision explicite sur le conflit de conventions de trajectoire discuté ici. Les directives Chess960 sont reproduites aux p. 50–51 (PDF indices 58–59) ; extraction textuelle consultée, capture de la p. 51 non disponible. Le référentiel primaire reste le texte de 2023.

## N1 — transit Chess960

Source exacte : `Lean/Chess960Candidate.lean`, définitions `PathsClear`, `KingPathSafe`, `CastleAllowed`. Dans la convention actuelle, le roi est retiré de sa case d'origine pour tester son trajet sauf la destination, la tour reste sur sa case d'origine, et la sécurité finale est testée après le roque. L'oracle python-chess 1.11.2 `generate_castling_moves` suit une convention d'occupation analogue. Cette concordance ne suffit pas à établir une interprétation normative.

Nouveau test `test_transit_rank.py` : abstraction de la rangée sur 8 colonnes, avec un roi k, une tour amie r et un attaquant coulissant horizontal a, tous distincts, et un sous-ensemble arbitraire des 5 autres colonnes occupées. Les 56 couples ordonnés k,r sont couverts (y compris un surensemble de ceux réalisables avec l'autre tour historique), les 6 choix de a, et 32 configurations des autres obstacles. Destinations c/d ou g/f selon le côté. Les tests comparent le contrôle de chaque case du trajet excluant la destination, en présence ou absence de la tour d'origine, roi d'origine retiré dans les deux cas. Les corridors libres et la sécurité initiale/finale sont vérifiés dans la même abstraction. `transit_rank_results.json` conserve les résultats : 10752 cas, 1569 corridors libres, 187 divergences brutes de transit, 639 cas avec sécurité initiale/finale, aucune divergence résiduelle dans ces 639.

Pourquoi cette abstraction est pertinente : le seul effet de retirer une tour amie sur une attaque adverse est de libérer un rayon coulissant qui passe par sa case ; pour une case cible située sur la même rangée que la tour, ce rayon est horizontal. Les attaques de saut, de pion et de roi n'utilisent pas les obstacles intermédiaires. Le passage de ce raisonnement à un théorème Lean sur `AttackedBy` et `PathsClear` n'a pas été vérifié ici. Ce n'est pas non plus une comparaison exhaustive de toutes les autres conventions possibles, ni un arbitrage normatif.

Question à l'expert : confirmer que le test d'attaque proposé (roi retiré, tour conservée, destination testée après roque) est conforme à l'art. 3.8.2.2 et aux Guidelines II.3, notamment lors du roque avec tour immobile, échange des cases et attaque dévoilée. En cas de divergence, produire un FEN, le droit de roque exact, le verdict attendu, le texte/ruling qui le justifie et les cases d'attaque déterminantes.

## N2 — mat possible : trajectoire de coups ou partie effective ?

`Lean/Article5Candidate.lean` définit `MatePossible` via `Reachable` (suite abstraite de coups de l'art. 3). `Lean/Article9Candidate.lean` définit `GameHistory` en imposant `¬ MechanicalStop` avant chaque prolongement ; `MechanicalStop` combine notamment la position morte et les seuils automatiques. Ne pas remplacer directement `Reachable` par `GameHistory` dans `DeadPosition` : cela introduirait une dépendance circulaire, puisque `GameHistory` utilise déjà `DeadPosition`.

Le premier test synthétique, FEN `k7/8/2K5/8/8/8/8/4R3 w - - 149 80`, a 21 coups légaux initiaux, tous non irréversibles, tous conduisant au seuil 150 sans mat ; une suite abstraite Kc7 Ka7 Ra1# existe. La rétroaccessibilité de ce FEN synthétique n'est pas prouvée.

Un témoin renforcé a été construit depuis la position orthodoxe initiale, sans promotion, par recherche coopérative déterministe (graine 9602023). PGN `history_witness.pgn`, 423 demi-coups, vérification séparée `verify_history_witness.py`, FEN final `8/8/R7/8/4K3/8/6k1/8 b - - 149 212`. Les 7 coups des Noirs sont sans capture et déclenchent tous la nulle automatique à 150. Cependant, la suite abstraite `g2h3 e4f4 h3h4 a6h6` se termine par un mat des Blancs. La vérification emploie la liste des coups légaux et les arrêts implémentés par python-chess 1.11.2. Le témoin de mat final peut être concaténé à chaque suffixe de l'historique pour exclure une position morte antérieure au sens abstrait, sous réserve de fidélité de la légalité au modèle. Ce n'est pas une preuve Lean de `GameHistory` ni une attestation de partie effective sous toute interprétation possible de 5.2.2.

Interprétations à distinguer :
- N2-A : l'art. 5.2.2 réfère aux suites de coups de l'art. 3, indépendamment des seuils historiques ; convention actuelle RC1.
- N2-B : les témoins de mat sont contraints par les arrêts automatiques de l'art. 9.6 ; le témoin ci-dessus distingue alors strictement les notions.

Le texte FIDE 2023 définit la légalité des coups par l'art. 3.10.1 et sépare les fins de partie dans les articles 5 et 9. Ce découpage soutient N2-A, sans régler explicitement la question de l'interaction historique. Recommandation : conserver N2-A et la séparation des niveaux jusqu'à avis indépendant. Si N2-B est retenue, introduire une relation de continuation historique qui exclut d'abord mat/pat et nulle automatique, sans faire dépendre la définition de position morte d'elle-même ; examiner ensuite la notion de position morte et les preuves de compatibilité. Ne pas exiger de solveur universel en phase A.

Question à l'expert : dans une position dont l'historique impose l'arrêt avant tout mat, mais avec une suite de coups de l'art. 3 conduisant à un mat, l'impossibilité historique suffit-elle pour l'art. 5.2.2 et, si oui, quel est le rôle de 9.6 ? Le texte ou une décision officielle doit justifier le choix. Traiter séparément l'application hors périmètre aux art. 5.1.2 et 6.9.

## N3 — répétition

Reprendre les deux preuves RC1 `opposite_moves` et `opposite_moves960` : trait hypothétique inversé et prise en passant effacée, sans création d'un droit fictif. Confirmer l'adéquation de cette interprétation aux possibilités des deux couleurs visées à l'art. 9.2.3. Ce point reste à relire, malgré l'amélioration de RC1.

## Rejouer les tests additionnels

Avec python-chess 1.11.2 extrait de l'archive verrouillée, depuis ce dossier :

```sh
export PYTHONPATH=/chemin/python-chess-1.11.2
python3 test_transit_rank.py
python3 test_synthetic_mate.py
python3 verify_history_witness.py
```

Le générateur historique est conservé à titre de provenance ; le vérificateur de PGN figé est le contrôle reproductible privilégié. Les nouveaux tests ne font pas partie des six oracles figés de RC1 et n'impliquent aucune modification du formalisme. L'indépendance d'une relecture externe n'est pas revendiquée.
