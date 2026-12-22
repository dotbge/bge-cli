#!/usr/bin/env bash
#
# folder-archive-dryrun-and-extract.sh — bundle a folder into a single .bge archive
# (hiding all internal filenames), preview extraction with --dry-run, and safely extract
# in RAM without writing temporary plaintext ZIP files.
#
set -euo pipefail

BGE="${BGE_BIN:-bge}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export BGE_HOME="$TMP/bge-home"
export BGE_DEMO_PW="synthetic-demo-passphrase-only"

mkdir -p "$TMP/client-pack/nested"
printf 'contract body\n' > "$TMP/client-pack/contract.txt"
printf 'appendix body\n' > "$TMP/client-pack/nested/appendix.txt"

echo "1) Dry-run archive encrypt:"
"$BGE" encrypt "$TMP/client-pack" -a --password-env BGE_DEMO_PW -o "$TMP/opaque-delivery.bge" --dry-run --json

echo "2) Real archive encrypt + inline verify:"
"$BGE" encrypt "$TMP/client-pack" -a --password-env BGE_DEMO_PW -o "$TMP/opaque-delivery.bge" --verify --json

echo "3) Dry-run safe archive extraction (reports exact inner directory path):"
mkdir -p "$TMP/out"
"$BGE" decrypt "$TMP/opaque-delivery.bge" --password-env BGE_DEMO_PW -x -o "$TMP/out" --dry-run --json

echo "4) Real safe archive extraction (RAM-only ZIP decode + symlink/CRC32/dir guards):"
"$BGE" decrypt "$TMP/opaque-delivery.bge" --password-env BGE_DEMO_PW -x -o "$TMP/out" --json
cmp "$TMP/client-pack/contract.txt" "$TMP/out/client-pack/contract.txt"
cmp "$TMP/client-pack/nested/appendix.txt" "$TMP/out/client-pack/nested/appendix.txt"
echo "OK — archive round-trip verified."
