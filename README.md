# ORNIVA – Traditional Jewellery Learning and Design Application

> **Chest No:** `<Chest Number>`  
> **Platform:** Android (Flutter)  
> **Latest Release:** `v1.0.0` — `apk/orniva-1.0.0.apk`  
> **Status:** `Completed`

---

## Description

ORNIVA is an offline-first traditional Indian jewellery learning and interactive design application built with Flutter and Dart. It solves the lack of a unified, accessible space for exploring regional Indian jewellery heritage alongside hands-on ornament design. Students, jewellery enthusiasts, learners, and aspiring designers can browse heritage crafts, study historical and cultural context, test their knowledge, and compose custom pieces without needing internet access. Users move smoothly from splash and onboarding into a five-tab workspace featuring Home, Explore, a centered Design Studio, Saved collection, and Profile. Key capabilities include multi-facet local search and filtering, side-by-side jewellery comparison, 8 regional collections, interactive quizzes with progress tracking, and a live `CustomPainter` design studio and layer editor with undo/redo and real PNG export. All data—including 26 bundled museum photographs, 5 SQLite tables, saved designs, favourites, quiz results, and user preferences—persists locally on-device with no backend or cloud dependency. The interface applies a responsive, jewellery-inspired Material 3 palette (maroon, antique gold, warm cream, and dark obsidian) supporting both light and dark modes, scalable typography, and serif/sans heading options. Privacy and reliability are built in: the Android manifest requests no `INTERNET` permission, all images include offline fallbacks, and destructive actions use confirmation dialogs or undo support. This release is a complete, standalone local mobile application focused on traditional Indian jewellery education and personal design creation.

---

## Outcome

- **User Impact:** Brings traditional Indian jewellery exploration, structured heritage learning, interactive quizzes, and hands-on ornament customisation together in one offline mobile app.
- **Functional Deliverable:** Complete Flutter application with `16` screens, `26` traditional jewellery items with local museum photographs, `5` local SQLite tables, `SharedPreferences` persistence, a custom ORNIVA launcher icon, and a signed release APK (`apk/orniva-1.0.0.apk`).
- **Quality & Reliability:** Verified with `dart analyze --fatal-infos --fatal-warnings` (`0` issues), `flutter test` (`63` tests across `25` test files passed), responsive viewport/keyboard overflow checks, end-to-end persistence testing, and `flutter build apk --release` (`58.1 MB`).

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.3`, Dart `3.14.3` |
| **UI & Design** | Material 3 (`material_ui`), custom light/dark heritage themes, responsive layouts, `CustomPainter` |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` (`OrnivaProvider`) |
| **Local Storage / DB** | SQLite (`sqflite`) for catalog, designs, favourites, quizzes & results; `SharedPreferences` for settings & profile |
| **Media & Device APIs** | `image_picker`, `path_provider`, `path`, `share_plus`, `flutter_launcher_icons` |
| **Testing & Quality** | `flutter_test`, `sqflite_common_ffi`, `flutter_lints`, `dart analyze`, `aapt2` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Key Features

- **Splash, Onboarding & 5-Tab Navigation:** Animated ORNIVA splash screen, 3-slide onboarding flow (`Skip`, `Next`, `Back`, `Get started`), and a bottom navigation bar featuring Home, Explore, a centered Design Studio, Saved, and Profile with smooth transitions.
- **Heritage Catalog, Categories & Regional Collections:** Explore `26` traditional Indian jewellery items stored locally in SQLite across `8` categories (Necklaces, Earrings, Bangles, Rings, Anklets, Waist Belts, Head Ornaments, Bridal Jewellery) and `8` regions (Tamil Nadu, Kerala, Karnataka, Andhra Pradesh, Rajasthan, Gujarat, Odisha, West Bengal), each paired with distinct offline museum photographs and detailed heritage cards.
- **Local Search, Filters & Comparison:** Instant offline search across name, category, region, and material with multi-facet filter sheets, sorting, removable chips, clear-all, empty states, and side-by-side/stacked jewellery comparison.
- **Interactive Design Studio & Layer Editor:** Live customisation of base designs, metals (gold, silver, rose gold, and more), stones, beads, pendants, patterns, and decorative elements, plus a touch-driven editor supporting add, remove, duplicate, resize, reposition, 30-step undo/redo, and reset.
- **Save, Manage, Export & Share Designs:** Local SQLite design library (`My Designs`) supporting naming, reopening, editing, duplicating, and deleting designs across restarts, plus real `RenderRepaintBoundary` PNG export and native Android sharing via `share_plus`.
- **Saved Collection, Quizzes & Progress Dashboard:** Bookmark favourites with undo/clear-all support, take interactive learning activities (multiple-choice heritage quizzes, identify-the-jewellery, and regional questions) with immediate explanations, and track scores, rank, saved pieces, and recently viewed items automatically.
- **Profile, Settings & Full Offline Support:** Editable profile details, device profile image selection (`image_picker`), light/auto/dark theme toggle, font scale slider (`85%–130%`), heading style toggle, notification preferences, privacy dialog, and reset options—all persisted locally with no internet required.

---

## Screenshots

<!-- Replace or add ORNIVA screenshots saved inside assets/screenshots/ -->

| App Shell | Explore / Details | Design Studio |
| :---: | :---: | :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) | `<!-- assets/screenshots/02-explore.png -->` | `<!-- assets/screenshots/03-design-studio.png -->` |

