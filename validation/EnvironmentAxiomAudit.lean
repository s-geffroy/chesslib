import Chesslib
import Lean.Util.CollectAxioms

/-! Audit exhaustif par module d'origine, non par liste manuelle de théorèmes.
On inspecte toutes les constantes importées (définitions, théorèmes publics
et privés, auxiliaires, inductifs). Les modules d'agrégation sans déclaration
sont autorisés. Les axiomes rencontrés transitivement doivent appartenir à
la liste autorisée. Les constantes unsafe/partial sont comptées séparément :
elles ne sont pas des preuves du noyau ; le code compilé des oracles a une
frontière de confiance distincte. Le noyau Lean et les binaires utilisés restent de confiance.

Porté de RC1.1 (`validation/EnvironmentAxiomAudit.lean`) : noms de modules du
portage Lean 4.35.0, ajout de la racine d'agrégation `Chesslib`.
2026-12-04 (C1) : ajout des modules d'instances partagées `Decidable`, `Decidable960` ;
(B4) ajout de `VendorPortEquivalence`. 2026-12-05 : ajout de `GameCheck`, `GameHistoryCheck`, `GameSegments`, `FenCheck`, `Game960Check`, `Game960Segments`, `Fen960Check`, `ForcedMate`. -/
open Lean Elab Command
set_option maxHeartbeats 0 in
run_cmd do
  let env ← getEnv
  let modules : List Name := [
    `Chesslib.Vendor.Chess.Basic, `Chesslib.Mechanics.Foundations,
    `Chesslib.Mechanics.Article3, `Chesslib.Mechanics.Article2,
    `Chesslib.Mechanics.Reachability, `Chesslib.Mechanics.Article5,
    `Chesslib.Mechanics.Article9, `Chesslib.Mechanics.Chess960,
    `Chesslib.Mechanics.Instances, `Chesslib.Mechanics.Instances960,
    `Chesslib.Mechanics, `Chesslib.Validation.OraclePrelude, `Chesslib.Validation.OracleMoves,
    `Chesslib.Validation.OracleMoveProofs, `Chesslib.Validation.OracleBridge,
    `Chesslib.Validation.OracleHistoryCounter, `Chesslib.Validation.TransitionProofs,
    `Chesslib.Validation.RepetitionProofs, `Chesslib.Validation.ResidualProofs,
    `Chesslib.Validation.Chess960Closure, `Chesslib.Validation.DeadPositionProofs,
    `Chesslib.Validation.WallProofs, `Chesslib.Validation.NormativeClosure,
    `Chesslib.Validation.HistoricalContinuations, `Chesslib.Validation.VendorPortEquivalence,
    `Chesslib.Validation.GameCheck,
    `Chesslib.Validation.GameHistoryCheck,
    `Chesslib.Validation.GameSegments,
    `Chesslib.Validation.FenCheck,
    `Chesslib.Validation.Game960Check,
    `Chesslib.Validation.Game960Segments,
    `Chesslib.Validation.Fen960Check,
    `Chesslib.Validation.ForcedMate,
    `Chesslib.MechanicsQualified, `Chesslib]
  let aggregators : List Name := [`Chesslib.Mechanics, `Chesslib.MechanicsQualified, `Chesslib]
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
    if names.isEmpty && !aggregators.contains mod then
      throwError "Module sans constante : {mod}"
    -- Port Lean 4.35.0 : l'API interne `CollectAxioms.M` n'existe plus ; on
    -- utilise la fonction publique `Lean.collectAxioms`, constante par constante.
    let mut axs : Array Name := #[]
    for n in names do
      let a ← liftCoreM (Lean.collectAxioms n)
      for ax in a do
        unless axs.contains ax do axs := axs.push ax
    for ax in axs do
      unless allowed.contains ax do throwError "Axiome non autorisé dans {mod}: {ax}"
    total := total + names.size
    thms := thms + nThms
    logInfo m!"AUDIT_MODULE {mod} {names.size} {nThms} excluded_unsafe_partial={skipped} axioms={axs.toList}"
  logInfo m!"ENVIRONMENT_AUDIT_OK modules={modules.length} declarations={total} theorems={thms} excluded_unsafe_partial={excluded}"
