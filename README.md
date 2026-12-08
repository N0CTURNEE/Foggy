 <p align="center">
  <img src="foggy-logo.png" alt="Foggy Logo" width="220"/>
</p>

<h1 align="center">Foggy</h1>

<p align="center">
  <strong>Private. Secure. In Your Control.</strong>
</p>

<p align="center">
  A privacy-focused file encryption and decryption application built with Flutter.
  <br/>
  Protect your files with modern authenticated encryption and keep your data under your control.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Framework-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Encryption-AES--256--GCM-7B2CBF?style=for-the-badge" alt="AES-256-GCM"/>
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>
</p>

<p align="center">
  <a href="https://github.com/N0CTURNEE/Foggy/stargazers">
    <img src="https://img.shields.io/github/stars/N0CTURNEE/Foggy?style=social" alt="GitHub Stars"/>
  </a>
  <a href="https://github.com/N0CTURNEE/Foggy/network/members">
    <img src="https://img.shields.io/github/forks/N0CTURNEE/Foggy?style=social" alt="GitHub Forks"/>
  </a>
  <a href="https://github.com/N0CTURNEE/Foggy/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/N0CTURNEE/Foggy?style=flat-square" alt="License"/>
  </a>
  <a href="https://github.com/N0CTURNEE/Foggy">
    <img src="https://img.shields.io/github/last-commit/N0CTURNEE/Foggy?style=flat-square" alt="Last Commit"/>
  </a>
</p>

---

## Overview

**Foggy** is a privacy-focused file encryption and decryption application designed to make protecting personal files simple, accessible, and reliable.

In a world where digital information is constantly shared, stored, and transferred, protecting sensitive files is more important than ever.

Foggy provides a straightforward environment where users can encrypt files, decrypt previously protected files, and manage their encryption activity through a clean and intuitive interface.

Built with Flutter and powered by AES-256-GCM authenticated encryption, Foggy combines modern application development with a focus on data privacy and security.

The goal is simple:

**Give users greater control over their files and make file protection easier to use.**

## Key Features

### 🔐 File Encryption

Protect your files by transforming readable data into encrypted content.

- Encrypt supported files.
- Generate protected encrypted output.
- Use AES-256-GCM authenticated encryption.
- Store encrypted files in the `.foggy` format.

### 🔓 File Decryption

Restore files that were previously encrypted with Foggy.

- Select encrypted `.foggy` files.
- Provide the required decryption credentials.
- Recover the original file content when authentication succeeds.
- Preserve the original file workflow as much as possible.

### 🛡️ Authenticated Encryption

Foggy uses AES-256-GCM, a modern authenticated encryption algorithm.

This approach provides:

- Confidentiality through encryption.
- Integrity verification.
- Authentication of encrypted data.
- Detection of unauthorized modifications to encrypted content.

### 📁 File Management

Manage encrypted files and interact with your files through the application interface.

### 🕘 Encryption History

Keep track of encryption activity through the application's history functionality.

### 🎨 User Interface

Foggy is designed to provide a clear and accessible experience.

- Clean application interface.
- Straightforward encryption and decryption workflows.
- Organized navigation.
- Focus on usability and simplicity.

### 🔒 Privacy-Focused Design

Foggy is built around the idea that users should have control over their own data.

Its core purpose is to make file protection accessible without unnecessary complexity.

---

## Application Screenshots

Explore the Foggy interface and its main features.

> Application screenshots will be added here.

<p align="center">
  <a href="https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/home.png">
    <img src="screenshots/home.png" alt="Foggy Home Screen" width="240"/>
  </a>
  &nbsp;&nbsp;
  <a href="https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/encryption.png">
    <img src="screenshots/encryption.png" alt="Foggy Encryption Screen" width="240"/>
  </a>
</p>

<p align="center">
  <a href="https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/decryption.png">
    <img src="screenshots/decryption.png" alt="Foggy Decryption Screen" width="240"/>
  </a>
  &nbsp;&nbsp;
  <a href="https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/history.png">
    <img src="screenshots/history.png" alt="Foggy History Screen" width="240"/>
  </a>
</p>

<p align="center">
  <sub>More application previews will be added in future updates.</sub>
</p>

**Screenshot links:**