---

## App Icon

ORNIVA uses a custom square launcher icon stored at `assets/icon.png` (`512×512`) and generated across all Android `mipmap-*/ic_launcher.png` densities.

To regenerate the Android app icon after replacing `assets/icon.png`:
1. Save a square PNG image to `assets/icon.png` (recommended `1024×1024` or `512×512`).
2. Run inside `Source-Code/`:
   ```bash
   flutter pub get
   dart run flutter_launcher_icons
   ```
3. Rebuild the app/APK.

---

## Latest Release & APK

- **Version:** `v1.0.0` (`versionCode`: `1`)
- **Application ID:** `com.example.orniva`
- **Build Command:** `flutter build apk --release`
- **APK File:** [`apk/`](apk/) → [`apk/orniva-1.0.0.apk`](apk/orniva-1.0.0.apk) (`60,933,447` bytes / `58.1 MB`)
- **Build Output:** `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- **ABIs Included:** `arm64-v8a`, `armeabi-v7a`, `x86_64` (`minSdk 24`, `targetSdk 36`, `compileSdk 36`)
- **Changelog Entry:** See the top section of [CHANGELOG.md](CHANGELOG.md) for the latest release notes and commit progression.

---

## Project Structure

```text
.
├── Source-Code/                    # Flutter application
│   ├── lib/
│   │   ├── constants/              # App strings, design templates & jewellery options
│   │   ├── database/               # Local SQLite database (orniva_jewellery.db)
│   │   ├── models/                 # Jewellery, design, quiz & preference models
│   │   ├── providers/              # OrnivaProvider state management
│   │   ├── routes/                 # App routing helpers
│   │   ├── screens/                # 16 application screens
│   │   ├── services/               # Learning data, export & local services
│   │   ├── theme/                  # Light/dark Material 3 theme & spacing
│   │   ├── utils/                  # Shared helpers & formatters
│   │   └── widgets/                # Reusable cards, bottom nav & design canvases
│   ├── assets/
│   │   ├── data/                   # Local seed assets
│   │   ├── icons/                  # Local icon assets
│   │   └── images/                 # 26 offline museum jewellery photographs + ATTRIBUTION.md
│   ├── android/                    # Android Gradle & manifest configuration
│   ├── web/                        # Web entry point & manifest
│   ├── test/                       # 25 unit, widget, responsive & E2E test files
│   └── pubspec.yaml                # Dependencies, assets & launcher icon config
├── apk/                            # Compiled release APK (orniva-1.0.0.apk)
├── assets/
│   ├── icon.png                    # Source launcher icon (512×512)
│   └── screenshots/                # Screenshots embedded in README & documentation
├── .agents/                        # Commit progression changelog builder skill
├── setup/                          # Setup scripts (setup.ps1, setup.sh) & workflow instructions
├── CHANGELOG.md                    # Two-commit progression log & release history
└── README.md                       # Project overview & latest release documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (`3.50.3` / latest stable) and Dart SDK (`3.14.3`+)
- Android Studio / Android SDK (`compileSdk 36`) & JDK 17 (for Android builds)
- Git

### Run Locally
```bash
# 1. Clone the repository
git clone https://github.com/nisha12547/Orniva.git
cd Orniva

# 2. Install Flutter dependencies
cd Source-Code
flutter pub get

# 3. Run the app
flutter run
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
Copy the generated APK from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` into `apk/orniva-1.0.0.apk`.

### Preview Web Build Locally
```bash
cd Source-Code
flutter build web --release
cd ..
python -m http.server 8080 --directory Source-Code/build/web
```
Open `http://localhost:8080` in your browser.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `dart analyze --fatal-infos --fatal-warnings` | `PASS` — `0` issues |
| Unit, Widget, Responsive & E2E Tests | `flutter test` | `PASS` — `63` tests across `25` files |
| Release APK Build | `flutter build apk --release` | `PASS` — `58.1 MB` (`60,933,447` bytes) |
| Web Release Build | `flutter build web --release` | `PASS` — Wasm dry run succeeded |
| APK Manifest Inspection | `aapt2 dump badging apk/orniva-1.0.0.apk` | `PASS` — Label `ORNIVA`, package `com.example.orniva`, no `INTERNET` permission |

---

## Limitations & Future Scope

- **Current Limitations:**
  - Local-only offline storage (`SQLite` + `SharedPreferences`); no cloud sync, user authentication, or remote backend.
  - Release APK is currently signed with the debug signing config (`signingConfigs.getByName("debug")`); a production keystore and custom `applicationId` should be configured before Play Store publishing.
  - `lintVital` release checks are disabled in Gradle to work around an AGP 9.3.1 + JDK 17 `NoSuchMethodError (List.removeLast)` issue inside third-party plugin lint tasks, and `share_plus` emits a non-fatal Kotlin Gradle Plugin (KGP) migration warning.
  - In web previews (`kIsWeb`), SQLite, direct PNG file export, and local `File`-backed profile images fall back gracefully since those features target Android/desktop builds.
- **Future Enhancements:**
  - Optional encrypted backup/export for saved designs and learning progress.
  - Additional regional jewellery collections, artisan stories, and expanded quiz packs.
  - Production release keystore signing and migration of plugins to Built-in Kotlin.

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
