# Security design

## Overview
Foggy encrypts files locally with a key derived from a password. No data leaves
the device: the release manifest has no `INTERNET` permission and there is no
server component.

## Key derivation
- PBKDF2-HMAC-SHA256 (`package:cryptography`), **600 000 iterations**
  (OWASP recommendation for PBKDF2-SHA256)
- 16-byte random salt per file, stored in the header
- 32-byte output (AES-256)
- Readers only accept 100 000 – 2 000 000 iterations from a file, so a forged
  header cannot freeze the app.

> PBKDF2 is not memory-hard. Argon2id is a possible future KDF
> (`KDF_ID = 2` is reserved) but is **not implemented**.

## Encryption
- AES-256-GCM, 4 MiB plaintext chunks, constant memory use
- Chunk nonce = 4-byte random per-file prefix || 64-bit chunk counter
- The **entire header is authenticated** (AAD) in every chunk
- Container length is derived from the header and verified up front; removing,
  reordering, duplicating, truncating or appending chunks is rejected
- Empty files are stored as one tag-only chunk, so they are authenticated too
- Decryption fails closed: partial output is deleted, and the first chunk is
  verified before any output file is created

Exact byte layout: `ENCRYPTED_FORMAT.md`.

## What is stored on the device (important)
| Data | Where | Protection |
|------|-------|-----------|
| Encoded text of past encodes | app-private storage (History) | encrypted content |
| **Decrypted files** opened through Foggy | app-private storage (History) until you delete the item (trash icon on the item's page) / "Clear all" | **not encrypted** |
| Key of an encode | **only if you tick "Save key in History"** (off by default) | **plain text** in app-private storage |
| Copy of a picked file | app cache, deleted right after use and at every app start | not encrypted, short-lived |

The app has **no app lock**. Anyone who can unlock your phone can open the app
and see History. Delete History items you no longer need. Screenshots and the
recent-apps preview are blocked (`FLAG_SECURE`). A copied key stays on the
clipboard until you copy something else; Foggy does not clear it automatically.

## Threat model
Foggy protects confidentiality and integrity of an encrypted file/text against
someone who obtains it but not the key. It does **not** protect against:
- malware or keyloggers on your device, or a compromised OS
- someone with access to the unlocked phone (see table above)
- weak keys: the app requires at least 12 characters, but a short human-chosen
  key can still be brute-forced offline. Prefer the generated key (16 random
  characters, ~93 bits).
- metadata: file name, MIME type and size are visible in the header
  (authenticated, **not** encrypted)

## Build integrity
`android/settings.gradle.kts` and `android/build.gradle.kts` list the official
repositories (`google()`, `mavenCentral()`, Gradle plugin portal) first and the
Iranian mirrors (`maven.myket.ir`, `en-mirror.ir`) last, as fallback only.
If your network cannot reach the official repositories, build with the
environment variable `FOGGY_MIRRORS_FIRST=1` – then everything resolved from a
mirror is trusted blindly. Recommended hardening:

1. Generate dependency hashes once on a trusted network:
   `cd android && ./gradlew --write-verification-metadata sha256 help`
   and commit `android/gradle/verification-metadata.xml`.
2. Compare the SHA-256 of release APKs built on different networks.

Release signing: create `android/key.properties` (git-ignored) with
`storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Without it release
builds are signed with the debug key – never publish those.

## Reporting a vulnerability
Please open a private security advisory in the repository rather than a public
issue.
