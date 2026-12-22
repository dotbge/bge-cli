# Security Policy

## Reporting a Vulnerability

Please report security vulnerabilities **privately** — do not open a public GitHub issue for unpatched security bugs.

- **GitHub Private Vulnerability Reporting:** Use the **Security → Advisories → Report a vulnerability** button on [`dotbge/bge-cli`](https://github.com/dotbge/bge-cli/security/advisories/new).
- **Email:** [security@dotbge.app](mailto:security@dotbge.app) (include `bge` version, OS/arch, reproduction steps, and expected vs. actual behavior).

We aim to acknowledge reports within 48 hours and coordinate a fix and disclosure timeline with you.

---

## Verifying Official `bge` Releases

Every official `bge` release includes cryptographic verification artifacts:

1. **SHA-256 Checksums (`SHA256SUMS`):**
   ```bash
   shasum -a 256 -c SHA256SUMS --ignore-missing
   ```
2. **macOS Code Signature & Apple Notarization:**
   ```bash
   codesign --verify --deep --strict --verbose=2 "$(which bge)"
   spctl --assess --type execute --verbose "$(which bge)"
   ```
   Official macOS binaries are Universal (`arm64` + `x86_64`), signed with Developer ID Application (Team ID `39UDKNQD77`), hardened runtime enabled, and notarized by Apple.
3. **Zero Network / Zero Telemetry:** `bge` makes zero network connections, requires no account, and collects no analytics.

---

## Security Properties & Scope

- **Open `.bge` v3 Format (`BGE3`):** `RSA-4096-OAEP (SHA-256)` + `AES-256-GCM` (identity mode) or `PBKDF2-HMAC-SHA512` (1,000,000 iterations) + `AES-256-GCM` (password mode). Metadata (original filename, UTI, dimensions, timestamps) is encrypted inside an AEAD block. Independently verifiable against [`dotbge/bge-format`](https://github.com/dotbge/bge-format) test vectors.
- **Public-Keys-Only Address Book (`~/.bge/`):** Stores only public `.bgekey` cards and public identity metadata — never private keys. Every address-book card's `id`/`uid` is cryptographically checked against `SHA256(PKCS#1 RSAPublicKey DER)[0:8]` on load.
- **Safe Unattended Execution for AI Agents:**
  - Strict `--recipient-id <16-hex>` (never touches `cwd` files or display names) and `ambiguous_recipient` fast-fail on colliding local files.
  - Non-interactive `-p` fails immediately before reading stdin.
  - Safe archive extraction (`decrypt -x`) decrypts in memory (`≤ 200 MiB`), validates every destination component against symlinks and file-vs-directory type collisions (`lstat` + `O_NOFOLLOW`), stages atomically, and enforces ZIP CRC32 verification before publishing.
- **Explicit Non-Goals (Out of Scope for `bge` CLI):**
  - `bge` is a local file-key CLI — it does not hold OS Keychain/Keystore private keys, hardware tokens, QR codes, or iCloud sync (those live in the native DotBGE apps).
  - `bge` does not protect against a compromised local host with direct read access to a user's unencrypted `.pem` private key file. For strongest isolation when using AI agents, keep private keys inside DotBGE.app (macOS Touch ID / iOS Face ID / Android StrongBox) and keep only public keys in `~/.bge/`.
