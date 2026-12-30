# Shared by release-firmware.sh and dummy-manifest.sh (sourced, not run).
# Manifest: {"releases":[{"version":"…","url":"…","sha256":"…"},…]}, compact, newest last.
# The device (src/OtaVersions.h) offers every newer version as an upgrade and only
# the next-older one as a downgrade, so the manifest simply lists every release.
SITE_URL="https://mark-dale.github.io/njo.site"   # files live at <app>/firmware/

# json_entry <version> <url> <sha256>
json_entry() { printf '{"version":"%s","url":"%s","sha256":"%s"}' "$1" "$2" "$3"; }

# write_manifest <file> <entry>...   (entries already in version order)
write_manifest() {
  local file=$1; shift
  local out='{"releases":[' sep=''
  for e in "$@"; do out="$out$sep$e"; sep=','; done
  printf '%s]}\n' "$out" > "$file"
}
