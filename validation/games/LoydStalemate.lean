import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `loyd_stalemate.pgn`
    (sha256 7dd0d9f80816f58c6c7c84247d8c3ce3d4eb71ce9f15b35dbc55e1b05a7ed45b), python-chess 1.11.2 :
    19 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck

def loydStalemate : List Move := [
  .ordinary (6,4) (5,4) none,
  .ordinary (1,0) (3,0) none,
  .ordinary (7,3) (3,7) none,
  .ordinary (0,0) (2,0) none,
  .ordinary (3,7) (3,0) none,
  .ordinary (1,7) (3,7) none,
  .ordinary (6,7) (4,7) none,
  .ordinary (2,0) (2,7) none,
  .ordinary (3,0) (1,2) none,
  .ordinary (1,5) (2,5) none,
  .ordinary (1,2) (1,3) none,
  .ordinary (0,4) (1,5) none,
  .ordinary (1,3) (1,1) none,
  .ordinary (0,3) (5,3) none,
  .ordinary (1,1) (0,1) none,
  .ordinary (5,3) (1,7) none,
  .ordinary (0,1) (0,2) none,
  .ordinary (1,5) (2,6) none,
  .ordinary (0,2) (2,4) none]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem loydStalemate_names : loydStalemate.map moveName =
    ["e2e3", "a7a5", "d1h5", "a8a6", "h5a5", "h7h5", "h2h4", "a6h6", "a5c7", "f7f6", "c7d7", "e8f7", "d7b7", "d8d3", "b7b8", "d3h7", "b8c8", "f7g6", "c8e6"] := by decide +kernel

/-- Partie légale depuis la position initiale, terminée par un pat. -/
theorem loydStalemate_stalemate : ∃ j, GameCheck.play startInput loydStalemate = some j ∧
    Reachable initialState j.state ∧ Stalemate j.state :=
  game_stalemate loydStalemate (by decide +kernel)

#print axioms loydStalemate_stalemate
#print axioms loydStalemate_names
