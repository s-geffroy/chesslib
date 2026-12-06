import Chesslib.MechanicsQualified

/-! Premier contact avec Chesslib Mechanics. Ce fichier n'est pas un moteur
    de jeu : les calculs servent à consulter les définitions qualifiées.
    Porté de RC1.1 (`validation/Quickstart.lean`) ; seul l'import change. -/
open Chesslib Article3 OracleMoves TransitionProofs CastleAudit

def start : Input :=
  ⟨initialMaterial, .white, (fun _ _ => true), none,
    (fun _ => orthodoxOrigin), false⟩

-- Les 20 coups légaux initiaux, dans l'ordre interne de l'énumération.
#eval (legalMoves start).length
#eval (legalMoves start).map moveName

-- e2-e4 : rangée 6, colonne 4 vers rangée 4, colonne 4.
#eval (legalEffect start (.ordinary (6,4) (4,4) none)).isSome

-- Garanties générales (preuves, pas seulement résultats de calcul).
#check enumerate_orthodox
#check Chesslib.ResidualProofs.legalMoves_nodup
#check Chesslib.Chess960Closure.validRankSet_card
#check Chesslib.HistoricalContinuations.historical_implies_abstract
