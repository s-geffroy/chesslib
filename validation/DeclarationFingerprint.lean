import Chesslib
/-!
# Empreintes des déclarations élaborées

Pour chaque constante publique (non interne) des modules `Chesslib.*`, affiche
`FP <nom> <genre> <hash type> <hash valeur|-> <hash type normalisé> <hash valeur normalisée|-> <module>`.

- Le hash porte sur le terme élaboré (`Expr.hash`) : il détecte toute
  modification d'énoncé effectivement vue par le noyau, au-delà du texte source.
- La valeur n'est hachée que pour les définitions (les preuves peuvent changer).
- Forme normalisée : chaque référence à un `match` auxiliaire, ou à une instance
  des modules `Chesslib` (nom commençant par `inst`, ou `decSource`), est remplacée
  par l'empreinte normalisée de sa définition ; chaque référence à un théorème,
  par l'empreinte normalisée de son énoncé (non-pertinence des preuves). Deux
  termes qui ne diffèrent que par le nom d'instances, de `match` auxiliaires ou
  de lemmes identiques ont donc la même empreinte normalisée (contrôle C1).

Usage : `lake env lean validation/DeclarationFingerprint.lean > fichier`, puis
comparer deux fichiers (non-régression d'une refactorisation).

Renommage inverse (C2, 2026-12-06), facultatif : si la variable d'environnement
`CHESSLIB_FP_RENAME_BACK` désigne `validation/c2/rename_map.json`, chaque nom de
constante (références, projections, nom affiché, constantes privées) et chaque nom de
module est retraduit vers son nom d'avant C2 avant hachage. Les empreintes obtenues se
comparent alors directement à celles d'avant le renommage : une égalité établit que les
termes élaborés sont identiques au renommage près. Les littéraux de noms (`Name`) contenus
dans les termes, par exemple les genres de syntaxe des macros vendues, ne sont pas retraduits.

Effacement des littéraux (C2), facultatif : si `CHESSLIB_FP_ERASE_LITERALS=1`
(avec ou sans renommage inverse), les chaînes littérales sont remplacées par `""`, les
entiers littéraux par `0`, chaque littéral de nom (`Lean.Name.mkStr*`, `Lean.Name.str`,
`Lean.Name.mkNum`, `Lean.Name.num`) par `Lean.Name.anonymous`, et les paramètres
d'univers sont renommés par position. Sert seulement à établir que les écarts résiduels
du renommage inverse tiennent à ces littéraux (noms complets dans `Repr`, messages et
numéros de ligne de `panic!`, genres de syntaxe des macros, noms hygiéniques d'univers
incluant le nom du module) ; ce mode n'est pas un contrôle de non-régression.
-/
open Lean Elab Command

/-- Table inverse du renommage C2 (nouveau nom -> ancien nom). -/
private structure Back where
  exact : List (Name × Name) := []
  pre : List (Name × Name) := []
  byModule : List (Name × Name × Name) := []
  mods : List (Name × Name) := []
  active : Bool := false
  erase : Bool := false

private def nameOf (s : String) : Name :=
  (s.splitOn ".").foldl (fun n c => if c.isEmpty then n else Name.mkStr n c) .anonymous

private def loadBack : IO Back := do
  let erase := (← IO.getEnv "CHESSLIB_FP_ERASE_LITERALS") == some "1"
  let some path ← IO.getEnv "CHESSLIB_FP_RENAME_BACK" | return { erase }
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
  let d ← IO.ofExcept (j.getObjVal? "declarations")
  let pairs (o : Json) (k : String) : IO (List (Name × Name)) := do
    let a ← IO.ofExcept (o.getObjValAs? (Array (Array String)) k)
    a.toList.mapM fun
      | #[old, new] => pure (nameOf new, nameOf old)
      | _ => throw (IO.userError s!"rename_map : paire attendue ({k})")
  let bm ← IO.ofExcept (d.getObjValAs? (Array (Array String)) "by_module")
  let byModule ← bm.toList.mapM fun
    | #[m, old, new] => pure (nameOf m, nameOf new, nameOf old)
    | _ => throw (IO.userError "rename_map : triplet attendu (by_module)")
  return { exact := ← pairs d "exact", pre := ← pairs d "prefix", byModule,
           mods := ← pairs j "modules", active := true, erase }

private def Back.decl (b : Back) (env : Environment) (mod : Option Name) (n : Name) : Name :=
  match b.exact.lookup n with
  | some o => o
  | none =>
    let m := mod <|> (env.getModuleIdxFor? n).map (fun i => env.header.moduleNames[i.toNat]!)
    match b.byModule.find? (fun (bm, np, _) => m == some bm && np.isPrefixOf n) with
    | some (_, np, op) => n.replacePrefix np op
    | none => match b.pre.find? (fun (np, _) => np.isPrefixOf n) with
      | some (np, op) => n.replacePrefix np op
      | none => n

private def Back.name (b : Back) (env : Environment) (n : Name) : Name :=
  if !b.active then n else
  match privatePrefix? n, privateToUserName? n with
  | some p, some u =>
    let mod := p.getPrefix.replacePrefix `_private .anonymous
    let mod' := (b.mods.lookup mod).getD mod
    Name.append (Name.mkNum (Name.append `_private mod') 0) (b.decl env (some mod) u)
  | _, _ => b.decl env none n

private partial def Back.expr (b : Back) (env : Environment) (e : Expr) : Expr :=
  if !b.active && !b.erase then e else
  e.replace fun
    | .const n us => some (.const (b.name env n) us)
    | .proj s i x => some (.proj (b.name env s) i (b.expr env x))
    | .lit (.strVal _) => if b.erase then some (.lit (.strVal "")) else none
    | .lit (.natVal _) => if b.erase then some (.lit (.natVal 0)) else none
    | e@(.app ..) =>
      match e.getAppFn with
      | .const f _ =>
        if b.erase && (f == ``Lean.Name.str || f == ``Lean.Name.num || f == ``Lean.Name.mkNum ||
            (match f with | .str `Lean.Name s => s.startsWith "mkStr" | _ => false)) then
          some (.const ``Lean.Name.anonymous [])
        else none
      | _ => none
    | _ => none

/-- Paramètres d'univers renommés par position (mode effacement seulement). -/
private def Back.levels (b : Back) (ps : List Name) (e : Expr) : Expr :=
  if !b.erase then e else
  e.instantiateLevelParams ps ((List.range ps.length).map fun i => .param (Name.mkSimple s!"u{i}"))

private def isChesslibConst (env : Environment) (n : Name) : Bool :=
  match env.getModuleIdxFor? n with
  | some idx => (`Chesslib).isPrefixOf env.header.moduleNames[idx.toNat]!
  | none => false

/-- Constantes remplacées par leur contenu lors de la normalisation. Les théorèmes
(y compris les lemmes auxiliaires engendrés par `unfold`, nommés selon le module)
sont remplacés par l'empreinte de leur énoncé : non-pertinence des preuves. -/
private def isTransparentAux (env : Environment) (n : Name) : Bool :=
  Meta.isMatcherCore env n || (env.find? n matches some (.thmInfo _)) ||
    (isChesslibConst env n && (match n with
      | .str _ s => s.startsWith "inst" || s == "decSource"
      | _ => false))

private partial def normalize (back : Back) (env : Environment)
    (cache : IO.Ref (Std.HashMap Name UInt64)) (e : Expr) : IO Expr := do
  let consts := e.getUsedConstants.filter (isTransparentAux env)
  let mut subst : Std.HashMap Name Name := {}
  for c in consts do
    let h ← match (← cache.get)[c]? with
      | some h => pure h
      | none => do
        -- Les définitions auxiliaires ne sont pas récursives : pas de cycle.
        let h ← match env.find? c with
          | some (.thmInfo t) => do
            pure (mixHash 7 (← normalize back env cache (back.levels t.levelParams t.type)).hash)
          | some (.defnInfo d) => do
            let v ← normalize back env cache (back.levels d.levelParams d.value)
            let t ← normalize back env cache (back.levels d.levelParams d.type)
            pure (mixHash v.hash t.hash)
          | _ => pure (hash (back.name env c))
        cache.modify (·.insert c h)
        pure h
    subst := subst.insert c (Name.mkSimple s!"aux_{h}")
  return back.expr env <| e.replace fun
    | .const n us => (subst[n]?).map (Expr.const · us)
    | _ => none

run_cmd do
  let env ← getEnv
  let back ← loadBack
  let cache ← IO.mkRef ({} : Std.HashMap Name UInt64)
  let mut rows : Array String := #[]
  for (n, ci) in env.constants.toList do
    let some idx := env.getModuleIdxFor? n | continue
    let mod := env.header.moduleNames[idx.toNat]!
    unless (`Chesslib).isPrefixOf mod do continue
    if n.isInternalDetail then continue
    let kind := match ci with
      | .defnInfo _ => "def" | .thmInfo _ => "theorem" | .axiomInfo _ => "axiom"
      | .opaqueInfo _ => "opaque" | .inductInfo _ => "inductive" | .ctorInfo _ => "ctor"
      | .recInfo _ => "rec" | .quotInfo _ => "quot"
    let lv := back.levels ci.levelParams
    let nt ← normalize back env cache (lv ci.type)
    let (value, nvalue) ← match ci with
      | .defnInfo d => do
        let nv ← normalize back env cache (lv d.value)
        pure (toString (back.expr env (lv d.value)).hash, toString nv.hash)
      | _ => pure ("-", "-")
    let mod' := (back.mods.lookup mod).getD mod
    rows := rows.push s!"FP {back.name env n} {kind} {(back.expr env (lv ci.type)).hash} {value} {nt.hash} {nvalue} {mod'}"
  for r in rows.qsort (· < ·) do
    IO.println r
  IO.println s!"FINGERPRINT_COUNT {rows.size}"
