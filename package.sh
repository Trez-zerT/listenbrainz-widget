#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

version="${1:-$(sed -n 's/.*"Version": "\([^"]*\)".*/\1/p' metadata.json | head -n1)}"
mkdir -p build
out="build/listenbrainz-widget-${version}.plasmoid"

rm -f "$out"
if command -v zip >/dev/null 2>&1; then
    zip -qr "$out" metadata.json contents
else
    python3 - "$out" <<'PY'
import os
import sys
import zipfile

out = sys.argv[1]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as archive:
    archive.write("metadata.json", "metadata.json")
    for root, _dirs, files in os.walk("contents"):
        for name in files:
            path = os.path.join(root, name)
            archive.write(path, path)
PY
fi
echo "Built $out"
