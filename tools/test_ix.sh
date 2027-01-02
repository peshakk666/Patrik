#!/usr/bin/env bash
# Keep all former routes, add real footsteps and control events on synthetic profiles.
set -euo pipefail
cd "$(dirname "$0")"
if (( !$# )); then
  bash test_viii.sh
  set -- memory_ix controls_ix homecomings_ix spirits lighting_ix polish_ix terrain_ix consistency_ix workshop recovery_ix endurance_ix
fi
exec bash test_viii.sh "$@"
