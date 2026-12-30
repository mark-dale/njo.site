#!/bin/bash
# Usage: tools/dummy-manifest.sh <project> <folder> <version>...
# Writes a TEST manifest listing the given versions with made-up checksums and NO
# binaries, so the device's update screen can be tried before a real release exists
# (choosing Install then fails with a 404, which is the expected result).
#   <folder> = "." for the real manifest the device uses by default, or e.g. "test/oldest"
# Running release-firmware.sh later rewrites ./manifest.json from the real binaries
# only, so the dummy entries disappear. Does not commit.
set -euo pipefail
[ $# -ge 3 ] || { echo "usage: $0 <project> <folder|.> <version>..."; exit 1; }
project=$1; folder=$2; shift 2
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/tools/manifest-lib.sh"
dir="$root/$project/firmware/$folder"; mkdir -p "$dir"
fake=$(printf '0%.0s' $(seq 64))
entries=()
for v in $(printf '%s\n' "$@" | sort -t. -k1,1n -k2,2n -k3,3n -k4,4n); do
  entries+=("$(json_entry "$v" "$SITE_URL/$project/firmware/dummy/$project-$v.bin" "$fake")")
done
write_manifest "$dir/manifest.json" "${entries[@]}"
echo "Wrote $dir/manifest.json (dummy, no binaries):"; cat "$dir/manifest.json"
