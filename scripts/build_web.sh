#!/usr/bin/env bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FLUTTER_BIN="${FLUTTER_BIN:-flutter}"
cd "$PROJECT_ROOT/website"
npm ci
npm run brand:generate
npm run generate
cd "$PROJECT_ROOT/apps/pack_ping"
"$FLUTTER_BIN" pub get
"$FLUTTER_BIN" build web --base-href /packping/app/
python3 "$PROJECT_ROOT/scripts/assemble_web.py"
