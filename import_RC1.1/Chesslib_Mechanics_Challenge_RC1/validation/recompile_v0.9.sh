#!/usr/bin/env bash
# Les chemins sont fournis par l'utilisateur : Lean 4.15.0 et dépendances .olean déjà construites.
set -euo pipefail
: "${LEAN_BIN:?Chemin du binaire lean 4.15.0}"
: "${DEPS_PATH:?Chemins des .olean des dépendances, séparés par :}"
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
export LEAN_PATH="$OUT:$DEPS_PATH"
cd "$ROOT/Lean"
"$LEAN_BIN" --version
for n in FoundationsCandidate Article3Candidate ArticleOneTwoCandidate ArticleOneThreeAudit_v026 Article5Candidate Article9Candidate Chess960Candidate Mechanics; do
  echo "=== $n ==="
  "$LEAN_BIN" --root="$PWD" -o "$OUT/$n.olean" "$n.lean"
  echo 'exit=0'
done
"$LEAN_BIN" "$ROOT/validation/TemporalTests.lean"
echo "TemporalTests exit=0"
"$LEAN_BIN" "$ROOT/validation/AxiomCheck.lean"
