# Source-Code/

The **ORNIVA – Traditional Jewellery Learning and Design Application** Flutter project lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Notes

- Pure Flutter and Dart (offline-first, no backend technologies).
- Local persistence uses `shared_preferences`.
- Package name: `orniva` (`com.example.orniva`).
