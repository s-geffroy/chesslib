/-! Recherche textuelle, dans toutes les sources Lean du portage (`Chesslib/`, `Chesslib.lean`,
`validation/`), des marqueurs de preuve incomplète ou de confiance supplémentaire.
Chaque occurrence est affichée pour classement manuel (code ou commentaire).
Complément de l'audit sémantique `EnvironmentAxiomAudit.lean`. Aucun fichier n'est écrit. -/

def markers : List String :=
  ["sorry", "admit", "native_decide", "decide +native", "ofReduceBool", "axiom ",
   "implemented_by", "@[extern", "unsafe", "skipKernelTC", "debug.", "opaque "]

partial def leanFiles (dir : System.FilePath) : IO (Array System.FilePath) := do
  let mut out := #[]
  for e in ← dir.readDir do
    if (← e.path.isDir) then out := out ++ (← leanFiles e.path)
    else if e.path.extension == some "lean" then out := out.push e.path
  return out

def main : IO Unit := do
  let files := (← leanFiles "Chesslib") ++ (← leanFiles "validation") ++ #[("Chesslib.lean" : System.FilePath)]
  let mut hits := 0
  for f in files do
    let lines := (← IO.FS.readFile f).splitOn "\n"
    for i in [0:lines.length] do
      let l := lines[i]!
      for m in markers do
        if (l.splitOn m).length > 1 then
          hits := hits + 1
          IO.println s!"{f}:{i+1}: [{m}] {(l.trimAscii.toString).take 100}"
  IO.println s!"SCAN files={files.size} hits={hits}"

#eval main
