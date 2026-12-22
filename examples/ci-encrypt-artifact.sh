#!/usr/bin/env bash
#
# ci-encrypt-artifact.sh — encrypt a build artifact in CI using ONLY a public .bgekey
# card (no private keys or passphrases in CI) and verify framing + Key ID before upload.
#
set -euo pipefail

BGE="${BGE_BIN:-bge}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export BGE_HOME="$TMP/bge-home"

# Simulate a public .bgekey checked into CI or fetched from build config (no private key in CI!)
"$BGE" keygen -o "$TMP/release-owner" --json >/dev/null
"$BGE" card "$TMP/release-owner.pub.pem" -n "ReleaseOwner" -o "$TMP/owner.bgekey" --json >/dev/null
OWNER_ID="$("$BGE" contact add "$TMP/owner.bgekey" --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["keyId"])')"

# Synthetic build artifact
printf 'build=2026.12.22\nstatus=ok\n' > "$TMP/build-artifact.log"

# Encrypt with strict pinned Key ID + inline post-write verification
"$BGE" encrypt "$TMP/build-artifact.log" \
  --recipient-id "$OWNER_ID" \
  -o "$TMP/build-artifact.log.bge" \
  --verify \
  --json

# Keyless header inspection (confirms no plaintext filename leaks in header)
"$BGE" inspect "$TMP/build-artifact.log.bge" --json
echo "OK — CI artifact sealed and verified (zero private key needed in CI)."
