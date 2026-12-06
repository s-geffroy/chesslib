# Chess.lean — fichier vendu et modifications

Source : https://github.com/dwrensha/Chess.lean, fichier `Chess/Basic.lean`,
révision `4f0c2887128b6c669509df8647fd8c98012e28af` (copie conservée intacte dans
l'archive `Chesslib_Mechanics_RC1.1_COMPLETE.zip`, `vendor/Chess.lean/`).
Licence : Apache-2.0 (`LICENSE` dans ce répertoire).

Seul `Chess/Basic.lean` est utilisé par Chesslib ; il est placé ici sous le nom
de module `Chesslib.Vendor.Chess.Basic`. Les déclarations conservent leurs noms
courts amont, placés dans l'espace de noms `Chesslib.Vendor.Chess` (modification 7).
Les autres fichiers amont (exemples, tactiques,
widgets) ne sont pas repris.

## Réduction (maintenabilité C4, 2026-12-04)

Le fichier est réduit aux seules déclarations utilisées par Chesslib, recopiées
sans changement (hors modification 1 ci-dessous) : catégories de syntaxe et
`syntax` du plateau, `Coords`, `Piece`, `Side`, `Side.other`, `Squares`,
`Position`, `Position.get`, la macro du plateau (`termOfSquare`, `termOfGameRow`,
`turnOfSquare`, `isEnPassantSquare`, `turnsOfRow`, `macro_rules`) et `game_start`.
Retirés : déplacements de `Coords`, `Position.sideAt`/`set`, délaborateur
d'affichage, `pos2`, conversions de caractères, `ChessMove` et son analyseur,
générateur de coups, `IsCheckmate`, `ForcedWin`, `make_move`, `IsReachable` et
théorèmes associés. Le fichier amont complet reste disponible à la source et
dans l'archive RC1.1 (`vendor/Chess.lean/`). Les modifications 2 à 5 ci-dessous
concernaient des parties retirées ; elles sont conservées pour l'historique.

## Modifications (portage Lean 4.15.0 → 4.35.0)

1. `List.get!` (retiré du cœur Lean) remplacé par `l[i]!`, même sémantique
   (valeur par défaut hors bornes), dans `Position.get` et `Position.set`.
   Équivalence démontrée pour `Position.get` (seul conservé) :
   `Chesslib.VendorPort.position_get_eq_legacy`
   (`Chesslib/Validation/VendorPortEquivalence.lean`).
2. `Array.mkArray` (retiré) remplacé par `Array.replicate` dans le délaborateur.
3. `String.mk` (déprécié) remplacé par `String.ofList`.
4. Commandes d'affichage désactivées (aucune déclaration) : `#reduce valid_moves
   game_start` (dépassement du budget de battements), ainsi que `#print
   game_start`, `#eval pos2`, `#reduce pos2` et les deux `#eval` de
   `ChessMove.ofString` (journaux de build lisibles). L'aller-retour
   `"Qa6×d3"`, affiché en amont, est contrôlé par un `#guard`.
5. `pos2_reachable` : énoncé inchangé. Les littéraux `String` ne se réduisent
   plus dans le noyau ; le coup `e4` est donné directement
   (`simple_pawn_move ⟨4, 4⟩`), un `#guard` vérifie qu'il est égal au résultat
   de `ChessMove.ofString "e4"`, et l'appartenance est vérifiée par
   `decide +kernel`.
6. En-tête de provenance ajouté (complété lors de la réduction).
7. (2026-12-06, maintenabilité C2) Déclarations placées dans l'espace de noms
   `Chesslib.Vendor.Chess` (lignes `namespace`/`end` ajoutées, note d'en-tête
   adaptée), au lieu de l'espace racine, pour éviter les collisions de noms
   (`Side`, `Piece`, `Position`, `Coords`…) chez les utilisateurs de la bibliothèque.
   Le texte des déclarations est inchangé. Les catégories de syntaxe du plateau
   restent globales. Conséquence observable : les noms qualifiés affichés
   (`Repr`, messages d'erreur de `FromJson`) incluent le préfixe `Chesslib.Vendor.Chess`.
