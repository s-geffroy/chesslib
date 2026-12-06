import Lake
open Lake DSL

package chesslibMechanics where
  version := v!"1.0.0-rc1.1"

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "9837ca9d65d9de6fad1ef4381750ca688774e608"
require Chess from "vendor/Chess.lean"

/-- Noyau relationnel, sans dépendance aux oracles de test. -/
@[default_target]
lean_lib Mechanics where
  srcDir := "Lean"
  roots := #[`Mechanics, `FoundationsCandidate, `Article3Candidate,
    `ArticleOneTwoCandidate, `ArticleOneThreeAudit_v026, `Article5Candidate,
    `Article9Candidate, `Chess960Candidate]

/-- Interface des adaptateurs et preuves qualifiées. Pas de code Python importé. -/
@[default_target]
lean_lib MechanicsQualified where
  srcDir := "validation"
  roots := #[`MechanicsQualified, `OraclePrelude, `OracleMoves, `OracleMoveProofs,
    `OracleBridgeCandidate, `OracleHistoryCounter, `TransitionProofs,
    `RepetitionProofs, `ResidualProofs, `Chess960Closure, `DeadPositionProofs,
    `WallProofs, `NormativeClosure, `HistoricalContinuations]
