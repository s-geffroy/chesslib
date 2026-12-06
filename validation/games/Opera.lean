import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `opera.pgn`
    (sha256 d93f3238487fd5479ffaaaa84bc50b84114277b1bdc2d6f4f8f7037fd8e39cbf), python-chess 1.11.2 :
    33 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck

def opera : List Move := [
  .ordinary (6,4) (4,4) none,
  .ordinary (1,4) (3,4) none,
  .ordinary (7,6) (5,5) none,
  .ordinary (1,3) (2,3) none,
  .ordinary (6,3) (4,3) none,
  .ordinary (0,2) (4,6) none,
  .ordinary (4,3) (3,4) none,
  .ordinary (4,6) (5,5) none,
  .ordinary (7,3) (5,5) none,
  .ordinary (2,3) (3,4) none,
  .ordinary (7,5) (4,2) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (5,5) (5,1) none,
  .ordinary (0,3) (1,4) none,
  .ordinary (7,1) (5,2) none,
  .ordinary (1,2) (2,2) none,
  .ordinary (7,2) (3,6) none,
  .ordinary (1,1) (3,1) none,
  .ordinary (5,2) (3,1) none,
  .ordinary (2,2) (3,1) none,
  .ordinary (4,2) (3,1) none,
  .ordinary (0,1) (1,3) none,
  .castle .long,
  .ordinary (0,0) (0,3) none,
  .ordinary (7,3) (1,3) none,
  .ordinary (0,3) (1,3) none,
  .ordinary (7,7) (7,3) none,
  .ordinary (1,4) (2,4) none,
  .ordinary (3,1) (1,3) none,
  .ordinary (2,5) (1,3) none,
  .ordinary (5,1) (0,1) none,
  .ordinary (1,3) (0,1) none,
  .ordinary (7,3) (0,3) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem opera_names : opera.map moveName =
    ["e2e4", "e7e5", "g1f3", "d7d6", "d2d4", "c8g4", "d4e5", "g4f3", "d1f3", "d6e5", "f1c4", "g8f6", "f3b3", "d8e7", "b1c3", "c7c6", "c1g5", "b7b5", "c3b5", "c6b5", "c4b5", "b8d7", "O-O-O", "a8d8", "d1d7", "d8d7", "h1d1", "e7e6", "b5d7", "f6d7", "b3b8", "d7b8", "d1d8"] := by decide +kernel

/-- Partie légale depuis la position initiale, terminée par un mat. -/
theorem opera_mate : ∃ j, GameCheck.play startInput opera = some j ∧
    Reachable initialState j.state ∧ Checkmate j.state :=
  game_mate opera (by decide +kernel)

#print axioms opera_mate
#print axioms opera_names
