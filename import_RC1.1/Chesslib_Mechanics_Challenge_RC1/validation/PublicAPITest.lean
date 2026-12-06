import MechanicsQualified

/-! Test d'accès depuis un unique import public, sans importer directement
les modules internes. Les preuves vérifiées sont réutilisées, non redéfinies. -/
#check Chesslib.M00.Article3.LegalStep
#check Chesslib.M00.Chess960.LegalStep960
#check Chesslib.M00.TransitionProofs.enumerate_orthodox
#check Chesslib.M00.TransitionProofs.enumerate_960
#check Chesslib.M00.ResidualProofs.legalMoves_nodup
#check Chesslib.M00.ResidualProofs.validRankSet_card
#check Chesslib.M00.ResidualProofs.fromStart960_localDomain
#check Chesslib.M00.OracleHistoryCounter.quietBool_eq
#check Chesslib.M00.RepetitionProofs.countOrthodox_eq
#check Chesslib.M00.RepetitionProofs.count960_eq
#check Chesslib.M00.DeadProofs.bishopsOn_dead
#check Chesslib.M00.DeadProofs.loneKnight_dead
#check Chesslib.M00.WallProofs.wall_dead
#check Chesslib.M00.WallProofs.wall960_dead
#check Chesslib.M00.CastleAudit.orthodox_castle_iff_960
#check Chesslib.M00.NormativeClosure.opposite_moves
#check Chesslib.M00.NormativeClosure.opposite_moves960

example : Chesslib.M00.ResidualProofs.validRankSet.card = 960 :=
  Chesslib.M00.ResidualProofs.validRankSet_card

#print axioms Chesslib.M00.ResidualProofs.validRankSet_card
#print axioms Chesslib.M00.TransitionProofs.enumerate_orthodox
#print axioms Chesslib.M00.TransitionProofs.enumerate_960
#print axioms Chesslib.M00.WallProofs.wall_dead

#check Chesslib.M00.HistoricalContinuations.historical_implies_abstract
#check Chesslib.M00.HistoricalContinuations.historical_implies_abstract960
#check Chesslib.M00.HistoricalContinuations.dead_excludes_historical
#check Chesslib.M00.HistoricalContinuations.dead_excludes_historical960
