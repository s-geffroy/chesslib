import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `castle_mate.pgn`
    (sha256 35608b56b5f61dba5a55c17093ab20ef385b4055d491e7b34d925dfc7835fc67), python-chess 1.11.2 :
    Chess960, rangée NRQBBNKR (n° 137), 51 demi-coups.
    Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 Article9 OracleMoves TransitionProofs GameCheck GameHistoryCheck
open GameSegments Chess960 Game960Check Game960Segments

/-- Rangée de départ NRQBBNKR : code [1, 6, 7, 3, 4, 2, 0, 5]. -/
theorem castleMate960Play_rank : (List.finRange 8).map (rankOfCode [1, 6, 7, 3, 4, 2, 0, 5]) =
    [.knight, .rook, .queen, .bishop, .bishop, .knight, .king, .rook] := by decide +kernel

def castleMate960Play : List Move := [
  .ordinary (6,7) (4,7) none,
  .ordinary (0,0) (2,1) none,
  .ordinary (6,3) (4,3) none,
  .ordinary (2,1) (0,0) none,
  .ordinary (7,4) (5,2) none,
  .ordinary (0,5) (2,6) none,
  .ordinary (6,4) (5,4) none,
  .castle .short,
  .ordinary (7,7) (5,7) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (6,1) (5,1) none,
  .ordinary (1,5) (3,5) none,
  .ordinary (6,0) (4,0) none,
  .ordinary (1,7) (2,7) none,
  .ordinary (7,3) (5,5) none,
  .ordinary (1,4) (3,4) none,
  .ordinary (4,0) (3,0) none,
  .ordinary (2,6) (1,4) none,
  .ordinary (6,6) (4,6) none,
  .ordinary (1,3) (2,3) none,
  .ordinary (5,4) (4,4) none,
  .ordinary (0,4) (2,6) none,
  .ordinary (7,2) (6,3) none,
  .ordinary (2,7) (3,7) none,
  .ordinary (7,5) (5,4) none,
  .ordinary (1,0) (2,0) none,
  .castle .long,
  .ordinary (0,0) (2,1) none,
  .ordinary (4,4) (3,5) none,
  .ordinary (0,5) (0,4) none,
  .ordinary (3,0) (2,1) none,
  .ordinary (1,4) (3,3) none,
  .ordinary (5,5) (6,6) none,
  .ordinary (3,3) (4,5) none,
  .ordinary (4,6) (3,6) none,
  .ordinary (4,5) (5,7) none,
  .ordinary (5,1) (4,1) none,
  .ordinary (0,4) (1,4) none,
  .ordinary (7,3) (7,6) none,
  .ordinary (0,6) (0,7) none,
  .ordinary (6,6) (5,7) none,
  .ordinary (1,4) (1,2) none,
  .ordinary (2,1) (1,2) none,
  .ordinary (0,2) (3,5) none,
  .ordinary (1,2) (0,1) (some .queen),
  .ordinary (3,5) (2,5) none,
  .ordinary (3,6) (2,5) none,
  .ordinary (2,6) (1,7) none,
  .ordinary (2,5) (1,6) none,
  .ordinary (0,7) (0,6) none,
  .ordinary (5,7) (2,4) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem castleMate960Play_names : castleMate960Play.map moveName =
    ["h2h4", "a8b6", "d2d4", "b6a8", "e1c3", "f8g6", "e2e3", "O-O", "h1h3", "c7c6", "b2b3", "f7f5", "a2a4", "h7h6", "d1f3", "e7e5", "a4a5", "g6e7", "g2g4", "d7d6", "e3e4", "e8g6", "c1d2", "h6h5", "f1e3", "a7a6", "O-O-O", "a8b6", "e4f5", "f8e8", "a5b6", "e7d5", "f3g2", "d5f4", "g4g5", "f4h3", "b3b4", "e8e7", "d1g1", "g8h8", "g2h3", "e7c7", "b6c7", "c8f5", "c7b8q", "f5f6", "g5f6", "g6h7", "f6g7", "h8g8", "h3e6"] := by decide +kernel

/-- Partie Chess960 légale depuis la rangée NRQBBNKR. -/
theorem castleMate960Play_mate : InitialPosition (rankOfCode [1, 6, 7, 3, 4, 2, 0, 5]) (position960 (start960 [1, 6, 7, 3, 4, 2, 0, 5])) ∧
    ∃ j, GameCheck.play (start960 [1, 6, 7, 3, 4, 2, 0, 5]) castleMate960Play = some j ∧
      Reachable960 (position960 (start960 [1, 6, 7, 3, 4, 2, 0, 5])) (position960 j) ∧ Checkmate960 (position960 j) :=
  game960_mate [1, 6, 7, 3, 4, 2, 0, 5] castleMate960Play (by decide +kernel) (by decide +kernel)

#print axioms castleMate960Play_mate
#print axioms castleMate960Play_names
#print axioms castleMate960Play_rank
