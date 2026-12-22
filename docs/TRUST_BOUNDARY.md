# DotBGE Trust Boundary & AI Agent Security Model

This document explains plainly what is open, what is closed, what can be independently verified, and what an AI agent driving `bge` can and cannot do.

---

## 1. Open Format vs. Closed-Source Implementation

DotBGE separates the **data format** from the **application implementation**:

1. **Open `.bge` v3 Format (`dotbge/bge-format`, CC BY 4.0):**
   - Complete binary specification (`BGE3` header, RSA-4096-OAEP / PBKDF2-HMAC-SHA512 key wrapping, AES-256-GCM encrypted metadata block, and 4 MiB chunked AEAD payload).
   - Conformance test vectors so any third party can verify ciphertexts produced by `bge` or build an independent decoder — guaranteeing **zero vendor lock-in**.
2. **Open Agent Integration Layer (`dotbge/bge-cli`, MIT):**
   - `skills/bge-encryption/SKILL.md`, `.claude-plugin/*.json`, `schemas/*.schema.json`, and `examples/*.sh` are fully inspectable plain text.
3. **Free Closed-Source `bge` Binaries & Native DotBGE Apps:**
   - The Swift and Kotlin application source code remains proprietary.
   - Official macOS `bge` binaries are signed with Apple Developer ID (`39UDKNQD77`) with hardened runtime and notarized by Apple; Linux tarballs ship with `SHA256SUMS`.
   - `bge` makes **zero network calls**, requires no account, and emits no telemetry.

---

## 2. What AI Agents CAN Do vs. CANNOT Do

**"The agent locks. Only you unlock."**

When you pair `bge` with the native DotBGE app (keeping your private key inside Apple Keychain behind Touch ID / Face ID or Android Keystore / StrongBox) and store only public `.bgekey` cards in `~/.bge/`:

| Action | AI Agent with `bge` CLI | Notes |
|---|---|---|
| List saved public contacts & identities | **Can do** | `~/.bge/` holds public keys only |
| Encrypt files, folders, archives, or stdin for you or a contact | **Can do** | Uses `--recipient-id <16-hex>` (zero private keys or passwords needed) |
| Preview operations without writing files | **Can do** | `--dry-run --json` |
| Verify `.bge` framing, length, and recipient Key ID | **Can do** | `encrypt --verify` or `verify --expect-recipient-id` (`level: "structure"`) |
| Decrypt files sealed to your Keychain / StrongBox identity | **Cannot do** | Private key never exists in `~/.bge/` or on disk |
| Read Keychain / Keystore / YubiKey / PIV private keys | **Cannot do** | CLI is file-key-only by design |
| Silently pick a colliding file in `cwd` as a recipient | **Blocked** | `--recipient-id` never touches `cwd`; bare `-r` fails with `ambiguous_recipient` |
| Overwrite existing files or delete directories via `decrypt -x` | **Blocked** | Refuses overwrite without `--force`; refuses dir-over-file and symlinks even with `--force` |
| Upload files, send emails, or delete original plaintext | **Does not do** | `bge` has zero network code and never deletes input files |

> **Honest boundary:** This is an architectural **capability guardrail, not an OS sandbox**. If you place an unencrypted private `.pem` file on the same machine where an AI agent has unrestricted shell access, the agent could still read that `.pem` file. For maximum protection in AI workflows, keep your private key inside the native DotBGE app (Keychain / StrongBox) rather than as a raw `.pem` file on disk.
