#!/usr/bin/env bash
# Sign an extension build and put it in the repository.
# Usage: ./sign.sh path/to/gsheets.duckdb_extension osx_arm64 v2.0.1
set -euo pipefail

FILE=$1 PLAT=$2 DV=$3
EXT=$(basename "$FILE" .duckdb_extension)
KEY=${SIGNING_KEY:-$HOME/.duckdb-signing/signing_key.pem}
DUCKDB_SRC=${DUCKDB_SRC:-$HOME/g/duckdb_gsheets/duckdb}
TMP=$(mktemp -d)

size=$(wc -c < "$FILE")
head -c $((size - 256)) "$FILE" > "$TMP/$EXT.unsigned"
"$DUCKDB_SRC/scripts/compute-extension-hash.sh" "$TMP/$EXT.unsigned" > "$TMP/$EXT.hash"
openssl pkeyutl -sign -in "$TMP/$EXT.hash" -inkey "$KEY" -pkeyopt digest:sha256 -out "$TMP/$EXT.sig"
mkdir -p "extensions/$DV/$PLAT"
cat "$TMP/$EXT.unsigned" "$TMP/$EXT.sig" | gzip -n > "extensions/$DV/$PLAT/$EXT.duckdb_extension.gz"
rm -rf "$TMP"
echo "wrote extensions/$DV/$PLAT/$EXT.duckdb_extension.gz"
