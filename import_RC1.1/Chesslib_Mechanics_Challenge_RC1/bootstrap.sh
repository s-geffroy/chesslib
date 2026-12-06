#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
exec python3 "$ROOT/validation/offline.py" bootstrap "$@"
