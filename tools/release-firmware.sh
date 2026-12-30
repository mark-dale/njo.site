#!/bin/bash
# Usage: tools/release-firmware.sh <project> <firmware.bin> <version>
# Copies the binary to <project>/firmware/<project>-<version>.bin, then rewrites
# manifest.json to list EVERY binary in that folder (oldest to newest). Any number
# of versions can exist: the device offers all newer ones as upgrades and only the
# next-older one as a downgrade. Does not commit. Binaries are kept: a user can only
# step back one release at a time, so each older one must stay downloadable.
set -euo pipefail
[ $# -eq 3 ] || { echo "usage: $0 <project> <firmware.bin> <version>"; exit 1; }
project=$1; bin=$2; version=$3
[ -f "$bin" ] || { echo "no such file: $bin"; exit 1; }
case "$version" in *[!0-9.]*|"" ) echo "version must be dotted numbers, e.g. 1.4 or 0.2.0"; exit 1;; esac
# The device compares its compiled-in version with the manifest, so they must agree.
grep -aqF "$version" "$bin" || { echo "the binary does not contain the string '$version'; set AIRSENSE_VERSION in src/Version.h and rebuild"; exit 1; }
root=$(cd "$(dirname "$0")/.." && pwd)
. "$root/tools/manifest-lib.sh"
dir="$root/$project/firmware"; mkdir -p "$dir"
cp "$bin" "$dir/$project-$version.bin"

entries=()
for f in $(ls "$dir"/"$project"-*.bin | sed "s#.*/$project-##; s#\.bin\$##" | sort -t. -k1,1n -k2,2n -k3,3n -k4,4n); do
  name="$project-$f.bin"
  sha=$(shasum -a 256 "$dir/$name" | cut -d' ' -f1)
  entries+=("$(json_entry "$f" "$SITE_URL/$project/firmware/$name" "$sha")")
done
write_manifest "$dir/manifest.json" "${entries[@]}"
echo "Wrote $dir/manifest.json with ${#entries[@]} release(s):"; cat "$dir/manifest.json"
echo "Review, then commit and push to publish."
