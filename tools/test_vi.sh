#!/usr/bin/env bash
# Linux only. One isolated temporary profile per test. Keep logs for diagnosis.
set -euo pipefail
cd "$(dirname "$0")/../game"
root=$(mktemp -d "${TMPDIR:-/tmp}/patrik-vi.XXXXXXXX")
echo "Výsledky v $root"
export VI_ISOLATED=yes
export XDG_CONFIG_HOME="$root/config"
pack=()
if [[ -n "${VI_PACK:-}" ]]; then
    pack=(--main-pack "$VI_PACK")
fi
if (( !$# )); then
    set -- graph veil footpaths byti ways fox editor_byti mix smoke patrik glades export_check
fi
for test_name in "$@"; do
    [[ "$test_name" =~ ^[a-z0-9_]+$ && -f "echo/tests/$test_name.gd" ]]
    export XDG_DATA_HOME
    XDG_DATA_HOME=$(mktemp -d "$root/$test_name.XXXXXXXX")
    if [[ "$test_name" = veil && -n "${VI_SYNTHETIC_V:-}" ]]; then
        target="$XDG_DATA_HOME/godot/app_userdata/Patrik, cesta za Elohim"
        mkdir -p "$target"
        cp -- "$VI_SYNTHETIC_V" "$target/byti2-pout.json"
    fi
    extra=()
    if [[ "$test_name" = export_check ]]; then extra=(-- --open-npc-editor); fi
    if [[ "$test_name" = passage ]]; then extra=(-- --full); fi
    godot --headless "${pack[@]}" --script "$PWD/echo/tests/$test_name.gd" "${extra[@]}" 2>&1 | tee "$XDG_DATA_HOME/run.log"
    if grep -Eq 'SCRIPT ERROR:|^ERROR:|^FAIL ' "$XDG_DATA_HOME/run.log"; then exit 1; fi
done
