import Chesslib.MechanicsQualified
/-! Contrôles de `Chesslib.Validation.FenCheck`, vérifiés par le noyau. -/
open Chesslib Article3 Article5 Article9 OracleMoves GameCheck GameHistoryCheck FenCheck

/-- Sans droit de roque dans la FEN, le petit roque est illégal. -/
theorem no_right_no_castle : ∃ i j, fenInput "4k3/8/8/8/8/8/8/4K2R w - - 0 1" = some i ∧
    GameCheck.play i [] = some j ∧ Reachable i.state j.state ∧ ¬ LegalMove j.state (.castle .short) :=
  fen_illegal _ [] _ (by decide +kernel)

/-- Un droit annoncé sans tour sur h1 ne permet pas de roquer. -/
example : ∃ i j, fenInput "4k3/8/8/8/8/8/8/4K3 w K - 0 1" = some i ∧
    GameCheck.play i [] = some j ∧ Reachable i.state j.state ∧ ¬ LegalMove j.state (.castle .short) :=
  fen_illegal _ [] _ (by decide +kernel)

/-- Sans case de prise en passant dans la FEN, exd6 e.p. est illégal. -/
example : ∃ i j, fenInput "4k3/8/8/3pP3/8/8/8/4K3 w - - 0 1" = some i ∧
    GameCheck.play i [] = some j ∧ Reachable i.state j.state ∧ ¬ LegalMove j.state (.enPassant (3,4) (2,3)) :=
  fen_illegal _ [] _ (by decide +kernel)

/-- Position atteinte (mode b) : après 1.e4, la FEN de python-chess n'écrit pas e3 (aucune
prise en passant légale) ; elle désigne pourtant la même position (9.2.3) que celle de
Chesslib, qui mémorise le double pas. Avec `e3`, c'est aussi la même position. -/
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none]).any
    (reachBool "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1") = true := by decide +kernel
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none]).any
    (reachBool "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1") = true := by decide +kernel
/-- Compteur différent, trait différent, droits différents : refusés. -/
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none]).any
    (reachBool "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 1 1") = false := by decide +kernel
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none]).any
    (reachBool "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 1") = false := by decide +kernel
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none]).any
    (reachBool "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b Kkq - 0 1") = false := by decide +kernel
/-- Après 1.e4 d5 2.e5 f5, la prise exf6 e.p. est légale : la FEN sans `f6` ne désigne PAS
la même position (9.2.3). -/
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none, .ordinary (1,3) (3,3) none,
    .ordinary (4,4) (3,4) none, .ordinary (1,5) (3,5) none]).any
    (reachBool "rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq - 0 3") = false := by decide +kernel
example : (GameHistoryCheck.run h0 [.ordinary (6,4) (4,4) none, .ordinary (1,3) (3,3) none,
    .ordinary (4,4) (3,4) none, .ordinary (1,5) (3,5) none]).any
    (reachBool "rnbqkbnr/ppp1p1pp/8/3pPp2/8/8/PPPP1PPP/RNBQKBNR w KQkq f6 0 3") = true := by decide +kernel
