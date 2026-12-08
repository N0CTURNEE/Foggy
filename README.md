 <div align="center">

  <img src="foggy-logo.png" alt="Foggy Logo" width="190"/>

  <h1>FOGGY</h1>

  <h3>Privacy Isn't Optional. It's Yours to Control.</h3>

  <p>
    A modern file encryption application designed to protect what matters.
    <br/>
    Secure your files with AES-256-GCM and take control of your digital privacy.
  </p>

  <br/>

  <img src="https://img.shields.io/badge/BUILT_WITH-Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Built with Flutter"/>
  <img src="https://img.shields.io/badge/LANGUAGE-Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/SECURITY-AES--256--GCM-7546C8?style=for-the-badge" alt="AES-256-GCM"/>
  <img src="https://img.shields.io/badge/PLATFORM-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>

  <br/><br/>

  <a href="https://github.com/N0CTURNEE/Foggy/stargazers">
    <img src="https://img.shields.io/github/stars/N0CTURNEE/Foggy?style=flat-square&color=7B61FF&label=STARS" alt="Stars"/>
  </a>
  <a href="https://github.com/N0CTURNEE/Foggy/network/members">
    <img src="https://img.shields.io/github/forks/N0CTURNEE/Foggy?style=flat-square&color=5865F2&label=FORKS" alt="Forks"/>
  </a>
  <a href="https://github.com/N0CTURNEE/Foggy/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/N0CTURNEE/Foggy?style=flat-square&color=2EA043&label=LICENSE" alt="License"/>
  </a>
  <a href="https://github.com/N0CTURNEE/Foggy">
    <img src="https://img.shields.io/github/last-commit/N0CTURNEE/Foggy?style=flat-square&color=E3A008&label=LAST%20UPDATE" alt="Last Commit"/>
  </a>

  <br/><br/>

  **[Explore Repository](https://github.com/N0CTURNEE/Foggy)**
  &nbsp; • &nbsp;
  **[Report a Bug](https://github.com/N0CTURNEE/Foggy/issues)**

</div>

---

## ◈ About Foggy

**Foggy** is a privacy-focused file encryption and decryption application built with Flutter.

Designed with simplicity and security in mind, Foggy gives users a straightforward way to protect their files, access encrypted content, and manage their encryption activity through a clean application interface.

At its core, Foggy uses **AES-256-GCM authenticated encryption** to provide confidentiality and integrity protection for encrypted data.

### The Philosophy

> Your files belong to you. Your privacy should too.

Foggy aims to make file protection accessible without sacrificing the importance of security.

---

## ◈ Core Capabilities

<table>
  <tr>
    <td width="50%" valign="top">

### 🔐 File Encryption

Transform supported files into protected encrypted output.

- AES-256-GCM encryption
- `.foggy` encrypted file format
- Protected file output

    </td>
    <td width="50%" valign="top">

### 🔓 File Decryption

Recover the original content of files encrypted with Foggy.

- Encrypted file selection
- Required decryption credentials
- Authenticated decryption

    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">

### 🛡️ Data Integrity

Authenticated encryption helps protect against undetected data modification.

- Integrity verification
- Authentication checks
- Tampering detection

    </td>
    <td width="50%" valign="top">

### 📁 File Management

Interact with your files through the application's file management workflow.

- Encrypted file handling
- Organized file interaction
- Practical workflows

    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">

### 🕘 Encryption History

Keep track of encryption activity through the application's history functionality.

    </td>
    <td width="50%" valign="top">

### 🎨 User Experience

A clean interface designed around straightforward encryption and decryption workflows.

    </td>
  </tr>
</table>

---

## ◈ Security Architecture

Security is a central part of Foggy's design.

### AES-256-GCM

Foggy uses **Advanced Encryption Standard (AES) with a 256-bit key in Galois/Counter Mode (GCM)**.

AES-GCM is an authenticated encryption algorithm that combines data confidentiality with integrity and authenticity verification.

| Property | Specification |
|:---|:---|
| Algorithm | AES |
| Key Size | 256 bits |
| Mode | Galois/Counter Mode (GCM) |
| Encryption | Supported |
| Integrity Verification | Supported |
| Authentication | Supported |
| Encrypted Extension | `.foggy` |

### Security Principles

- **Confidentiality** — encrypted content is protected from being read without the required credentials.
- **Integrity** — unauthorized modifications can be detected through authentication verification.
- **Authentication** — encrypted data is verified during decryption.

### Security Recommendations

- Keep passwords and decryption credentials private.
- Maintain secure backups of important files.
- Protect access to your device.
- Store encrypted files carefully.
- Never assume encrypted files can be recovered without the required credentials.

<sub>Security also depends on correct implementation, credential handling, and key management. Encryption alone does not replace secure backups or responsible device security.</sub>

---

## ◈ Technology Stack

<div align="center">

| Technology | Role |
|:---:|:---|
| **Flutter** | Application framework |
| **Dart** | Primary programming language |
| **AES-256-GCM** | Authenticated encryption |
| **Android** | Mobile platform |
| **Git** | Version control |
| **GitHub** | Source code hosting |

</div>

---

## ◈ Project Structure

```text
Foggy/
│
├── android/                 # Android platform configuration
├── assets/                  # Application resources
├── lib/                     # Main application source
├── test/                    # Application tests
├── screenshots/             # Screenshot resources
│
├── foggy-logo.png           # Project logo
├── pubspec.yaml              # Flutter dependencies
├── README.md                 # Project documentation
├── LICENSE                   # MIT License
├── CHANGES.md                # Change history
├── SECURITY.md               # Security documentation
└── ENCRYPTED_FORMAT.md       # Encrypted format documentation
```

<sub>Directory descriptions provide a high-level overview of the project organization.</sub>

---

## ◈ Installation & Setup

Get Foggy running in your local development environment.

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio) or a compatible development environment
- Android device or emulator

### 01 — Clone the Repository

```bash
git clone https://github.com/N0CTURNEE/Foggy.git
```

### 02 — Enter the Project Directory

```bash
cd Foggy
```

### 03 — Install Dependencies

```bash
flutter pub get
```

### 04 — Verify Your Environment

```bash
flutter doctor
```

### 05 — Launch Foggy

Connect an Android device or start an emulator:

```bash
flutter run
```

### 06 — Build a Release APK

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## ◈ Testing & Code Quality

Run the available automated tests:

```bash
flutter test
```

Analyze the project:

```bash
flutter analyze
```

---

## ◈ Project Documentation

| Document | Description |
|:---|:---|
| [CHANGES.md](CHANGES.md) | Project changes and updates |
| [SECURITY.md](SECURITY.md) | Security-related information |
| [ENCRYPTED_FORMAT.md](ENCRYPTED_FORMAT.md) | Encrypted file format documentation |

---

## ◈ Roadmap

Foggy is an evolving project. Potential areas of future development include:

- [ ] Expanded application documentation
- [ ] Further interface improvements
- [ ] More comprehensive automated testing
- [ ] Enhanced file management workflows
- [ ] Additional usability improvements
- [ ] Expanded platform support where appropriate
- [ ] Further security reviews and refinements

<sub>Roadmap items represent potential development directions and are not guarantees of upcoming releases.</sub>

---

## ◈ Contributing

Contributions, suggestions, and constructive feedback are welcome.

To contribute:

1. Fork the repository.
2. Create a feature branch.
3. Implement your changes.
4. Test your implementation.
5. Submit a Pull Request with a clear description.

For major changes, consider opening an issue first to discuss your proposal.

---

## ◈ Support Foggy

If you find Foggy useful, you can help the project grow:

- ⭐ Star the repository.
- 🐛 Report bugs and unexpected behavior.
- 💡 Share ideas and suggestions.
- 🔀 Contribute improvements through Pull Requests.
- 📢 Share Foggy with others interested in digital privacy.

<div align="center">

  <a href="https://github.com/N0CTURNEE/Foggy/stargazers">
    <img src="https://img.shields.io/badge/⭐%20GIVE%20FOGGY%20A%20STAR-181717?style=for-the-badge&logo=github&logoColor=white" alt="Star Foggy"/>
  </a>

</div>

---

## ◈ License

Foggy is distributed under the **MIT License**.

See the [LICENSE](LICENSE) file for complete license information.

---

<div align="center">

  <img src="foggy-logo.png" alt="Foggy Logo" width="85"/>

  <h2>FOGGY</h2>

  **Your Files. Your Privacy. Your Control.**

  <br/>

  Built with Flutter.

  <br/><br/>

  [GitHub Repository](https://github.com/N0CTURNEE/Foggy)
  &nbsp; • &nbsp;
  [Issues](https://github.com/N0CTURNEE/Foggy/issues)
  &nbsp; • &nbsp;
  [MIT License](LICENSE)

  <br/>

  <sub>Privacy is not a feature. It's a principle.</sub>

</div>
