#!/bin/bash
# 重建插件市场发布包并校验与源码一致（用法：bash scripts/release/make_marketplace_zip.sh）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT/uni_modules/dange-mx-bottom-nav"
OUT="$ROOT/docs/marketplace/dange-mx-bottom-nav.zip"
[ -d "$SRC" ] || { echo "missing $SRC"; exit 1; }
rm -f "$OUT"
cd "$ROOT/uni_modules"
zip -rq "$OUT" dange-mx-bottom-nav -x "*.DS_Store" -x "__MACOSX/*"
TMP="$(mktemp -d)"
unzip -q "$OUT" -d "$TMP"
if ! diff -rq "$TMP/dange-mx-bottom-nav" "$SRC"; then
  echo "ZIP_MISMATCH"; rm -rf "$TMP"; exit 1
fi
rm -rf "$TMP"
echo "MARKETPLACE_ZIP_OK $(stat -f%z "$OUT") bytes -> $OUT"
