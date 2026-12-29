#!/usr/bin/env bash
# Stejné izolované profily a kontrola chyb jako v VI. VI_PACK přijímá absolutní cestu.
set -euo pipefail
if (( !$# )); then
    set -- graph codex labyrinth cycles_vii smoke footpaths passage veil ways fox byti patrik glades editor_byti mix export_check
fi
exec bash "$(dirname "$0")/test_vi.sh" "$@"
