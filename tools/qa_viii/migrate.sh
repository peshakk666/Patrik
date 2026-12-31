#!/usr/bin/env bash
# Pass two PCKs, never point this at a player profile.
set -euo pipefail
old=$(realpath "$1")
new=$(realpath "$2")
cd "$(dirname "$0")/../../game"
profile=$(mktemp -d)
export XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" VI_ISOLATED=yes
echo "QA profile $profile"
run_pack () {
  MODE="$1" godot --headless --main-pack "$2" --script "$PWD/../tools/qa_viii/${MIGRATION_SCRIPT:-roundtrip}.gd" 2>&1 | tee "$profile/$1.log"
  grep -q '^MIGRATION .* 0 errors' "$profile/$1.log"
  if grep -Eq '^FAIL |^ERROR:|^SCRIPT ERROR:' "$profile/$1.log"; then exit 1; fi
}
run_pack "${WRITE_MODE:-write7}" "$old"
run_pack "${READ_MODE:-read8}" "$new"
