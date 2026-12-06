#!/usr/bin/env bash
# Exige les .olean Mechanics et dépendances déjà compilés, et python-chess 1.11.2.
set -euo pipefail
: "${LEAN:?chemin vers lean 4.15.0}"
: "${LEAN_PATH:?chemins des .olean de Mechanics et de ses dépendances}"
ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
OUT=${1:-"$(mktemp -d)"}
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
"$LEAN" --version
"$LEAN" --root="$ROOT" -o "$OUT/OraclePrelude.olean" "$ROOT/OraclePrelude.lean"
export LEAN_PATH="$OUT:$LEAN_PATH"
python3 "$ROOT/oracle.py" --lean "$LEAN" --out "$OUT"
printf 'Résultats : %s\n' "$OUT"
