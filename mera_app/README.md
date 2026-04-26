# 🔐 Mera App — Flutter

Aapki personal, fully secure app!

## Features
- 🔐 **PIN Lock** — App kholte hi lock screen, 5 fails = 30s ban, auto-lock on background
- 📞 **Contacts** — Add, edit, delete, search, call/SMS/email direct
- 📅 **Calendar** — Monthly view, events add karo, notifications
- 🖼️ **Gallery** — Camera ya gallery se photos, full-screen viewer
- 📖 **Books** — Apni kahani/novel likho, word count tracker
- 🔒 **Private Notes** — PIN-protected personal diary

## Project Structure
```
lib/
├── main.dart              # App entry, theme, AppColors
├── models/
│   └── models.dart        # Data classes (Contact, Event, Photo, Book, Note)
├── providers/
│   └── store.dart         # SharedPreferences data layer
├── widgets/
│   └── common.dart        # Reusable UI components
└── screens/
    ├── lock_screen.dart   # PIN lock UI
    ├── home_screen.dart   # Dashboard + bottom nav
    ├── contacts_screen.dart
    ├── calendar_screen.dart
    ├── gallery_screen.dart
    ├── books_screen.dart  # Books + Notes editors
    └── notes_screen.dart
```

## Setup — Laptop pe (APK banane ke liye)

### Step 1: Flutter Install karo
```bash
# Download from: https://flutter.dev/docs/get-started/install
# Android Studio bhi install karo
flutter doctor  # Sab green hona chahiye
```

### Step 2: Project setup
```bash
cd mera_app
flutter pub get
```

### Step 3: pubspec.yaml mein ek dependency add karo
```yaml
# url_launcher add karo (contacts calls ke liye)
url_launcher: ^6.2.5
```
Phir: `flutter pub get`

### Step 4: APK Build karo
```bash
# Debug APK (testing ke liye)
flutter build apk --debug

# Release APK (final — chhota aur fast)
flutter build apk --release --split-per-abi
```

APK milega: `build/apk/release/app-arm64-v8a-release.apk`

### Step 5: Phone pe install karo
```bash
# USB se
flutter install

# Ya manually: APK file phone mein copy karo aur open karo
# (Settings > Install unknown apps ON karna hoga)
```

## Online APK (Bina laptop ke)

Agar laptop nahi hai toh **GitHub + Codemagic** free mein use karo:
1. GitHub pe account banao
2. Is project ko upload karo
3. codemagic.io pe free account banao
4. Connect karo → Automatic APK build hoga!

## Data Security
- Sab data **phone ke andar** SharedPreferences mein
- No internet, no server, no cloud
- PIN sirf aap jaante ho — recover nahi ho sakta (remember karo!)
- App background mein jaate hi auto-lock

## PIN Bhool Gaye?
App ka data clear karna hoga:
Settings > Apps > Mera App > Clear Data

(Isse sab data delete hoga — backup lena!)

## Backup Feature (Coming soon)
Future mein JSON export/import add hoga.
