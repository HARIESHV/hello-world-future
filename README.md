# Hello World 3D — Flutter Android App

A premium, futuristic **single-screen** 3D Hello World application built with **Flutter and Dart only** for Android. No web technologies, no backend, no login, and no extra screens.

## What's inside

- **One screen only**: animated gradient `HELLO WORLD!` headline and `Welcome to the World of Innovation.` subtitle.
- **Interactive 3D scene** (`CustomPainter` + `vector_math` perspective projection):
  - Rotating 3D Earth with glowing continents, lat/long wireframe, city lights, Fresnel neon rim and atmospheric aura.
  - 3 tilted glowing orbital rings with travelling satellites and depth-correct occlusion.
  - Floating, tumbling 3D cubes, octahedrons and glowing orbs.
  - 260 animated twinkling stars / light particles.
  - Orbiting perspective-projected 3D `HELLO WORLD` typography.
  - Drag anywhere to rotate the entire 3D world with inertia.
- **Material 3 + AnimationController**: staggered letter-by-letter neon entrance, pulsing glow, animated glass button and animated Lottie glow rings inside the popup.
- **One button**: `SAY HELLO` → animated glassmorphism popup showing `Hello! Have a Wonderful Day!`. Tap the backdrop (or press Esc) to dismiss.
- **Clean UI**: debug banner disabled, no AppBar, no loading overlays, no scrollbars, no unwanted panels or borders; edge-to-edge dark system bars and portrait orientation.

### Theme

| Role | Color |
|---|---|
| Background | `#080B12` |
| Neon cyan | `#00E5FF` |
| Electric purple | `#8B5CF6` |
| White | `#FFFFFF` |

## Project structure

```
.
├── android/                      # Android native configuration + launcher icons
│   └── app/
│       ├── build.gradle.kts      # applicationId, minSdk 24, release build
│       └── src/main/
│           ├── AndroidManifest.xml   # portrait, hardware acceleration, theme
│           ├── res/values/strings.xml    # app_name = Hello World 3D
│           ├── res/values/colors.xml
│           ├── res/values/styles.xml
│           └── res/mipmap-*/ic_launcher*.png   # professional neon Earth icon
├── assets/
│   ├── fonts/                    # Orbitron + Space Grotesk (OFL licensed)
│   └── lottie/hello_glow.json    # free Lottie glow animation
├── lib/
│   ├── main.dart                 # Material 3 app, edge-to-edge, no debug banner
│   ├── screens/hello_world_screen.dart  # single screen, AnimationControllers
│   ├── scene/
│   │   ├── math3d.dart           # Vector3 / Matrix4 camera & projection
│   │   ├── earth_data.dart       # coastline & city-light coordinates
│   │   └── cosmic_painter.dart   # CustomPainter 3D renderer
│   ├── widgets/hello_popup.dart  # glassmorphism + Lottie popup
│   └── theme/app_colors.dart
├── test/widget_test.dart
├── pubspec.yaml
└── analysis_options.yaml
```

## Requirements

- Flutter SDK 3.x with Dart 3
- Android SDK (platform 34+, build-tools 34+) and JDK 17
- An Android phone running Android 7.0 (API 24) or newer

## Setup

```bash
flutter pub get
flutter analyze
flutter test
```

## Run on a device

Enable USB debugging on your Android phone, connect it, then:

```bash
flutter devices
flutter run --release
```

## Build the release APK

```bash
flutter build apk --release
```

The installable APK is generated at:

```
build/app/outputs/flutter-apk/app-release.apk
```

Install it on a phone with:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### Notes on signing

The release APK is signed with the default Android debug key so it installs directly on phones for testing and distribution outside the Play Store. For Play Store publishing, create your own keystore and add `android/key.properties` (already gitignored) plus a signing block in `android/app/build.gradle.kts`.

## Configuration

- **Application name**: `Hello World 3D` (`android/app/src/main/res/values/strings.xml`)
- **Package / application ID**: `com.future.helloworld3d`
- **Minimum SDK**: 24 (Android 7.0, Flutter's default)
- **Orientation**: portrait only
- **Hardware acceleration**: enabled

## License

Fonts are bundled under the SIL Open Font License (see `assets/fonts/OFL-*.txt`). All code is free and open source.
