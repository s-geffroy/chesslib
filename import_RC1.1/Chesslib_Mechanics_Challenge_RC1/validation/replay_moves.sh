#!/usr/bin/env bash
# Rejoue les comparaisons ; aucune dépendance externe n'est téléchargée.
set -euo pipefail
: "${LEAN:?chemin de lean 4.15.0}"
: "${LEAN_PATH:?répertoires de .olean Mechanics et dépendances}"
ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
OUT=${1:-"$(mktemp -d)"}
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
"$LEAN" --version
"$LEAN" --root="$ROOT" -o "$OUT/OraclePrelude.olean" "$ROOT/OraclePrelude.lean"
export LEAN_PATH="$OUT:$LEAN_PATH"
"$LEAN" --root="$ROOT" -o "$OUT/OracleMoves.olean" "$ROOT/OracleMoves.lean"
python3 "$ROOT/oracle_moves.py" --lean "$LEAN" --out "$OUT" --batch-size "${BATCH_SIZE:-8}" --workers "${WORKERS:-4}"
