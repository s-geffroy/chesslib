#!/usr/bin/env bash
# Prepares a GitHub Codespace (or any dev container) for verifying Chesslib.
# Status: not yet tested in a real Codespace (to be validated later).
# See VERIFYING.md. Lean's version is pinned by `lean-toolchain`, Mathlib's by
# `lake-manifest.json`, python-chess's by `validation/ci/requirements-tools.txt`.
set -euo pipefail

if ! command -v elan >/dev/null 2>&1; then
  curl -sSfL https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --default-toolchain none
fi
export PATH="$HOME/.elan/bin:$PATH"

lake exe cache get          # precompiled Mathlib
lake build Chesslib         # checks every proof of the library

python3 -m pip install --require-hashes -r validation/ci/requirements-tools.txt

echo "Chesslib is ready. Next step: VERIFYING.md, section 2."
