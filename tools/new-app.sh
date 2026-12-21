#!/bin/bash
# Usage: tools/new-app.sh <slug> "<App Name>"  – scaffolds <slug>/ pages; add icon.png and the index.md line yourself.
set -euo pipefail
[ $# -eq 2 ] || { echo "usage: $0 <slug> \"<App Name>\""; exit 1; }
root=$(cd "$(dirname "$0")/.." && pwd); slug=$1; name=$2
[ ! -e "$root/$slug" ] || { echo "$slug already exists"; exit 1; }
mkdir -p "$root/$slug"
cat > "$root/$slug/index.md" <<MD
---
title: $name
icon: /$slug/icon.png
home: /$slug/
---
# $name

Support for $name. TODO: description and contact.

[Privacy policy](privacy)
MD
cat > "$root/$slug/privacy.md" <<MD
---
title: $name privacy policy
icon: /$slug/icon.png
home: /$slug/
---
# $name privacy policy

TODO
MD
echo "Created $slug/. Add $slug/icon.png and a line in index.md:"
echo "- [$name]($slug/): TODO. [Privacy policy]($slug/privacy)."
