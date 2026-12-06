import Chesslib
/-!
# Audit des axiomes des théorèmes de la bibliothèque (affichage)

Maintenabilité C3 (2026-12-04) : les 114 commandes `#print axioms` autrefois
placées dans les modules de bibliothèque (bruit de build) sont regroupées ici,
dans l'ordre d'origine, avec le nom complet résolu par Lean. Le contrôle
automatique (axiomes ⊆ {propext, Classical.choice, Quot.sound}) reste
`validation/EnvironmentAxiomAudit.lean` ; ce fichier conserve l'affichage historique.

Usage : `lake env lean validation/LibraryAxiomReport.lean`.
-/


-- Chesslib.Mechanics.Foundations
#print axioms Chesslib.square_card
#print axioms Chesslib.fromRaw_toRaw
#print axioms Chesslib.fromChessCoords_toChessCoords
#print axioms Chesslib.toRaw_injective
#print axioms Chesslib.put_same
#print axioms Chesslib.put_other
#print axioms Chesslib.nonvacuous_empty

-- Chesslib.Mechanics.Article3
#print axioms Chesslib.Article3.rights_monotone
#print axioms Chesslib.Article3.legal_preserves_king_safety
#print axioms Chesslib.Article3.legal_requires_unique_kings

-- Chesslib.Mechanics.Article5
#print axioms Chesslib.Article5.closed_reachable
#print axioms Chesslib.Article5.certificate_no_mate
#print axioms Chesslib.Article5.mate_not_pat
#print axioms Chesslib.Article5.mate_possible_refl
#print axioms Chesslib.Article5.dead_excludes_mate
#print axioms Chesslib.Article5.no_vacuous_opponent_branch

-- Chesslib.Mechanics.Article9
#print axioms Chesslib.Article9.mate_excludes_automatic_draw

-- Chesslib.Mechanics.Reachability
#print axioms Chesslib.Reachability.domain_step_is_legal
#print axioms Chesslib.Reachability.enemy_attack_controls

-- Chesslib.Mechanics.Chess960
#print axioms Chesslib.Chess960.repetition960_refl

-- Chesslib.Validation.Chess960Closure
#print axioms Chesslib.Chess960Closure.backRankCodes_nodup
#print axioms Chesslib.Chess960Closure.backRankCodes_canonical
#print axioms Chesslib.Chess960Closure.rankOfCode_injective_on
#print axioms Chesslib.Chess960Closure.enumeratedRanks_nodup
#print axioms Chesslib.Chess960Closure.enumeratedRanks_card
#print axioms Chesslib.Chess960Closure.initial960_localDomain
#print axioms Chesslib.Chess960Closure.fromStart960_localDomain
#print axioms Chesslib.Chess960Closure.mem_validRankSet
#print axioms Chesslib.Chess960Closure.validRankSet_card

-- Chesslib.Validation.DeadPositionProofs
#print axioms Chesslib.DeadProofs.bishopsOn_dead
#print axioms Chesslib.DeadProofs.loneKnight_dead
#print axioms Chesslib.DeadProofs.bishopsOn960_dead
#print axioms Chesslib.DeadProofs.loneKnight960_dead
#print axioms Chesslib.DeadProofs.two_knights_mate_step
#print axioms Chesslib.DeadProofs.two_knights_mate_possible
#print axioms Chesslib.DeadProofs.two_knights_mate
#print axioms Chesslib.DeadProofs.two_knights_not_dead
#print axioms Chesslib.DeadProofs.branch_capture_legal
#print axioms Chesslib.DeadProofs.branch_cooperate_legal
#print axioms Chesslib.DeadProofs.branch_mate_legal
#print axioms Chesslib.DeadProofs.branch_capture_dead
#print axioms Chesslib.DeadProofs.branch_mate_checkmate
#print axioms Chesslib.DeadProofs.possible_with_dead_reply

-- Chesslib.Validation.NormativeClosure
#print axioms Chesslib.NormativeClosure.opposite_moves
#print axioms Chesslib.NormativeClosure.opposite_moves960

-- Chesslib.Validation.OracleBridge
#print axioms Chesslib.OracleBridge.rights_orthodox
#print axioms Chesslib.OracleBridge.rights_960_ordinary
#print axioms Chesslib.OracleBridge.rights_960_ep
#print axioms Chesslib.OracleBridge.rights_960_castle
#print axioms Chesslib.OracleBridge.castle_allowed_final_guards

-- Chesslib.Validation.OracleHistoryCounter
#print axioms Chesslib.OracleHistoryCounter.zeroingBool_iff
#print axioms Chesslib.OracleHistoryCounter.quietBool_eq

-- Chesslib.Validation.OracleMoveProofs
#print axioms Chesslib.OracleMoves.nextDouble_iff
#print axioms Chesslib.OracleMoves.enemy_iff
#print axioms Chesslib.OracleMoves.ep_iff
#print axioms Chesslib.OracleMoves.promote_iff

