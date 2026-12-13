#!/usr/bin/env bash
# Point a catalog entry at a built .wmplug: writes that file's real sha256 and
# size into catalog.json. Never edit those two fields by hand.
#
# usage: tools/update.sh <file.wmplug> [plugin-id]
set -euo pipefail

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
  echo "usage: tools/update.sh <file.wmplug> [plugin-id]" >&2
  exit 2
fi

pkg="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
[ -f "$pkg" ] || { echo "no such file: $pkg" >&2; exit 1; }

cd "$(dirname "$0")/.."

python3 - "$pkg" "${2:-}" <<'PY'
import hashlib
import json
import sys
from pathlib import Path

package = Path(sys.argv[1])
wanted = sys.argv[2]
path = Path("catalog.json")
catalog = json.loads(path.read_text(encoding="utf-8"))
entries = catalog.get("plugins") or []

if wanted:
    matches = [entry for entry in entries if entry.get("id") == wanted]
elif len(entries) == 1:
    matches = entries
else:
    sys.exit("catalog.json has more than one plugin; pass its id")

if not matches:
    sys.exit(f"catalog.json has no entry with id {wanted!r}")

data = package.read_bytes()
digest = hashlib.sha256(data).hexdigest()
for entry in matches:
    entry["sha256"] = digest
    entry["size"] = len(data)

path.write_text(json.dumps(catalog, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print(f"{matches[0]['id']}: {len(data)} bytes, sha256 {digest}")
PY
