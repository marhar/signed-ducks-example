#!/usr/bin/env bash
# Sign an extension build and put it in the repository.
#
# Usage (from the repository root):
#   ./sign.sh path/to/gsheets.duckdb_extension osx_arm64 v2.0.1
#
# Needs: openssl, an RSA-2048 private key, and a DuckDB source checkout
# (for scripts/compute-extension-hash.sh).
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: $0 EXTENSION_FILE PLATFORM DUCKDB_VERSION" >&2
  echo "  e.g. $0 path/to/gsheets.duckdb_extension osx_arm64 v2.0.1" >&2
  exit 1
fi

EXTENSION_FILE=$1   # unsigned or signed .duckdb_extension build
PLATFORM=$2         # DuckDB platform, e.g. osx_arm64
DUCKDB_VERSION=$3   # DuckDB version the extension targets, e.g. v2.0.1
EXTENSION_NAME=$(basename "$EXTENSION_FILE" .duckdb_extension)
KEY_FILE=${SIGNING_KEY_FILE:-$HOME/.duckdb-signing/signing_key.pem}
PUB_KEY_FILE=${SIGNING_PUB_KEY_FILE:-${KEY_FILE%.pem}.pub}
DUCKDB_SRC=${DUCKDB_SRC:-$HOME/g/duckdb}
# DuckDB looks for extensions at <version>/<platform>/<name>.duckdb_extension.gz
OUTPUT=extensions/$DUCKDB_VERSION/$PLATFORM/$EXTENSION_NAME.duckdb_extension.gz
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "EXTENSION_FILE=$EXTENSION_FILE"
echo "PLATFORM=$PLATFORM"
echo "DUCKDB_VERSION=$DUCKDB_VERSION"
echo "EXTENSION_NAME=$EXTENSION_NAME"
echo "KEY_FILE=$KEY_FILE"
echo "PUB_KEY_FILE=$PUB_KEY_FILE"
echo "DUCKDB_SRC=$DUCKDB_SRC"
echo "OUTPUT=$OUTPUT"

# 1. A build ends with 256 bytes reserved for the signature.
#    Strip them: the signature covers everything before that space.
size=$(wc -c < "$EXTENSION_FILE")
head -c $((size - 256)) "$EXTENSION_FILE" > "$TMP/unsigned"

# 2. Hash it the way DuckDB does: SHA-256 each 1 MiB chunk, then
#    SHA-256 the joined chunk hashes. This is not a plain SHA-256 of the
#    file, so we use DuckDB's own script.
"$DUCKDB_SRC/scripts/compute-extension-hash.sh" "$TMP/unsigned" > "$TMP/hash"

# 3. Sign the hash. digest:sha256 tells openssl the input is already a
#    SHA-256 hash, so it signs it as-is. An RSA-2048 key gives exactly
#    256 bytes, which fills the space removed in step 1.
openssl pkeyutl -sign -in "$TMP/hash" -inkey "$KEY_FILE" -pkeyopt digest:sha256 -out "$TMP/sig"

# 4. Append the signature and gzip. -n leaves out the file name and
#    timestamp, so signing the same build again gives an identical file.
cat "$TMP/unsigned" "$TMP/sig" | gzip -n > "$TMP/signed.gz"

# 5. Verify the signed file before it goes into the repository: unpack
#    it, split off the signature, re-hash the rest, and check the
#    signature with the public key. On failure the script stops here.
gunzip -c "$TMP/signed.gz" > "$TMP/check"
size=$(wc -c < "$TMP/check")
head -c $((size - 256)) "$TMP/check" > "$TMP/check.unsigned"
tail -c 256 "$TMP/check" > "$TMP/check.sig"
"$DUCKDB_SRC/scripts/compute-extension-hash.sh" "$TMP/check.unsigned" > "$TMP/check.hash"
openssl pkeyutl -verify -pubin -inkey "$PUB_KEY_FILE" -pkeyopt digest:sha256 \
  -in "$TMP/check.hash" -sigfile "$TMP/check.sig"

# 6. Move it into place.
mkdir -p "$(dirname "$OUTPUT")"
mv "$TMP/signed.gz" "$OUTPUT"
echo "wrote $OUTPUT"
