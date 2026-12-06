#!/bin/bash
set -euo pipefail
cd /mnt/data/Chesslib_Mechanics_v0.10/Lean
export LEAN_PATH=/tmp/mech10_olean:/tmp/chesslib_offline/olean:/tmp/chesslib_build
L=/mnt/data/lean_runtime/lean-4.15.0-linux/bin/lean
$L --version
for n in FoundationsCandidate Article3Candidate ArticleOneTwoCandidate ArticleOneThreeAudit_v026 Article5Candidate Article9Candidate Chess960Candidate Mechanics; do
 echo "=== $n ==="
 $L --root="$PWD" -o /tmp/mech10_olean/$n.olean "$n.lean"
 echo 'exit=0'
done
