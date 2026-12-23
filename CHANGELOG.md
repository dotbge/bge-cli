# Changelog

All notable changes to the `bge` CLI are documented here.

## [0.2.1] — 2026-12-22

### Added (Seamless macOS DotBGE.app ↔ CLI Cooperation)
- **`bge app connect [--dry-run] [--json]` & `bge app status [--json]`** — pairs the CLI with `DotBGE.app` (`bge://cli-setup` → **Settings → CLI**) so `DotBGE.app` automatically mirrors **public keys only** (your active identity and contact `.bgekey` cards) into `~/.bge` via a macOS Security-Scoped Bookmark. Works on macOS 15+ without Full Disk Access and without exposing private keys.
- **`bge open <file.bge|.bgekey> [--dry-run] [--json]`** — hands off `.bge` / `.enc` files directly to `DotBGE.app` (`com.dotbge.app`) for RAM-only preview behind Touch ID, or opens `.bgekey` cards for one-click contact import.
- **macOS 15+ TCC-aware diagnostics in `bge doctor --json`:** adds `appBridge` status (`~/.bge/app-bridge.json`) and probes actual `opendir()` / `open()` readability on the macOS App Group container (`readable`, `permissionRequired`), recommending `bge app connect` instead of `import-from-app` when macOS TCC blocks direct terminal reads.
- **Actionable TCC guidance in `import-from-app`:** when `bge identity import-from-app` or `bge contact import-from-app` hits `EPERM` / `EACCES` on macOS 15+, explains the TCC boundary and points to `bge app connect` or `.bgekey` card import.
- **Release packaging fix (`Scripts/release_cli.sh`):** resolves Swift 6 universal binary output via `--show-bin-path` and strips AppleDouble (`._*`) extended attributes from `.zip`/`.pkg` archives.

## [0.2.0] — 2026-12-22

### Added (AI Agent & Automation Ready)
- **Versioned JSON envelopes (`"schemaVersion": 1`)** across every `--json` command, including structured error envelopes and batch partial-failure envelopes (with top-level `ok`, `exitCode`, `error`, `message`, and per-file `result.failed`).
- **`bge capabilities --json`** — static machine-readable manifest of CLI version, JSON schema version, commands, features, memory/stdin limits, and explicit non-goals.
- **`bge doctor --json`** — strictly read-only environment diagnostics (store writability, contact/identity integrity and duplicate-name detection, macOS App Group reachability, and user/project Agent Skill parity).
- **`--recipient-id <16-hex>`** (`encrypt`) and **`--expect-recipient-id <16-hex>`** (`verify`) — strict Key ID selectors immune to colliding files in `cwd` and spoofed display names.
- **`encrypt --verify`** — inline post-write keyless structural + exact-length + recipient Key ID verification (`verified: true`, `verifiedLevel: "structure"`).
- **`bge verify`** — keyless container framing & byte-length verification, recipient Key ID assertion, and full in-memory AEAD chunk verification (`-k` or password, zero plaintext written).
- **`bge skill print [--json]` & `bge skill install`** — offline Agent Skill installer (`~/.claude/skills` and `~/.agents/skills`, plus `--project` and `--dir`) with exact embedded `SKILL.md` parity.
- **Non-interactive password sources:** `--password-env <VAR>` and `--password-file <PATH>` (with CRLF + LF handling), plus pre-stdin non-interactive TTY guard on `-p`.
- **Stdin encryption (`bge encrypt -`)** up to 64 MiB strictly in RAM with `--filename`, `--dry-run` across encrypt/decrypt, `--use-metadata-name` on decrypt, and `bge contact import-from-app` / `bge identity import-from-app` reading the real macOS App Group container (`39UDKNQD77.com.dotbge.bge`).

### Security & Reliability Hardening
- **Safe archive extraction (`decrypt -x`):** decrypts archives `≤ 200 MiB` strictly in RAM (zero plaintext temp ZIP), blocks existing symlinks at every destination component (`lstat` + `O_NOFOLLOW`), refuses file-over-directory overwrites even under `--force`, stages files atomically before publishing so failed extractions never destroy existing files, and enforces strict ZIP CRC32 + uncompressed-size verification.
- **Ambiguous recipient guard:** bare `-r <name>` and `--expect-recipient <name>` fail fast (`exit 64` / `ambiguous_recipient`) when a local file in `cwd` collides with an address-book entry or 16-hex Key ID, or when duplicate contact names exist; `@<name>` forces address-book lookup.
- **Cryptographic Key ID integrity check:** validates `id`/`uid == SHA256(PKCS#1 RSAPublicKey DER)[0:8]` on `.bgekey` cards, address-book lookups, `--self` encryption, and macOS App Group imports.

## [0.1.1] — 2026-06-03
- Initial cross-platform `bge` CLI for macOS (signed & notarized Universal Binary) and Linux (`x86_64` / `aarch64` static binaries).
- Core BGE v3 file/folder encryption & decryption (`keygen`, `encrypt`, `decrypt`, `inspect`, `card`, `contact`, `identity`).
