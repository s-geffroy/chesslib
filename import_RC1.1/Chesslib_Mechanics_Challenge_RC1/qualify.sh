#!/usr/bin/env bash
# Qualification reproductible à partir d'une copie extraite du ZIP RC1.
# Usage : bash qualify.sh /chemin/archives /chemin/travail-neuf [--prepare-only]
set -euo pipefail
# Ne pas laisser un environnement Python optimisé ou Lean externe contourner les contrôles.
unset PYTHONOPTIMIZE PYTHONHOME PYTHONPATH LEAN_PATH LEAN_SRC_PATH LEAN_SYSROOT
export PYTHONNOUSERSITE=1 PYTHONDONTWRITEBYTECODE=1
ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
if (( $# < 2 || $# > 3 )); then echo 'Usage: bash qualify.sh ARCHIVES TRAVAIL_NEUF [--prepare-only]' >&2; exit 64; fi
mode=${3:-}
[[ -z "$mode" || "$mode" == --prepare-only ]] || { echo 'Option inconnue' >&2; exit 64; }
for cmd in python3 sha256sum tar zstd bash tee; do command -v "$cmd" >/dev/null || { echo "Outil manquant : $cmd" >&2; exit 69; }; done
[[ $(uname -s) == Linux && $(uname -m) == x86_64 ]] || { echo 'Le toolchain verrouillé exige Linux x86-64.' >&2; exit 69; }
python3 -c 'import sys; assert sys.version_info >= (3,11), "Python >= 3.11 requis"'
ARCHIVES=$(cd -- "$1" && pwd)
WORK=$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).resolve())' "$2")
[[ ! -e "$WORK" ]] || { echo 'Le dossier de qualification doit être neuf.' >&2; exit 73; }
case "$WORK/" in "$ROOT/"*) echo 'Destination dans les sources interdite' >&2; exit 73;; esac
cd "$ROOT"
python3 validation/integrity.py "$ROOT"
mkdir -p -- "$WORK"
{
  printf 'Projet : %s\n' "$ROOT"; uname -a; python3 --version
  sha256sum SHA256SUMS
  printf 'Mode : %s\n' "${mode:-full}"
} | tee "$WORK/environment.txt"
bash bootstrap.sh --archives "$ARCHIVES" --work "$WORK/runtime" 2>&1 | tee "$WORK/bootstrap.log"
python3 validation/prepare_lake.py --work "$WORK/runtime" --dest "$WORK/lake-workspace" 2>&1 | tee "$WORK/prepare.log"
# Contrôle explicite : aucun artefact Lean compilé avant le build.
if find "$WORK/lake-workspace" -name '*.olean' -type f -print -quit | grep -q .; then
  echo 'Artefact .olean préexistant : abandon.' >&2; exit 1
fi
if [[ "$mode" == --prepare-only ]]; then
  echo 'PREPARATION OK — build et validation NON exécutés' | tee "$WORK/status.txt"; exit 0
fi
LAKE="$WORK/runtime/lean-4.15.0-linux/bin/lake"
(cd "$WORK/lake-workspace" && LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-3}" "$LAKE" --no-cache build) 2>&1 | tee "$WORK/build.log"
(cd "$WORK/lake-workspace" && "$LAKE" --no-cache lean validation/PublicAPITest.lean) 2>&1 | tee "$WORK/public-api.log"
bash validate.sh --work "$WORK/runtime" --lake-workspace "$WORK/lake-workspace" 2>&1 | tee "$WORK/validate.log"
echo 'QUALIFICATION TECHNIQUE OK — revue normative indépendante distincte' | tee "$WORK/status.txt"
