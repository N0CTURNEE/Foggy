# `.foggy` container format (v1)

All multi-byte integers are **big-endian**. Reference implementation:
`lib/core/crypto/saltyx_header.dart` (header) and
`lib/core/crypto/crypto_engine.dart` (chunks).

## Header

| Offset | Size | Field        | Description                                              |
|-------:|-----:|--------------|----------------------------------------------------------|
| 0      | 6    | MAGIC        | ASCII `FOGGYX`                                           |
| 6      | 1    | VERSION      | Format version, currently `1`                            |
| 7      | 1    | CONTENT_TYPE | `1` image, `2` video, `3` other file                     |
| 8      | 4    | CHUNK_SIZE   | uint32, plaintext bytes per chunk. Must be `4194304`     |
| 12     | 16   | SALT         | Random per-file salt for PBKDF2                          |
| 28     | 4    | BASE_NONCE   | Random per-file nonce prefix                             |
| 32     | 1    | KDF_ID       | `1` = PBKDF2-HMAC-SHA256                                 |
| 33     | 4    | ITERATIONS   | uint32. Written as `600000`; readers accept 100 000 – 2 000 000 |
| 37     | 1    | ALGO_ID      | `1` = AES-256-GCM                                        |
| 38     | 2    | NAME_LEN     | uint16, length of ORIGINAL_NAME                          |
| 40     | N    | ORIGINAL_NAME| UTF-8 original file name                                 |
| 40+N   | 2    | MIME_LEN     | uint16                                                   |
| 42+N   | M    | MIME_TYPE    | UTF-8 MIME type                                          |
| 42+N+M | 8    | ORIGINAL_SIZE| uint64, size of the plaintext in bytes                   |

Header length = `50 + N + M` bytes.

## Body

The plaintext is cut into chunks of `CHUNK_SIZE` bytes (the last one may be
shorter). Each chunk is stored as `ciphertext || 16-byte GCM tag`.

- **Key:** `PBKDF2-HMAC-SHA256(utf8(password), SALT, ITERATIONS, 32 bytes)`
- **Nonce of chunk i:** `BASE_NONCE (4 bytes) || uint64_be(i)` (12 bytes)
- **AAD:** the complete header, exactly as stored in the file
- **Empty file:** exactly **one** chunk with zero plaintext bytes (a lone
  16-byte tag), so empty files are authenticated too.

Number of chunks = `max(1, ceil(ORIGINAL_SIZE / CHUNK_SIZE))`.

Total file length must equal
`HEADER_LEN + ORIGINAL_SIZE + chunks * 16`. Readers check this **before** running
the KDF and reject anything else (truncation, appended data, forged sizes).

## Key (password) canonicalisation

New files are encrypted with a canonical form of the typed key:
Arabic Yeh/Alef-Maksura (U+064A, U+0649) → Persian Yeh (U+06CC), Arabic Kaf
(U+0643) → Persian Keheh (U+06A9), Arabic-Indic / Persian digits → ASCII digits,
and soft hyphen, zero-width characters, bidi marks, BOM removed.
When decrypting, readers try the canonical form first and then the raw typed
form (for files made by earlier versions). Unicode NFC/NFD normalisation is
**not** applied.

## Text form

`FOGGY1:` + Base64 (standard alphabet) of the whole container. When reading,
every character outside `A-Z a-z 0-9 + / =` is ignored (whitespace, line breaks,
NBSP, RLM/LRM/ZWNJ/ZWSP, BOM, UTF-16 NUL bytes). The legacy prefix `SLTX1:` is
also accepted.
