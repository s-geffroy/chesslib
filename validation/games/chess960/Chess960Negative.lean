import Chesslib.MechanicsQualified
/-! Contrôles Chess960 (roque, convention de transit du modèle), vérifiés par le noyau ;
verdicts identiques à python-chess 1.11.2 (chess960=True). -/
open Chesslib Article3 OracleMoves TransitionProofs GameCheck GameSegments Chess960 Game960Check Fen960Check

/-- Roi en g1 immobile, seule la tour h1 passe en f1 : légal. -/
example : ∃ i j, fen960Input "1r4k1/8/8/8/8/8/8/6KR w H - 0 1" = some i ∧
    GameCheck.play i [.castle .short] = some j ∧ Reachable960 (position960 i) (position960 j) :=
  fen960_legal _ _ (by decide +kernel)

/-- Roi f1 et tour g1 échangent leurs cases (roi en g1, tour en f1) : légal… -/
example : ∃ i j, fen960Input "4k3/8/8/8/8/8/8/5KR1 w G - 0 1" = some i ∧
    GameCheck.play i [.castle .short] = some j ∧ Reachable960 (position960 i) (position960 j) :=
  fen960_legal _ _ (by decide +kernel)
/-- … et la disposition obtenue est bien roi g1, tour f1. -/
example : ((fen960Input "4k3/8/8/8/8/8/8/5KR1 w G - 0 1").bind (step · (.castle .short))).map
    (fun j => encodeBoard j.board) =
    (fen960Input "4k3/8/8/8/8/8/8/5RK1 b - - 1 1").map (fun j => encodeBoard j.board) := by
  decide +kernel

/-- Le roi traverserait d1, contrôlée par la tour d8 : illégal. -/
example : ∃ i j, fen960Input "3rk3/8/8/8/8/8/8/1K4R1 w G - 0 1" = some i ∧
    GameCheck.play i [] = some j ∧ Reachable960 (position960 i) (position960 j) ∧
    ¬ LegalMove960 (position960 j) (.castle .short) :=
  fen960_illegal _ _ _ (by decide +kernel)

/-- Grand roque roi f1 → c1, tour a1 → d1, chemin libre : légal. -/
example : ∃ i j, fen960Input "4k3/8/8/8/8/8/8/R4K2 w A - 0 1" = some i ∧
    GameCheck.play i [.castle .long] = some j ∧ Reachable960 (position960 i) (position960 j) :=
  fen960_legal _ _ (by decide +kernel)

/-- Cavalier en b1 sur le chemin de la tour : illégal. -/
example : ∃ i j, fen960Input "4k3/8/8/8/8/8/8/RN3K2 w A - 0 1" = some i ∧
    GameCheck.play i [] = some j ∧ Reachable960 (position960 i) (position960 j) ∧
    ¬ LegalMove960 (position960 j) (.castle .long) :=
  fen960_illegal _ _ _ (by decide +kernel)

/-- Roi en échec (tour f2) : illégal. -/
example : ∃ i j, fen960Input "4k3/8/8/8/8/8/5r2/R4K2 w A - 0 1" = some i ∧
    GameCheck.play i [] = some j ∧ Reachable960 (position960 i) (position960 j) ∧
    ¬ LegalMove960 (position960 j) (.castle .long) :=
  fen960_illegal _ _ _ (by decide +kernel)

/-- Position de départ BBQNNRKR : grand roque impossible au premier coup (dame, cavaliers
et fous entre le roi g1 et la tour f1… et sur les cases d'arrivée c1, d1). -/
example : ∃ j, GameCheck.play (start960 [5, 6, 7, 0, 1, 2, 3, 4]) [] = some j ∧
    Reachable960 (position960 (start960 [5, 6, 7, 0, 1, 2, 3, 4])) (position960 j) ∧
    ¬ LegalMove960 (position960 j) (.castle .long) :=
  game960_illegal _ _ _ (by decide +kernel)
