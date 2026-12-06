# Extensions de GameCheck (demande utilisateur du 2026-12-05)

> **Note (2026-12-06, renommage C2).** Ce document décrit l'état antérieur au renommage :
> il cite les noms RC1.1 (`Chesslib.M00.*`, modules `*Candidate`, `ArticleOneThreeAudit_v026`,
> `nextDouble_iff` à la racine, extrait Chess.lean à la racine). Correspondance avec les noms
> actuels : `validation/c2/rename_map.json` ; vérification : `Validation_Claude_Code_RC1.1/C2/README.md`.

Cinq extensions, une étape à la fois avec pause et accord entre chaque :
E1 pat, E2 article 9, E3 positions FEN, E4 Chess960, E5 chaîne Stockfish.
Aucun énoncé existant modifié, aucun axiome ajouté, aucun commit.

## E1 — pat (2026-12-05) : TERMINÉ

- `GameCheck` : `stalemateBool`, `noLegalMove_of_isEmpty` (factorisé depuis
  `mateBool_sound`), `stalemateBool_sound` (→ `Stalemate`), `game_stalemate`.
- `pgn2lean.py` : mode `stalemate` (auto si python-chess voit un pat ; le mode
  choisit seulement le théorème, Lean le prouve ou échoue).
- `validation/games/loyd_stalemate.pgn` → `LoydStalemate.lean` (pat en 19 demi-coups,
  Sam Loyd) : `loydStalemate_stalemate` prouvé par le noyau, ~4 s.
- Contrôles négatifs (`GameCheckNegative.lean`) : fin du mat du lion ≠ pat ;
  position initiale ≠ pat. Altération (scratchpad) : dernier coup 10.De6 remplacé
  par 10.Dd7 → la preuve du pat échoue (kernel).
- Revalidation `E1_pat/logs` : 20 étapes OK ; audit 28 modules, 1612 déclarations ;
  oracles 15/15 ; SourceScan 0 dans `Chesslib/`.
- Empreintes vs `GameCheck/logs` (`E1_pat/fingerprint_diff.txt`) : 1048 communes,
  0 différence (brute ou normalisée), 4 ajouts.

## E2 — article 9 et GameHistory (2026-12-05) : TERMINÉ

