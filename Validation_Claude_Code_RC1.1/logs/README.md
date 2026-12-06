# Journaux bruts — validation du portage RC1.1 (Lean 4.35.0)

Lean Guard interdit la redirection de sortie (`> fichier`) et l'exécution en
arrière-plan. Les fichiers de ce dossier sont donc des **transcriptions
intégrales** des sorties standard reçues par l'outil d'exécution, pour chaque
commande listée, le 2026-12-04, dans le devcontainer Lean Workspace.
Exception signalée : `lake build` (sortie de plusieurs centaines de lignes
d'informations `#print axioms` rejouées) n'est transcrit que par ses
avertissements et sa ligne finale.

Toutes les commandes ont été lancées depuis la racine du projet
`/workspaces/lean-lite/projects/Chesslib`. Code de sortie 0 sauf mention.
