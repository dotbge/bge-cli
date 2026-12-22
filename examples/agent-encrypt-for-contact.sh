#!/usr/bin/env bash
#
# agent-encrypt-for-contact.sh — end-to-end demonstration of the recommended AI-agent
# RSA public-key workflow using an isolated temporary BGE_HOME (zero real secrets).
#
# Demonstrates:
#   1. Preflight capability & health checks (`capabilities`, `doctor`)
#   2. Contact discovery (`contact ls --json`) and pinning the exact 16-hex `keyId`
#   3. Strict `--recipient-id <16-hex> --verify --json` (immune to colliding files in cwd)
#   4. Keyless verification (`verify --expect-recipient-id`) and decryption with private key
#
set -euo pipefail

BGE="${BGE_BIN:-bge}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export BGE_HOME="$TMP/bge-home"

echo "1) Preflight capabilities:"
"$BGE" capabilities --json | python3 -c 'import json,sys; d=json.load(sys.stdin); print("   cliVersion:", d["result"]["cliVersion"], "schemaVersion:", d["schemaVersion"])'

echo "2) Create a synthetic recipient key pair & save ONLY the public card to BGE_HOME:"
"$BGE" keygen -o "$TMP/alice" --json >/dev/null
"$BGE" card "$TMP/alice.pub.pem" -n "Alice" -o "$TMP/Alice.bgekey" --json >/dev/null
"$BGE" contact add "$TMP/Alice.bgekey" --json >/dev/null

echo "3) Discover Alice's Key ID via JSON:"
ALICE_ID="$("$BGE" contact ls --json | python3 -c 'import json,sys; rows=json.load(sys.stdin)["result"]; print([r["keyId"] for r in rows if r["name"]=="Alice"][0])')"
echo "   Pinned Key ID: $ALICE_ID"

echo "4) Encrypt + inline structural verification using strict --recipient-id:"
printf 'Synthetic quarterly report payload.\n' > "$TMP/report.txt"
"$BGE" encrypt "$TMP/report.txt" --recipient-id "$ALICE_ID" --verify --json

echo "5) Standalone keyless verification against pinned Key ID:"
"$BGE" verify "$TMP/report.txt.bge" --expect-recipient-id "$ALICE_ID" --json

echo "6) Recipient decrypts with their private key (never stored in BGE_HOME):"
"$BGE" decrypt "$TMP/report.txt.bge" -k "$TMP/alice.pem" -o "$TMP/report.restored.txt" --json
cmp "$TMP/report.txt" "$TMP/report.restored.txt"
echo "OK — round-trip verified."
