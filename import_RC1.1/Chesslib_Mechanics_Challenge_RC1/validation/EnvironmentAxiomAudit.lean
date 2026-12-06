import MechanicsQualified
import Lean.Util.CollectAxioms

/-! Audit exhaustif par module d'origine, non par liste manuelle de théorèmes.
On inspecte toutes les constantes importées (définitions, théorèmes publics
et privés, auxiliaires, inductifs). Les modules d'agrégation sans déclaration
sont autorisés. Les axiomes rencontrés transitivement doivent appartenir à
la liste autorisée. Les constantes unsafe/partial sont comptées séparément :
elles ne sont pas des preuves du noyau ; le code compilé des oracles a une
frontière de confiance distincte. Le noyau Lean et les binaires utilisés restent de confiance. -/
open Lean Elab Command
set_option maxHeartbeats 0 in
run_cmd do
  let env ← getEnv
  let modules : List Name := [
    `Chess.Basic, `FoundationsCandidate, `Article3Candidate, `ArticleOneTwoCandidate,
    `ArticleOneThreeAudit_v026, `Article5Candidate, `Article9Candidate, `Chess960Candidate,
    `Mechanics, `OraclePrelude, `OracleMoves, `OracleMoveProofs, `OracleBridgeCandidate,
    `OracleHistoryCounter, `TransitionProofs, `RepetitionProofs, `ResidualProofs,
    `Chess960Closure, `DeadPositionProofs, `WallProofs, `NormativeClosure,
    `HistoricalContinuations, `MechanicsQualified]
  let allowed : List Name := [`propext, `Classical.choice, `Quot.sound]
  let mut total := 0
  let mut thms := 0
  let mut excluded := 0
  for mod in modules do
    let some idx := env.getModuleIdx? mod | throwError "Module absent : {mod}"
    let allNames := env.constants.fold (fun acc n _ =>
      if env.getModuleIdxFor? n == some idx then acc.push n else acc) (#[] : Array Name)
    let names := allNames.filter fun n => match env.find? n with
      | some ci => !ci.isUnsafe && !ci.isPartial
      | none => false
    let skipped := allNames.size - names.size
    excluded := excluded + skipped
    let nThms := names.foldl (fun k n => match env.find? n with
      | some (.thmInfo _) => k + 1
      | _ => k) 0
    if names.isEmpty && mod != `Mechanics && mod != `MechanicsQualified then
      throwError "Module sans constante : {mod}"
    let (_, result) := ((do
      for n in names do CollectAxioms.collect n : CollectAxioms.M Unit).run env).run {}
    for ax in result.axioms do
      unless allowed.contains ax do throwError "Axiome non autorisé dans {mod}: {ax}"
    total := total + names.size
    thms := thms + nThms
    logInfo m!"AUDIT_MODULE {mod} {names.size} {nThms} excluded_unsafe_partial={skipped} axioms={result.axioms.toList}"
  logInfo m!"ENVIRONMENT_AUDIT_OK modules={modules.length} declarations={total} theorems={thms} excluded_unsafe_partial={excluded}"
