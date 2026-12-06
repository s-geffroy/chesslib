import Chesslib.MechanicsQualified
/-! Contrôles négatifs de `Chesslib.Validation.GameCheck` (vérifiés par le noyau) :
le vérificateur doit rejeter les coups illégaux, et ce rejet est lui-même un théorème. -/
open Chesslib Article3 Article5 OracleMoves GameCheck

def e4e5 : List Move := [.ordinary (6,4) (4,4) none, .ordinary (1,4) (3,4) none]

/-- 1.e4 e5 2.Re3 : le roi ne se déplace que d'une case ; le coup est illégal (relation). -/
theorem king_jump_illegal : ∃ j, GameCheck.play startInput e4e5 = some j ∧
    Reachable initialState j.state ∧ ¬ LegalMove j.state (.ordinary (7,4) (5,4) none) :=
  game_illegal e4e5 _ (by decide +kernel)

/-- La partie contenant ce coup est refusée par `play`. -/
example : (GameCheck.play startInput (e4e5 ++ [.ordinary (7,4) (5,4) none])).isSome = false := by
  decide +kernel

/-- 1.e4 d5 2.e5 f5 : 3.exf6 en passant est légal ; après 1.e4 d5 2.e5 f5 3.Cf3 Cc6,
4.exf6 en passant ne l'est plus (le double pas noir doit être le dernier coup joué). -/
example : (GameCheck.play startInput [.ordinary (6,4) (4,4) none, .ordinary (1,3) (3,3) none,
    .ordinary (4,4) (3,4) none, .ordinary (1,5) (3,5) none, .enPassant (3,4) (2,5)]).isSome = true := by
  decide +kernel
example : (GameCheck.play startInput [.ordinary (6,4) (4,4) none, .ordinary (1,3) (3,3) none,
    .ordinary (4,4) (3,4) none, .ordinary (1,5) (3,5) none, .ordinary (7,6) (5,5) none,
    .ordinary (0,1) (2,2) none, .enPassant (3,4) (2,5)]).isSome = false := by
  decide +kernel

/-- Le mat du lion tronqué (sans Dh4#) n'est pas un mat. -/
example : (GameCheck.play startInput [.ordinary (6,5) (5,5) none, .ordinary (1,4) (3,4) none,
    .ordinary (6,6) (4,6) none]).any mateBool = false := by
  decide +kernel

#print axioms king_jump_illegal

/-- Extension 1 (pat) : la position finale du mat du lion n'est pas un pat,
et la position initiale non plus (des coups légaux existent). -/
example : (GameCheck.play startInput [.ordinary (6,5) (5,5) none, .ordinary (1,4) (3,4) none,
    .ordinary (6,6) (4,6) none, .ordinary (0,3) (4,7) none]).any stalemateBool = false := by
  decide +kernel
example : stalemateBool startInput = false := by decide +kernel
