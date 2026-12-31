#!/usr/bin/env bash
# Keep the entire VII regression set. Explicit arguments select individual scenes.
set -euo pipefail
cd "$(dirname "$0")"
if (( !$# )); then
  bash test_vii.sh
  set -- ripples cartography playability returns approaches tisovka lany
fi
exec bash test_vii.sh "$@"
