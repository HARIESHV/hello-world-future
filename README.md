# HELLO WORLD! — Welcome to the Future

A premium, futuristic **single-screen** Hello World application built with Flutter, React (Vite), Express, Three.js, and GSAP. Opens directly into a glowing 3D Hello World experience — no login, no extra pages, no extra features.

## Highlights

- **One screen only**: animated gradient `HELLO WORLD!` headline + `Welcome to the Future.` subtitle + one `Say Hello` button.
- **3D scene (Web / Three.js)**: rotating 3D Earth with procedural glowing continents, city lights, clouds and Fresnel atmosphere; floating neon cubes, spheres and icosahedrons; 3 glowing orbital rings with travelling satellites; 2,200 twinkling stars; extruded 3D `HELLO WORLD` typography; smooth GSAP camera entrance, parallax drift, drag-to-rotate with inertia, and bloom glow.
- **3D scene (Flutter / pure Dart)**: perspective-projected rotating Earth with continents, lat/long wireframe, city lights, Fresnel rim; tilted neon rings with depth-correct occlusion; tumbling 3D cubes & glowing orbs; 170 twinkling 3D stars; orbiting 3D `HELLO WORLD` characters; drag-to-rotate with inertia — zero native plugins required.
- **Glassmorphism UI + GSAP/Flutter animations**: staggered neon letter entrance, shimmering glass button, animated glass popup displaying `Hello! Have a Wonderful Day!` with live `GET /api/hello` response.
- **Theme**: `#080B12` background, `#00E5FF` neon cyan, `#8B5CF6` electric purple, `#FFFFFF` white.
- **Responsive**: desktop, tablet, mobile with adaptive camera distance and fluid typography.

## Project Structure

```
.
├── package.json            # Root helper scripts (install:all, dev, start, build)
├── backend/
│   ├── package.json        # express, cors, optional mongodb
│   └── server.js           # GET /api/hello -> {"message":"Hello World!"} + static web build
├── web/
│   ├── index.html
│   ├── vite.config.js      # /api proxy to Express
│   └── src/
│       ├── main.jsx
│       ├── App.jsx         # Single screen, GSAP entrance + popup
│       ├── styles.css      # Glassmorphism, neon gradients, responsive layout
│       └── scene/
│           ├── HelloWorldScene.js  # Three.js 3D scene + GSAP camera/entrance/pulse
│           └── earthTexture.js     # Procedural Earth & cloud textures
└── flutter_app/
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── web/index.html
    └── lib/
        ├── main.dart                    # Single screen + glass popup
        ├── services/hello_service.dart  # GET /api/hello
        ├── scene/math3d.dart            # Vec3 + perspective camera
        └── widgets/cosmic_scene.dart    # Interactive 3D CustomPainter
```

## Prerequisites

- Node.js 18+ and npm
- Flutter SDK 3.x+ with Dart 3 (only needed for the mobile/Flutter app)
- MongoDB is **optional** — the app works fully without it.

## Quick Start — Web (React + Three.js + Express)

### 1. Install dependencies

```bash
npm install
```

A `postinstall` hook automatically installs `backend/` and `web/` dependencies too (or run `npm run install:all` explicitly). `npm run build` also ensures `web/` dependencies are present before invoking Vite.

### 2. Development mode (two servers)

```bash
npm run dev
```

- Web (Vite): `http://localhost:5173` (Vite automatically uses the next free port if 5173 is busy)
- API (Express): `http://localhost:5001`
- Vite proxies `/api` → `http://localhost:5001`, so `fetch('/api/hello')` works out of the box.

### 3. Production / single-server mode

```bash
npm run build
npm start
```

Open `http://localhost:5001` — Express serves the built web app and `/api/hello` from the same origin.

### Verify the API

```bash
curl http://localhost:5001/api/hello
# {"message":"Hello World!"}
```

### Deploy to Vercel

`vercel.json` sets the build command to `npm run build` and the output directory to `web/dist`. The `api/hello.js` serverless function provides the same `GET /api/hello` → `{"message":"Hello World!"}` endpoint on Vercel, so the deployed app works without a separate Express server. Import the repository in Vercel and deploy with the default settings.

### Optional MongoDB

Set `MONGODB_URI` to enable an optional MongoDB connection (the app does not require a database):

```bash
MONGODB_URI="mongodb://127.0.0.1:27017/helloworld" PORT=5001 npm --prefix backend start
```

Change the backend port with `PORT=5055 npm --prefix backend start` (and set `VITE_API_URL=http://localhost:5055` for Vite dev).

## Flutter App (Mobile / Desktop / Web)

### 1. Generate platform folders (if not present)

The Flutter source (`lib/`, `web/`, `pubspec.yaml`) is included. If you are starting from this folder directly, generate the native Android/iOS scaffolding once:

```bash
cd flutter_app
flutter create . --platforms=android,ios,web --org=com.future.helloworld
```

> If `flutter create` overwrites `web/index.html`, restore `web/index.html` from this repository to keep the Orbitron/Space Grotesk fonts.

### 2. Add Android internet permission

In `flutter_app/android/app/src/main/AndroidManifest.xml`, add above `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

(Required only for calling `/api/hello`; the 3D scene and popup still work offline.)

### 3. Install & run

```bash
cd flutter_app
flutter pub get
flutter run
```

- **Android emulator**: default API base is `http://10.0.2.2:5001` (host machine's Express server).
- **Physical device / LAN**: run the backend with `PORT=5001` and pass your machine's LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5001
```

- **Flutter Web**: relative `/api/hello` is used; serve behind the Express static build or any proxy that forwards `/api` to port 5001.

The Flutter app is self-contained: its interactive 3D scene is rendered with a custom Dart perspective painter, so it needs no WebView, no Three.js runtime, and no platform-specific 3D plugins.

## Controls

- Click / tap **Say Hello** → animated glass popup: `Hello! Have a Wonderful Day!`
- Drag anywhere on the 3D scene → rotate Earth, rings, cubes and orbiting typography with inertia.
- Click / tap the backdrop or press `Esc` → dismiss the popup.

## Scope

Strictly a Hello World application: one screen, one button, `GET /api/hello`, nothing else. Uses only free and open-source packages (React, Vite, Three.js, GSAP, Express, CORS, MongoDB driver, Flutter, `http`).