- [Foggy Home Screen](https://github.com/N0CTURNEE/Foggy/blob/main/screenshots/home.png) · [View image](https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/home.png)
- [Foggy Encryption Screen](https://github.com/N0CTURNEE/Foggy/blob/main/screenshots/encryption.png) · [View image](https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/encryption.png)
- [Foggy Decryption Screen](https://github.com/N0CTURNEE/Foggy/blob/main/screenshots/decryption.png) · [View image](https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/decryption.png)
- [Foggy History Screen](https://github.com/N0CTURNEE/Foggy/blob/main/screenshots/history.png) · [View image](https://github.com/N0CTURNEE/Foggy/raw/main/screenshots/history.png)

---

## Security & Encryption

Security is a fundamental part of Foggy.

### AES-256-GCM

Foggy uses **AES-256-GCM (Advanced Encryption Standard with a 256-bit key in Galois/Counter Mode)** for authenticated encryption.

AES-GCM combines encryption and authentication, helping ensure that encrypted data cannot be silently modified without detection.

| Security Property | Description |
|---|---|
| Encryption Algorithm | AES |
| Key Size | 256 bits |
| Encryption Mode | GCM |
| Confidentiality | Encrypts file contents |
| Integrity | Detects unauthorized modifications |
| Authentication | Verifies encrypted data authenticity |
| Encrypted Extension | `.foggy` |

### Why AES-256-GCM?

AES-256-GCM is widely used in modern security-sensitive applications because it provides both confidentiality and authentication.

Unlike encryption modes that only transform data, authenticated encryption also helps detect tampering.

### Important Security Considerations

The security of encrypted files also depends on proper key and credential management.

Users should:

- Keep encryption passwords or credentials private.
- Avoid sharing sensitive credentials.
- Maintain secure backups of important files.
- Protect access to their devices.
- Never assume that encrypted files can be recovered without the required credentials.

**Important:** Encryption does not replace secure device storage, backups, or responsible credential management.

---

## Technology Stack

Foggy is built using modern technologies and tools.

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Main programming language |
| AES-256-GCM | Authenticated file encryption |
| Android | Mobile application platform |
| Git | Version control |
| GitHub | Source code hosting |

---

## Project Structure

The repository is organized around the Flutter application and its supporting resources.

```text
Foggy/
│
├── android/
│   └── Android platform configuration
│
├── assets/
│   ├── images/
│   └── application resources
│
├── lib/
│   ├── Application source code
│   ├── Encryption functionality
│   ├── Decryption functionality
│   ├── File management
│   └── User interface
│
├── test/
│   └── Application tests
│
├── screenshots/
│   └── Application screenshots
│
├── foggy-logo.png
├── .gitignore
├── pubspec.yaml
├── README.md
├── LICENSE
├── CHANGES.md
├── SECURITY.md
└── ENCRYPTED_FORMAT.md
```

*The structure above is a high-level overview. Individual source files and directories may evolve as the project develops.*

---

## Getting Started

Follow these steps to run Foggy locally.

### Prerequisites

Make sure you have the following installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) or another compatible development environment
- Android device or emulator

### 1. Clone the Repository

```bash
git clone https://github.com/N0CTURNEE/Foggy.git
```

### 2. Navigate to the Project Directory

```bash
cd Foggy
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Check Flutter Environment

```bash
flutter doctor
```

### 5. Run the Application

Connect an Android device or start an emulator, then execute:

```bash
flutter run
```

### 6. Build an APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Testing

Foggy includes a test directory for application testing.

To run the available tests:

```bash
flutter test
```

To analyze the project:

```bash
flutter analyze
```

---

## Documentation

Additional project documentation is available in the repository:

| Document | Description |
|---|---|
| [CHANGES.md](CHANGES.md) | Project changes and updates |
| [SECURITY.md](SECURITY.md) | Security-related information |
| [ENCRYPTED_FORMAT.md](ENCRYPTED_FORMAT.md) | Encrypted file format documentation |

---

## Roadmap

Foggy is an evolving project. Potential areas of future development include:

- [ ] Expanded application documentation.
- [ ] Additional interface improvements.
- [ ] More comprehensive automated tests.
- [ ] Improved file management workflows.
- [ ] Additional encryption-related usability improvements.
- [ ] Expanded platform support where appropriate.
- [ ] Further security reviews and refinements.

*Roadmap items represent possible development directions and are not guarantees of upcoming releases.*

---

## Contributing

Contributions, suggestions, and constructive feedback are welcome.

If you would like to contribute:

1. Fork the repository.
2. Create a new branch.
3. Make your changes.
4. Test your changes.
5. Submit a Pull Request with a clear description.

For larger changes, consider opening an issue first to discuss the proposed improvement.

Please keep contributions focused, readable, and consistent with the project's security goals.

---

## Support the Project

If you find Foggy useful, consider supporting its development.

- ⭐ Give the repository a star.
- 🐛 Report bugs and unexpected behavior.
- 💡 Suggest improvements and new features.
- 🔀 Contribute through Pull Requests.
- 📢 Share the project with others who may find it useful.

<p align="center">
  <a href="https://github.com/N0CTURNEE/Foggy/stargazers">
    <img src="https://img.shields.io/badge/⭐%20Star%20This%20Project-GitHub-181717?style=for-the-badge&logo=github" alt="Star Foggy"/>
  </a>
</p>

---

## License

Foggy is distributed under the **MIT License**.

See the [LICENSE](LICENSE) file for more information.

---

<p align="center">
  <img src="foggy-logo.png" alt="Foggy Logo" width="90"/>
</p>

<h3 align="center">Foggy</h3>

<p align="center">
  <strong>Your Files. Your Privacy. Your Control.</strong>
</p>

<p align="center">
  Built with Flutter.
</p>

<p align="center">
  <a href="https://github.com/N0CTURNEE/Foggy">GitHub Repository</a>
  ·
  <a href="https://github.com/N0CTURNEE/Foggy/issues">Report an Issue</a>
</p>