-- Chesslib.Validation.RepetitionProofs
#print axioms Chesslib.RepetitionProofs.wing_mem
#print axioms Chesslib.RepetitionProofs.pair_mem
#print axioms Chesslib.RepetitionProofs.bool_eq_iff
#print axioms Chesslib.RepetitionProofs.epBits_orthodox
#print axioms Chesslib.RepetitionProofs.boardBits
#print axioms Chesslib.RepetitionProofs.rightsBits
#print axioms Chesslib.RepetitionProofs.orthodoxKey_iff
#print axioms Chesslib.RepetitionProofs.countOrthodox_eq
#print axioms Chesslib.RepetitionProofs.rightOrigin_iff
#print axioms Chesslib.RepetitionProofs.rightsOrigins
#print axioms Chesslib.RepetitionProofs.epBits_960
#print axioms Chesslib.RepetitionProofs.key960_iff
#print axioms Chesslib.RepetitionProofs.same960Bool_iff
#print axioms Chesslib.RepetitionProofs.count960_eq

-- Chesslib.Validation.ResidualProofs
#print axioms Chesslib.ResidualProofs.noncastle_to_orthodox
#print axioms Chesslib.ResidualProofs.legal960_preserves_localDomain
#print axioms Chesslib.ResidualProofs.reachable960_localDomain
#print axioms Chesslib.ResidualProofs.nodup_flatMap_key
#print axioms Chesslib.ResidualProofs.allSquares_nodup
#print axioms Chesslib.ResidualProofs.pairMoves_nodup
#print axioms Chesslib.ResidualProofs.pairMoves_keys
#print axioms Chesslib.ResidualProofs.sourceMoves_nodup
#print axioms Chesslib.ResidualProofs.sourceMoves_keys
#print axioms Chesslib.ResidualProofs.candidates_nodup
#print axioms Chesslib.ResidualProofs.legalMoves_nodup
#print axioms Chesslib.ResidualProofs.ordinary960_transfer
#print axioms Chesslib.ResidualProofs.castleAllowed_transfer
#print axioms Chesslib.ResidualProofs.legalCastle960_iff
#print axioms Chesslib.ResidualProofs.repetition960_same_legal_moves
#print axioms Chesslib.ResidualProofs.repetition960_iff_same_moves

-- Chesslib.Validation.TransitionProofs
#print axioms Chesslib.TransitionProofs.effect_orthodox
#print axioms Chesslib.TransitionProofs.legalEffect_iff
#print axioms Chesslib.TransitionProofs.legalStep_orthodox
#print axioms Chesslib.TransitionProofs.legalMove_orthodox
#print axioms Chesslib.TransitionProofs.effect_960_ordinary
#print axioms Chesslib.TransitionProofs.effect_960_ep
#print axioms Chesslib.TransitionProofs.effect_960_castle
#print axioms Chesslib.TransitionProofs.legalEffect_960_castle
#print axioms Chesslib.TransitionProofs.legalStep_960
#print axioms Chesslib.TransitionProofs.legalMove_960
#print axioms Chesslib.TransitionProofs.square_mem
#print axioms Chesslib.TransitionProofs.candidates_complete
#print axioms Chesslib.TransitionProofs.mem_legalMoves_iff
#print axioms Chesslib.TransitionProofs.enumerate_orthodox
#print axioms Chesslib.TransitionProofs.enumerate_960

-- Chesslib.Validation.WallProofs
#print axioms Chesslib.WallProofs.wall_closed
#print axioms Chesslib.WallProofs.wall_dead
#print axioms Chesslib.WallProofs.wall960_closed
#print axioms Chesslib.WallProofs.wall960_dead
#print axioms Chesslib.WallProofs.wallExample_wall
#print axioms Chesslib.WallProofs.wallExample_dead
#print axioms Chesslib.WallProofs.wallExample_move
#print axioms Chesslib.CastleAudit.attacked_put_target_iff
#print axioms Chesslib.CastleAudit.orthodox_transit_attack_iff
#print axioms Chesslib.CastleAudit.orthodox_paths_clear_iff
#print axioms Chesslib.CastleAudit.orthodox_castleBoard_eq
#print axioms Chesslib.CastleAudit.orthodox_path_safe_iff
#print axioms Chesslib.CastleAudit.orthodox_castle_iff_960

-- Chesslib.Mechanics.Chess960 : contrôles d'exécution autrefois affichés par
-- `#eval enumeratedRanks.length` et `#eval enumeratedRanks.toFinset.card` (valeur 960,
-- démontrée par `enumeratedRanks_card`) ; convertis en tests `#guard`.
#guard Chesslib.Chess960.enumeratedRanks.length == 960
#guard Chesslib.Chess960.enumeratedRanks.toFinset.card == 960
