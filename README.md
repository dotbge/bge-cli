# bge — Local-First File Encryption CLI for AI Agents & Scripts

**The agent locks. Only you unlock.**

`bge` is the free macOS & Linux command-line companion to [**DotBGE**](https://dotbge.app) (macOS, iPhone, iPad, Android). It encrypts, decrypts, inspects, and verifies files, folders, and stdin streams in the open [**BGE v3 `.bge` format**](https://github.com/dotbge/bge-format) (`RSA-4096-OAEP + AES-256-GCM` or `PBKDF2-HMAC-SHA512 + AES-256-GCM`).

- **Public-key address book (`~/.bge/`) — zero private keys stored.** AI agents lock and verify files for you or your teammates using public `.bgekey` cards only, while your private key stays behind Touch ID / Face ID / StrongBox in the native DotBGE app (or in an external key file).
- **Agent-native CLI contract (v0.2.0+).** Versioned JSON envelopes (`"schemaVersion": 1`), strict `--recipient-id <16-hex>`, inline `encrypt --verify`, `--dry-run`, `bge capabilities --json`, `bge doctor --json`, non-interactive TTY guards, and `sysexits(3)` exit codes.
- **Cross-platform interoperability.** Encrypt on Linux or macOS CLI → open on macOS (RAM-only preview), iPhone, iPad, or Android with zero accounts and zero cloud servers.

---

## Install

### 1. Install the `bge` CLI

**macOS (Homebrew — signed & Apple-notarized Universal Binary):**
```bash
brew install --cask dotbge/tap/bge
```

**macOS & Linux (GitHub Releases — static Linux `x86_64` / `aarch64` tarballs, zero Swift runtime required):**
Download from [GitHub Releases](https://github.com/dotbge/bge-cli/releases/latest) and verify against `SHA256SUMS`:
```bash
shasum -a 256 -c SHA256SUMS --ignore-missing
```

### 2. Install the AI Agent Skill (`bge-encryption`)

Works out of the box with **Claude Code**, **OpenAI Codex**, **Cursor**, **Windsurf**, **Gemini CLI**, **OpenClaw**, **GitHub Copilot**, and any shell-capable agent — no `git clone` needed:

```bash
# Option 1 — Open Agent Skills (Claude Code, Codex, Cursor, Windsurf, Gemini CLI, Copilot):
npx skills add dotbge/bge-cli

# Option 2 — Built-in offline installer (bge 0.2+; writes ~/.claude/skills & ~/.agents/skills):
bge skill install

# Option 3 — OpenAI Codex native plugin marketplace:
codex plugin marketplace add dotbge/bge-cli
codex plugin add bge-encryption@dotbge-bge-cli

# Option 4 — Claude Code native plugin marketplace:
claude plugin marketplace add dotbge/bge-cli
claude plugin install bge-encryption@dotbge-bge-cli

# Option 5 — Gemini CLI native extension:
gemini extensions install https://github.com/dotbge/bge-cli

# Option 6 — ClawHub (OpenClaw):
clawhub install bge-encryption

# Option 7 — Direct curl (zero Node.js):
mkdir -p ~/.claude/skills/bge-encryption && \
  curl -fsSL https://dotbge.app/skill.md -o ~/.claude/skills/bge-encryption/SKILL.md
```

Then ask your agent in plain language:
> *"Encrypt `report.pdf` for Alice and verify the output."*

### 3. GitHub Actions CI/CD (Zero Private Keys in CI)

Seal and verify CI build artifacts using a committed public `.bgekey` card with our official [**DotBGE File Encryption**](https://github.com/marketplace/actions/dotbge-file-encryption) GitHub Action ([`dotbge/bge-encrypt-action`](https://github.com/dotbge/bge-encrypt-action)):

```yaml
- uses: dotbge/bge-encrypt-action@v1
  with:
    input: dist/
    archive: 'true'
    output: release-artifact.bge
    recipient-key: .github/keys/release-owner.bgekey
    recipient-id: A1B2C3D4E5F6A7B8
```

---

## Quick Examples

```bash
# 1. Discover CLI version, features, limits, and scope boundaries
bge capabilities --json

# 2. Run a read-only environment & address-book health check
bge doctor --json

# 3. Connect DotBGE.app automatic public-key sync (macOS, zero Full Disk Access) and list contacts
bge app connect
bge contact ls --json

# 4. Encrypt for a pinned contact Key ID + verify container framing & Key ID inline
bge encrypt report.pdf --recipient-id A1B2C3D4E5F6A7B8 --verify --json

# 5. Open an encrypted .bge file in DotBGE.app for RAM-only preview behind Touch ID (macOS)
bge open report.pdf.bge

# 6. Bundle a folder into one encrypted archive (hides internal filenames) with dry-run preview
bge encrypt project/ -a --recipient-id A1B2C3D4E5F6A7B8 --dry-run --json
bge encrypt project/ -a --recipient-id A1B2C3D4E5F6A7B8 -o project.zip.bge --verify --json

# 7. Encrypt plaintext from stdin in memory (≤ 64 MiB, zero plaintext temp file)
printf %s "$SECRET_NOTE" | bge encrypt - --recipient-id A1B2C3D4E5F6A7B8 --filename note.txt -o note.txt.bge --verify --json

# 8. Non-interactive password mode (never bare -p, never secret literals in argv)
bge encrypt notes.txt --password-env BGE_PASSPHRASE --verify --json

# 9. Keyless verify or full in-memory AEAD verify (zero plaintext written)
bge verify report.pdf.bge --expect-recipient-id A1B2C3D4E5F6A7B8 --json
bge verify report.pdf.bge -k alice.pem --json

# 10. Decrypt, restore sanitized metadata filename, or safely extract an archive in RAM (≤ 200 MiB)
bge decrypt opaque.bge -k alice.pem --use-metadata-name --json
bge decrypt project.zip.bge -k alice.pem -x --dry-run --json
bge decrypt project.zip.bge -k alice.pem -x --json
```

More runnable scripts live in [`examples/`](examples/), and formal JSON Schemas for `--json` output live in [`schemas/`](schemas/).

---

## Open Format vs. Free Closed-Source CLI

We keep the boundary explicit so security reviewers and developers know exactly what is open and what is closed:

| Component | License & Status | Where |
|---|---|---|
| **`.bge` v3 Binary Format Spec & Conformance Vectors** | **Open (CC BY 4.0)** — anyone can independently verify or re-implement `.bge` | [`dotbge/bge-format`](https://github.com/dotbge/bge-format) · [dotbge.com](https://dotbge.com) |
| **Agent Skill, Codex/Claude/Gemini Manifests, JSON Schemas, Examples & Docs** | **Open (MIT)** — freely auditable and reusable | This repository (`skills/`, `.codex-plugin/`, `.agents/`, `.claude-plugin/`, `gemini-extension.json`, `schemas/`, `examples/`, `docs/`) · [ClawHub](https://clawhub.ai/dotbge/bge-encryption) |
| **GitHub Actions CI Wrapper** | **Open (MIT)** — downloads & SHA-256 verifies official `bge` binaries | [`dotbge/bge-encrypt-action`](https://github.com/dotbge/bge-encrypt-action) · [GitHub Marketplace](https://github.com/marketplace/actions/dotbge-file-encryption) |
| **`bge` CLI Prebuilt Binaries (macOS & Linux)** | **Free Closed-Source (Proprietary Freeware)** — free for personal & commercial use; signed & Apple-notarized on macOS + `SHA256SUMS` on GitHub Releases | [GitHub Releases](https://github.com/dotbge/bge-cli/releases) · [`dotbge/homebrew-tap`](https://github.com/dotbge/homebrew-tap) |
| **DotBGE Native Apps (macOS, iPhone, iPad, Android)** | **Closed-Source Native Apps** — Keychain/StrongBox keys, RAM-only previews, Finder Quick Actions, biometric Vault | [dotbge.app](https://dotbge.app) |

Read [`docs/TRUST_BOUNDARY.md`](docs/TRUST_BOUNDARY.md) and [`SECURITY.md`](SECURITY.md) for the full threat model, verification steps, and AI agent boundaries.

---

## License & Security

- **License:** See [`LICENSE`](LICENSE) — free proprietary binaries for personal and commercial use; MIT license for open documentation, Agent Skill, plugin metadata, JSON schemas, and example scripts in this repository.
- **Security & Vulnerability Reporting:** See [`SECURITY.md`](SECURITY.md) (`security@dotbge.app` or GitHub Private Vulnerability Reporting).
- **Website & Native Apps:** [dotbge.app](https://dotbge.app) · [dotbge.app/agents](https://dotbge.app/agents) · [dotbge.app/cli](https://dotbge.app/cli) · [dotbge.app/security](https://dotbge.app/security)
