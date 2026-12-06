import Chesslib.MechanicsQualified

/-! Test d'accès depuis un unique import public, sans importer directement
les modules internes. Les preuves vérifiées sont réutilisées, non redéfinies.
Porté de RC1.1 (`validation/PublicAPITest.lean`) ; seul l'import change. -/
#check Chesslib.Article3.LegalStep
#check Chesslib.Chess960.LegalStep960
#check Chesslib.TransitionProofs.enumerate_orthodox
#check Chesslib.TransitionProofs.enumerate_960
#check Chesslib.ResidualProofs.legalMoves_nodup
#check Chesslib.Chess960Closure.validRankSet_card
#check Chesslib.Chess960Closure.fromStart960_localDomain
#check Chesslib.OracleHistoryCounter.quietBool_eq
#check Chesslib.RepetitionProofs.countOrthodox_eq
#check Chesslib.RepetitionProofs.count960_eq
#check Chesslib.DeadProofs.bishopsOn_dead
#check Chesslib.DeadProofs.loneKnight_dead
#check Chesslib.WallProofs.wall_dead
#check Chesslib.WallProofs.wall960_dead
#check Chesslib.CastleAudit.orthodox_castle_iff_960
#check Chesslib.NormativeClosure.opposite_moves
#check Chesslib.NormativeClosure.opposite_moves960

example : Chesslib.Chess960Closure.validRankSet.card = 960 :=
  Chesslib.Chess960Closure.validRankSet_card

#print axioms Chesslib.Chess960Closure.validRankSet_card
#print axioms Chesslib.TransitionProofs.enumerate_orthodox
#print axioms Chesslib.TransitionProofs.enumerate_960
#print axioms Chesslib.WallProofs.wall_dead

#check Chesslib.HistoricalContinuations.historical_implies_abstract
#check Chesslib.HistoricalContinuations.historical_implies_abstract960
#check Chesslib.HistoricalContinuations.dead_excludes_historical
#check Chesslib.HistoricalContinuations.dead_excludes_historical960
