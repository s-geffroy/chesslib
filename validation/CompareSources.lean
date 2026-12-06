import Lean.Data.Json
/-! Comparaison ligne à ligne des sources RC1.1 et des sources portées.

Pour chaque paire (original, portage), affiche les lignes non vides de l'original
absentes du portage (`-`) et les lignes du portage absentes de l'original (`+`),
espaces de bord ignorés. Sert à vérifier que seules les lignes d'import, les
commentaires de portage et les lignes de preuve documentées dans
`PORTAGE_RC1.1.md` diffèrent. Aucun fichier n'est écrit.

2026-12-04 : chaque ligne retirée est classée (import, `#print axioms`, `#eval`,
instance locale centralisée, `maxHeartbeats 0`, en-tête de déclaration, autre).
Échec si une en-tête de déclaration d'origine manque dans un module de
bibliothèque ; pour le fichier vendu réduit (C4), les en-têtes retirées sont listées.

2026-12-06 (renommage C2) : chaque fichier d'origine est comparé au fichier porté
renommé, après application aux lignes d'origine des substitutions `source_rules` de
`validation/c2/rename_map.json` (anciens noms -> nouveaux noms). -/

def rc11 : System.FilePath := "import_RC1.1/Chesslib_Mechanics_Challenge_RC1"

def pairs : List (String × String) :=
  ([("FoundationsCandidate", "Foundations"), ("Article3Candidate", "Article3"),
    ("ArticleOneTwoCandidate", "Article2"), ("ArticleOneThreeAudit_v026", "Reachability"),
    ("Article5Candidate", "Article5"), ("Article9Candidate", "Article9"),
    ("Chess960Candidate", "Chess960")].map fun (o, p) => (s!"Lean/{o}.lean", s!"Chesslib/Mechanics/{p}.lean")) ++
  [("Lean/Mechanics.lean", "Chesslib/Mechanics.lean"),
   ("validation/MechanicsQualified.lean", "Chesslib/MechanicsQualified.lean"),
   ("vendor/Chess.lean/Chess/Basic.lean", "Chesslib/Vendor/Chess/Basic.lean")] ++
  ([("OraclePrelude", "OraclePrelude"), ("OracleMoves", "OracleMoves"),
    ("OracleMoveProofs", "OracleMoveProofs"), ("OracleBridgeCandidate", "OracleBridge"),
    ("OracleHistoryCounter", "OracleHistoryCounter"), ("TransitionProofs", "TransitionProofs"),
    ("RepetitionProofs", "RepetitionProofs"), ("ResidualProofs", "ResidualProofs"),
    ("Chess960Closure", "Chess960Closure"), ("DeadPositionProofs", "DeadPositionProofs"),
    ("WallProofs", "WallProofs"), ("NormativeClosure", "NormativeClosure"),
    ("HistoricalContinuations", "HistoricalContinuations")].map fun (o, p) =>
      (s!"validation/{o}.lean", s!"Chesslib/Validation/{p}.lean"))

/-- Substitutions de renommage C2 (`source_rules`), appliquées dans l'ordre. -/
def sourceRules : IO (List (String × String)) := do
  let j ← IO.ofExcept (Lean.Json.parse (← IO.FS.readFile "validation/c2/rename_map.json"))
  let rs ← IO.ofExcept (j.getObjValAs? (Array (Array String)) "source_rules")
  rs.toList.mapM fun r => match r with
    | #[o, n] => pure (o, n)
    | _ => throw <| IO.userError "source_rules : paire attendue"

def applyRules (rs : List (String × String)) (t : String) : String :=
  rs.foldl (fun acc (o, n) => acc.replace o n) t

def norm (t : String) : List String :=
  (t.splitOn "\n").map (·.trimAscii.toString) |>.filter (· ≠ "")

/-- Classement d'une ligne d'origine absente du portage (C1/C3/C4, 2026-12-04). -/
def category (l : String) : String :=
  let declHeads := ["theorem ", "lemma ", "def ", "abbrev ", "structure ", "inductive ",
    "instance ", "class ", "private theorem ", "private def ", "protected ",
    "noncomputable ", "partial def ", "@[", "macro_rules", "syntax ", "declare_syntax_cat "]
  if l.startsWith "import " then "import"
  else if l.startsWith "#print axioms" then "print_axioms"
  else if l.startsWith "#eval" then "eval"
  else if l.startsWith "local instance" || (l.startsWith "let _ (" && (l.splitOn "Decidable").length > 1)
    || l == "unfold Control" || l == "cases p.kind <;> infer_instance"
    || l == "cases b s <;> infer_instance" then "local_instance"
  else if l == "set_option maxHeartbeats 0 in" then "heartbeats"
  else if declHeads.any (fun h => l.startsWith h) then "DECLARATION"
  else "other"

def vendor : String := "Chesslib/Vendor/Chess/Basic.lean"

def main : IO Unit := do
  let mut totalMinus := 0
  let mut libDecl := 0
  let rs ← sourceRules
  IO.println s!"RENAME_RULES {rs.length}"
  for (o, p) in pairs do
    let a := norm (applyRules rs (← IO.FS.readFile (rc11 / o)))
    let b := norm (← IO.FS.readFile p)
    let minus := a.filter (fun l => !b.contains l)
    let plus := b.filter (fun l => !a.contains l)
    totalMinus := totalMinus + minus.length
    -- Une en-tête dont la signature (texte avant `:=`) subsiste à l'identique n'a
    -- perdu que son corps (ex. `String.mk` → `String.ofList`) : `decl_body`.
    let sig (l : String) : String := ((l.splitOn ":=").headD l).trimAscii.toString
    let category (l : String) : String :=
      let c := category l
      if c == "DECLARATION" && (l.splitOn ":=").length > 1 && b.any (fun x => sig x == sig l) then "decl_body" else c
    let cats := ["import", "print_axioms", "eval", "local_instance", "heartbeats", "decl_body", "DECLARATION", "other"]
    let counts := cats.map fun c => s!"{c}={(minus.filter (category · == c)).length}"
    IO.println s!"PAIR {p} removed={minus.length} added={plus.length} {String.intercalate " " counts}"
    if p == vendor then
      -- Réduction C4 : seules les en-têtes des déclarations retirées sont listées.
      for l in minus.filter (category · == "DECLARATION") do IO.println s!"  vendor-removed {l.take 110}"
    else
      libDecl := libDecl + (minus.filter (category · == "DECLARATION")).length
      for l in minus.filter (fun l => category l == "DECLARATION" || category l == "decl_body" || category l == "other") do
        IO.println s!"  - [{category l}] {l.take 110}"
  IO.println s!"TOTAL removed_original_lines={totalMinus} library_declaration_lines_removed={libDecl}"
  if libDecl != 0 then throw <| IO.userError "Ligne de déclaration d'origine absente d'un module de bibliothèque"
  IO.println "COMPARE_SOURCES_OK"

#eval main
