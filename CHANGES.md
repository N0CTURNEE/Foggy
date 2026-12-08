# Release-audit fixes

- **Concurrency (A1):** `CryptoService` now runs one encode/decode at a time. A second start is refused with a clear message instead of killing the running worker. Cancel while idle is ignored.
- **Stuck UI (A2):** History writes in the Encode/Decode flows can no longer leave the screen busy forever; a failed history write no longer hides a successful result. `HistoryRepository` writes are serialised and one damaged entry no longer hides the whole list.
- **Partial plaintext (S3):** decryption writes to `<name>.foggy.part` and renames only after every chunk is authenticated; stale `.foggy.part` files are removed at app start.
- **Cancel in the Base64 phase (A3):** container -> text conversion runs in a killable isolate; Cancel works and the partial text is deleted.
- **Storage:** free-space pre-check before encode/decode (native `freeSpace`), ENOSPC in the text conversion is reported as "storage full", 0-byte results can be saved.
- **History (S5):** delete a single item (trash icon on its page); "Clear all" dialog text now says what is really deleted.
- **Clipboard (S4):** the 60 s clean-up is postponed until Foggy is in the foreground when it is in the background at that moment; texts/docs adjusted.
- **Release:** release builds fail without `key.properties` (no debug-key signing); `targetSdk = 36`, `compileSdk >= 36`; release with `FOGGY_MIRRORS_FIRST=1` is refused unless explicitly allowed.
- **Dependencies:** removed unused `image_picker`, `shared_preferences`, `path`, `cryptography_flutter`; pubspec `sdk`/`flutter` constraints match the lockfile (run `flutter pub get`).
- **Performance:** `encryptFile` fills one pre-allocated 4 MiB buffer instead of re-copying the accumulated bytes for every 64 KB event.
- **Key length:** minimum key length raised from 10 to 12 characters (decoding of existing files is unaffected).
- **Accessibility:** tooltips / semantics for History, About, show-hide key, remove-file, close and back buttons, the ENCODE/DECODE tabs and both drop zones.
- **Misc:** back on Home during an operation asks for confirmation; `mounted` guards after awaits; full-screen image preview decodes at limited size; dead code removed (`ProgressCard`, `Progress.eta`, `TextCodec.maxClipboardChars`, unused `FileMeta` fields, `_decodeSize`).
- **Tests:** added `golden_test.dart` (frozen v1 container in `test/fixtures/`) and `crypto_service_test.dart` (concurrency).

# Fixes in this revision

1. **Key no longer stored by default** – "Save key in History" is an opt-in checkbox; "Forget saved key" button added; clipboard auto-clears after 60 s. Picked-file copies in the cache are deleted after use and at app start. `FLAG_SECURE` blocks screenshots / recents preview.
2. **Tests** – `crypto_engine_test.dart` completed; new attack tests (empty file, truncation, appended bytes, dropped/swapped chunks, header tampering, forged iterations/chunkSize, path traversal, Unicode keys, cancellation) and text-codec tests (BOM, UTF-16, RLM/ZWNJ, CRLF, bad padding).
3. **Gradle** – official repositories first, mirrors last (`FOGGY_MIRRORS_FIRST=1` restores the old order for restricted networks).
4. **Cancel works** – cancel reaches the worker; during PBKDF2 the worker isolate is killed. Worker crashes no longer cause an endless spinner.
5. **Header validation** – chunkSize must be 4 MiB, iterations 100k–2M, exact file length checked before the KDF, AAD taken from the bytes actually read.
6. **Docs** – SECURITY.md, ENCRYPTED_FORMAT.md, README and About text now match the code.
7. **Text codec** – whitelist Base64 filter (invisible chars, BOM, UTF-16), full-block reads, dead paste path removed.
8. **Empty files** – stored as one authenticated tag-only chunk.
9. **Release** – applicationId `app.foggy.mobile`, release signing via `android/key.properties`.
10. **Misc** – min key length 10, Arabic/Persian yeh/kaf/digit normalisation (old files still open), safe error messages (no raw exception text), atomic history writes (corrupt history is kept as `.corrupt`), `.`/`..` names, ENOSPC mapped to "storage full" only when it really is.

Not changed (needs a device / extra package): biometric app lock, Android Keystore storage, native crypto inside the worker isolate, R8 minify.

## Large encoded .txt files (Decode tab)
- `text_codec.dart`: the text -> container conversion now waits for the disk every ~8 MB (back-pressure). Before, the output queue grew in RAM faster than flash storage could write, which crashed/killed the app on big files. Same for container -> text. Base64 filtering no longer builds a boxed `List<int>`.
- Conversion runs in its own isolate with progress and working **Cancel** (Cancel did nothing during this phase before).
- Decode progress: first 10 % = conversion, rest = decryption (no more "frozen" ring).
- Decode tab shows "Preparing file…" while a big .txt is copied into the app, and ignores extra taps.
- Real error text is shown if picking fails (e.g. not enough free storage: needs roughly 2.3x the .txt size in total).
- Native copy: only a too-short copy counts as an error; free-space message shows the numbers.

## About page
- New "Created by" card right under the app intro: name (Matin Ebadi / متین عبادی), a note, a warning not to send keys or private files, the anonymous Telegram chat link, an open button and a copy-link button.
- The link opens through a small native bridge (`openUrl` in `MainActivity.kt`) that only accepts `https://t.me/` links. No new package, and the app still has no INTERNET permission.
- Guide steps updated to match the app: "Save key in History" box, clipboard auto-clear after 60 s, "Preparing file…" while a big .txt is imported, progress/Cancel while decoding, and the free-space note for big files (English and Persian).
- "Created by" card: the heart icon was replaced by the creator's logo (`assets/images/creator_logo.png`, transparent PNG, registered in `pubspec.yaml`).
