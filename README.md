<h1 align="center">📸 Flutter Instagram Clone</h1>

<p align="center">
  A feature-rich Instagram clone built with <b>Flutter</b>, <b>Provider</b>, <b>Firebase</b> and <b>Cloudinary</b>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
  <img src="https://img.shields.io/badge/Cloudinary-3448C5?style=for-the-badge&logo=cloudinary&logoColor=white" />
  <img src="https://img.shields.io/badge/Status-In%20Progress-orange?style=for-the-badge" />
</p>

---

## ✨ Features

| Feature | Status |
|---|---|
| 🔐 Login & Sign up | ✅ Done |
| 🏠 Home feed | ✅ Done |
| 🎞️ Stories (UI) | ✅ Done |
| 🖼️ Create post | ✅ Done |
| ❤️ Like posts | ✅ Done |
| 💬 Comments | ✅ Done |
| 🔖 Save posts | ✅ Done |
| 👤 Profile screen | 🚧 In progress |
| 🤝 Follow / Following | 🚧 In progress |
| 🔍 Search users | 🚧 In progress |

---

## 🛠️ Tech Stack

- **Framework:** Flutter
- **Language:** Dart
- **State management:** Provider
- **Authentication & database:** Firebase Auth, Cloud Firestore
- **Image storage:** Cloudinary

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- A [Firebase](https://console.firebase.google.com) project (free Spark plan)
- A [Cloudinary](https://cloudinary.com) account (free plan)

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/aqib21ms/Flutter-Instagram-Clone.git
cd Flutter-Instagram-Clone

# 2. Install dependencies
flutter pub get

# 3. Connect your own Firebase project
dart pub global activate flutterfire_cli
flutterfire configure

# 4. Add your Cloudinary cloud name and upload preset in the project's Cloudinary config

# 5. Run the app
flutter run
```

> Firebase config files and Cloudinary keys are not included in this repository. You need to generate your own.

---

## 🗺️ Roadmap

- [x] Authentication
- [x] Feed, stories UI, posts, likes, comments, saved posts
- [ ] Profile screen
- [ ] Follow / unfollow
- [ ] Search users

---

## 👨‍💻 Author

**Aqib**
GitHub: [@aqib21ms](https://github.com/aqib21ms)

---

<p align="center">⭐ If you like this project, please give the repo a star!</p>