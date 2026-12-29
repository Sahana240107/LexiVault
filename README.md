# LexiVault: Phase 0 (foundation)

Needs the Flutter SDK (stable) and Android Studio. In this folder run:

    flutter create . --platforms=android --org com.example
    flutter pub get
    flutter analyze
    flutter test
    flutter run

Change `com.example` to your own app ID prefix before running the first command.

Then start Git:

    git init
    git add .
    git commit -m "Phase 0: foundation"

## Layout
- `lib/app`: app and navigation shell
- `lib/core`: theme and shared widgets
- `lib/features`: one folder per screen
- `assets`: fonts (OFL licences included) and watermark