Décision utilisateur : couvrir `GameHistory` (« toute la mécanique d'une partie »).

### Lean
- `Chesslib/Validation/GameHistoryCheck.lean` : rejeu `run` sous `GameHistory` ; avant
  chaque coup, la position n'est ni mat ni pat (coup légal joué), ni quintuple
  répétition ni 75 coups (calcul), ni morte (ligne témoin de mat depuis l'avant-dernière
  position, propagée par `mate_possible_predecessor`). Répétitions : `countFast`
  (candidats de prise en passant `epCand`, `epEq_iff`) prouvé égal à `countOrthodox`
  puis `occurrences`. Qualification finale : mat, pat, position morte
  (`bishopsOn_dead`, `loneKnight_dead`), nulle automatique, triple répétition,
  50 coups, `MechanicalStop`.
- `Chesslib/Validation/GameSegments.lean` : parties longues. Instantanés `Snap`
  (échiquier encodé base 13, `decode_encode`), segments vérifiés séparément
  (`segBool`), recollage sans calcul (`chain_run`), `game_history_segments` et
  énoncés `segments_*`.

### Outils
- `pgn2lean.py --history [--segment 40]` : ligne témoin (Stockfish auto-destruction,
  puis recherche coopérative meilleur d'abord, puis exhaustive) ; instantanés et
  compteur calculés en Python **et revérifiés par Lean** dans chaque segment.
- `validation/games/article9/` : 6 PGN (répétitions triple / quintuple, prise en passant
  ≠ répétition, parties aléatoires python-chess : 50 coups 349 demi-coups, 75 coups
  399 demi-coups, position morte 364 demi-coups ; graines dans l'en-tête) + Opéra et
  Loyd sous `GameHistory` ; `GameHistoryNegative.lean` (9 contrôles).

### Mesures
- Optimisations : rejeu calculé une seule fois ; comparaison de prise en passant
  restreinte aux candidats : Opéra 308 s → 12 s.
- Mémoire : une déclaration unique sur 349 demi-coups dépassait 15 Go (OOM ; 9,3 Go
  pour la seule légalité) ; découpée : 50 coups 51 s / 4,1 Go, 75 coups 64 s / 4,4 Go,
  position morte 57 s / 4,7 Go (pics RSS mesurés).

### Revalidation (`E2_article9/logs`)
- Contrôles 01–21 OK : build 758 jobs ; audit `modules=30 declarations=1852 theorems=981`,
  axiomes ⊆ {propext, Classical.choice, Quot.sound} ; SourceScan 0 dans `Chesslib/` ;
  CompareSources OK ; rejeux RC1.1 OK ; oracles 15/15 identiques.
- 22 parties : 13 fichiers, 0 erreur, 23 `#print axioms` tous standard, 286 s.
- 23 régénération : premier passage en échec (en-tête modifié « Les deux théorèmes »
  → « Les théorèmes » dans 3 fichiers non historiques) ; fichiers régénérés,
  revérifiés (0 erreur) et contrôle rejoué : `PGN2LEAN_REGEN_OK`.
- Empreintes vs E1 (`E2_article9/fingerprint_diff.txt`) : 1052 communes, 0 différence,
  131 ajouts.
- Constantes exclues de l'audit : 6, toutes des auxiliaires `_unsafe_rec` engendrés
  par le compilateur (`legacyGet!`, `GameCheck.play`, `GameHistoryCheck.run`,
  `GameSegments.SegsOK`, `ofDigits13`, `chainEnd`) ; les définitions logiques sont auditées.

### Limites
- Position morte finale certifiée seulement par matériel insuffisant (fous d'une même
  couleur de case, un cavalier au plus) ; autres positions mortes (blocages de pions…)
  non décidées.
- Non-mort des positions jouées : exige une ligne témoin ; si aucune n'est trouvée,
  le générateur échoue (aucune affirmation).
- Réclamations (9.2, 9.3) : seuls les motifs mécaniques sont prouvés, la procédure
  de réclamation est hors périmètre. Positions FEN et Chess960 : étapes E3, E4.

## E3 — positions FEN (2026-12-05) : TERMINÉ

Décision utilisateur : les deux usages, (a) relatif à la FEN et (b) partie justificative.

### Lean : `Chesslib/Validation/FenCheck.lean`
- `parseFEN : String → Option (Snap × Nat × Nat)` (six champs ; chiffres consécutifs,
  droits répétés, rangée de prise en passant incohérente avec le trait, numéro de coup 0,
  champs manquants ou en trop : refusés). La chaîne FEN figure telle quelle dans les
  énoncés. `toFEN` pour l'aller-retour.
- Sens retenu : droits `KQkq` = jetons historiques ; case e.p. = dernier double pas du
  camp qui ne joue pas.
- (a) `fen_legal`, `fen_mate`, `fen_stalemate`, `fen_dead`, `fen_illegal`,
  `fen_matePossible` : depuis la position FEN (non prouvée atteignable).
- (b) `reachBool`, `reach_sound`, `segments_reach` : la partie justificative, sous
  `GameHistory`, atteint une position **équivalente au sens de la répétition** (9.2.3,
  `RepetitionEquivalent`) à la FEN, avec le même compteur de demi-coups. Critère choisi
  parce que python-chess n'écrit la case e.p. que si une prise est légale.
- Non-vacuité : la FEN initiale donne exactement `startInput` ; aller-retour avec e.p.

### Outils et tests
- `pgn2lean.py` : en-tête `[FEN]` → mode (a) ; `--history --reach [FEN]` → mode (b)
  (FEN finale de python-chess par défaut).
- `validation/games/fen_check.py` → `FenCheckTests.lean` : 194 FEN valides (positions de
  parties aléatoires, graine 20261205, e.p. « légal seulement » et « après tout double
  pas », positions de référence) : `parseFEN` = interprétation python-chess et
  aller-retour exact, vérifiés par le noyau ; 15 FEN invalides refusées. Premier passage :
  `71` (chiffres consécutifs) accepté à tort → analyseur corrigé, test réussi.
- `validation/games/fen/` : mat du couloir, pat par la dame, capture menant à R+F
  contre R (position morte), prise en passant autorisée par le champ e.p., Opéra
  atteignant sa FEN finale (mode b) ; `FenNegative.lean` (10 contrôles : roque sans droit
  ou sans tour, e.p. sans champ, FEN atteinte avec / sans e3, compteur / trait / droits
  faux refusés, e.p. réellement légal non équivalent à la FEN sans `f6`).

### Revalidation (`E3_fen/logs`)
- 20 contrôles (numérotés 01–23) OK : build 759 jobs ; audit `modules=31 declarations=1901 theorems=993`,
  axiomes standard ; SourceScan 0 dans `Chesslib/` ; oracles 15/15 ; 34 `#print axioms`
  des parties, tous standard ; régénération identique (`PGN2LEAN_REGEN_OK`).
- Empreintes vs E2 (`E3_fen/fingerprint_diff.txt`) : 1183 communes, 0 différence, 26 ajouts.
- Durée anormale de l'étape 22 dans la chaîne (2158 s contre 286 s en E2) ; rejouée
  fichier par fichier (`E3_fen/logs/22_games_timing_rerun.txt`) : 20 fichiers, 0 échec,
  **311 s** au total (dont FenCheckTests 71 s, parties longues 49–65 s). Cause non
  établie ; hypothèse : ralentissement de la machine hôte pendant la chaîne (non vérifiée).
- Constantes exclues de l'audit : 9, toutes des auxiliaires `_unsafe_rec` du compilateur
  (les 6 d'E2 + `FenCheck.splitOnChar`, `parseRank`, `rankText`).

### Limites
- (a) ne prouve pas que la FEN est atteignable ; (a) en une seule déclaration (parties
  longues depuis une FEN : environ 200 demi-coups au plus, mémoire).
- L'analyseur est une spécification : sa conformité à la norme FEN est étayée par le
  test différentiel, non démontrée.

## E4 — Chess960 (2026-12-05) : TERMINÉ

Couverture identique à l'orthodoxe, sur les définitions Chess960 du modèle
(`LegalStep960`, `Reachable960`, `Checkmate960`, `Stalemate960`, `DeadPosition960`,
`occurrences960`, `GameHistory960`), y compris sa convention de transit du roque
(réserve normative A2, non tranchée ici).

### Lean
- `Game960Check.lean` : départ par code de rangée (`startOK` = `codeValid` + origines,
  prouvé suffisant pour `InitialPosition`) ; `step960_sound` (via `legalStep_960`),
  `play960_sound` (`Reachable960`), mat / pat / position morte 960, coup illégal ;
  répétitions `countFast960` prouvé égal à `count960` (puis `occurrences960`) ;
  `run960` sous `GameHistory960`, ligne témoin, qualification finale.
- `Game960Segments.lean` : instantanés (origines fixes, `reachable960_origin`),
  segments, `game960_history_segments`, énoncés `segments960_*`.
- `Fen960Check.lean` : `parseFEN960` (X-FEN `KQkq` = tour la plus extérieure ;
  Shredder-FEN `A`–`H`), origines déduites du champ de roque ; (a) `fen960_*` ;
  (b) `segments960_reach` (`RepetitionEquivalent960`, même compteur).

### Tests
- **Différentiel coups légaux** (`chess960_differential.py`, rangées aléatoires, roque
  joué dès qu'il est légal) : 60 parties, **4 840 positions, 0 divergence** (85 positions
  avec roque légal) ; `logs/chess960_differential_60x80.txt` ; version réduite en étape 24
  (20 parties, 1 199 positions, 0 divergence). Premier passage : 1 « divergence »
  artefact (ligne vide pour une position sans coup) → analyse corrigée, puis 0.
- **Différentiel FEN 960** (`fen960_check.py` → `Fen960CheckTests.lean`) : 207 FEN
  (X-FEN et Shredder), lecture = python-chess (instantané, origines, compteurs) ;
  6 FEN invalides refusées.
- Parties (`validation/games/chess960/`), toutes prouvées par le noyau :
  roques des deux camps puis mat (51 demi-coups ; sous GameHistory960, + FEN finale
  atteinte (b), + version sans historique), triple répétition, pat (251), position
  morte (291), 75 coups (385) ; FEN 960 (a) : coup de mat ; `Chess960Negative.lean` :
  8 cas de roque (roi immobile, échange roi/tour avec disposition finale vérifiée,
  traversée d'une case attaquée, chemin occupé, roi en échec, départ bloqué),
  verdicts identiques à python-chess.

### Revalidation (`E4_chess960/logs`)
- 21 contrôles (numérotés 01–24) OK : build 762 jobs ; audit `modules=34 declarations=2052 theorems=1080`,
  axiomes standard ; SourceScan 0 dans `Chesslib/` ; oracles 15/15 ; 58 `#print axioms`
  des parties, tous standard ; régénération identique ; différentiel 960 : 0 divergence.
- Empreintes vs E3 : 1209 communes, 0 différence, 84 ajouts.
- Constantes exclues : 11 auxiliaires `_unsafe_rec` du compilateur (+ `run960`, `SegsOK960`).

### Limites
- Conformité FIDE de la convention de roque 960 du modèle : non tranchée (A2) ;
  le différentiel montre seulement l'accord avec python-chess sur les cas rencontrés.
- FEN 960 : les origines d'une couleur sans droit sont des valeurs par défaut (sans
  effet sur les coups ni sur l'identité de position).

Note de comptage (2026-12-05) : `revalidate.sh` numérote ses contrôles avec des trous
(07, 08, 10 absents) ; « étapes 01–23 » = 20 contrôles, « 01–24 » = 21 contrôles.

## E5 — chaîne Stockfish : lignes de mat et mat forcé (2026-12-05) : TERMINÉ

Décision utilisateur : les deux niveaux, dont le mat forcé, **extension de périmètre**
(le périmètre RC1.1 excluait « stratégie / mat forcé » ; `CLAUDE.md` mis à jour).

### Lean : `Chesslib/Validation/ForcedMate.lean` (nouvelle définition, aucun énoncé RC1.1 modifié)
- `ForcedMateIn c n s` : `c` au trait force le mat en au plus `n` de ses coups contre
  toute défense ; une défense sans coup légal non matée (pat) n'est pas un succès ;
  fins automatiques et positions mortes non prises en compte (mat forcé usuel).
- Certificat `Strat` (coup d'attaque + sous-stratégie par réponse) ; `checkStrat_sound`
  (toutes les réponses légales parcourues via `enumerate_orthodox` ; unicité de l'état
  suivant `legalStep_state`) ; `fen_forcedMate`.
- Non-vacuité : `mateBool_complete`, `noMateIn1_sound` ; prouvé : pas de mat en 1 pour
  les blancs depuis la position initiale, ni pour les noirs après 1.e4.
- Niveau 1 (lignes) : `fen_mate` / `fen_matePossible` (`FenCheck`) et `fen960_*`.

### Outil : `validation/games/stockfish_mates.py`
- Positions : FEN données, ou tirées de parties aléatoires (graine 20261205) où
  Stockfish 19 annonce un mat ; Stockfish 1 fil, 16 Mo, profondeur 14 (déterministe :
  deux générations identiques).
- `--lines` : variante principale de mat → preuve de légalité + mat + `MatePossible`.
- `--forced N` : arbre construit avec Stockfish pour chaque réponse légale → `ForcedMateIn`.
- `--chess960` : lignes (le mat forcé est défini sur la relation orthodoxe seulement).
- Propositions sans mat exploitable : omises et listées (aucune dans les fichiers livrés).

### Fichiers (`validation/games/stockfish/`)
- `Mates.lean` : 6 positions (2 mats en 1, 2 en 2, 2 en 3) : lignes, `MatePossible`,
  `ForcedMateIn` et camp gagnant (24 théorèmes ; 64 s, 4,8 Go).
- `Lines960.lean` : 6 positions Chess960 (12 théorèmes ; 27 s).
- `ForcedMateNegative.lean` : 7 contrôles (coup non matant, réponses manquantes, mauvais
  camp, pat refusé comme mat, absence prouvée de mat en 1).

### Revalidation (`E5_stockfish/logs`)
- 21 contrôles (numérotés 01–24) OK : build 763 jobs ; audit `modules=35
  declarations=2120 theorems=1104`, axiomes standard ; SourceScan 0 dans `Chesslib/` ;
  oracles 15/15 ; 88 `#print axioms` des parties, tous standard ; régénération identique
  (y compris sorties Stockfish) ; différentiel 960 : 0 divergence.
- Empreintes vs E4 : 1293 communes, 0 différence, 38 ajouts.
- Constantes exclues : 13 auxiliaires `_unsafe_rec` (+ `checkStrat`, `ForcedMateIn`).

### Limites
- Taille des arbres : mesurée jusqu'au mat en 3 sur positions tactiques (peu de
  défenses) ; un arbre large (nombreuses défenses, n ≥ 3) dépassera la mémoire d'une
  déclaration (découpage par branche possible, non fait).
- Mat forcé Chess960 : non défini.

## Bilan E1–E5

| Étape | Statut | Revalidation | Empreintes |
|---|---|---|---|
| E1 pat | TERMINÉ | OK | 0 différence |
| E2 article 9, GameHistory, parties longues | TERMINÉ | OK | 0 différence |
| E3 FEN (a) et (b) | TERMINÉ | OK | 0 différence |
| E4 Chess960 | TERMINÉ | OK | 0 différence |
| E5 Stockfish, mat forcé | TERMINÉ | OK | 0 différence |

Les seules valeurs de déclarations RC1.1 modifiées pendant toute la série : les trois
instances `Decidable` d'`OracleMoves` (GameCheck, avant E1), sans changement de type.
