import Chesslib.MechanicsQualified
/-! Généré par `validation/games/pgn2lean.py` depuis `special_moves.pgn`
    (sha256 90b4aa1ccc41874355f9dcef001779ba829c6369c294479a20412042d60e3089), python-chess 1.11.2 :
    10 demi-coups. Les théorèmes sont vérifiés par le noyau Lean. -/
open Chesslib Article3 Article5 OracleMoves GameCheck

def specialMoves : List Move := [
  .ordinary (6,4) (4,4) none,
  .ordinary (0,6) (2,5) none,
  .ordinary (4,4) (3,4) none,
  .ordinary (1,3) (3,3) none,
  .enPassant (3,4) (2,3),
  .ordinary (1,4) (2,4) none,
  .ordinary (2,3) (1,2) none,
  .ordinary (0,5) (2,3) none,
  .ordinary (1,2) (0,1) (some .knight),
  .castle .short]

/-- Aller-retour : la traduction python-chess -> Chesslib redonne les coups lus. -/
theorem specialMoves_names : specialMoves.map moveName =
    ["e2e4", "g8f6", "e4e5", "d7d5", "e5d6", "e7e6", "d6c7", "f8d6", "c7b8n", "O-O"] := by decide +kernel

/-- Partie légale depuis la position initiale. -/
theorem specialMoves_legal : ∃ j, GameCheck.play startInput specialMoves = some j ∧
    Reachable initialState j.state :=
  game_legal specialMoves (by decide +kernel)

#print axioms specialMoves_legal
#print axioms specialMoves_names
