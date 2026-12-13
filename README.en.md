<div align="center">

# Word Atlas · 词光 — Android Port

**See the word. Hear it. Make it yours — now in your pocket.**

An Android port of the open-source [Word Atlas (词光)](https://github.com/designfuchen/word-atlas) project: the pure React frontend packaged as an offline-capable native APK via Capacitor.

[![Code: MIT](https://img.shields.io/badge/Code-MIT-17283B?style=flat-square)](LICENSE)
[![Dataset: CC BY 4.0](https://img.shields.io/badge/Dataset-CC_BY_4.0-AD5038?style=flat-square)](CONTENT_LICENSE.md)
[![Platform: Android](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android)](BUILD.md)

</div>

---

## What this is

Upstream Word Atlas is an illustrated IELTS vocabulary app: 7,298 entries, one illustration per word, UK & US audio, FSRS spaced repetition, a WebGL2 word galaxy — local-first and account-free.

**This repository is its Android port**, aimed at running the tool as a real offline-capable app on a phone. The frontend is the upstream code (React 19 + TypeScript + Vite); the shell is **Capacitor** (Android WebView) — no Rust / Tauri involved.

> Upstream is made by [@designfuchen](https://github.com/designfuchen). This port only handles packaging and mobile adaptation; the dataset and media remain the original authors' work.

## Differences from upstream

| | Upstream | This port |
| :--- | :--- | :--- |
| Form | Web app / native iOS app | **Android APK** (WebView shell) |
| Frontend | React 19 + Vite | Same, upstream code reused |
| Packaging | — / Tauri (iOS) | **Capacitor 7 + Gradle**, JDK 21 / SDK 36 |
| Asset paths | Web deployment | Relative `./` for local WebView |
| Media | Online + cache | Fully bundled into APK for offline use |

## Build the Android APK

Full guide: [BUILD.md](BUILD.md). Quick start (Git Bash, Windows):

```bash
npm ci                 # install frontend deps
npm run build          # build frontend into dist/
npx cap sync android   # sync assets into the Android project
bash build-apk.sh      # compile and sign, produce the APK
```

Output: `android/app/build/outputs/apk/release/app-release.apk`

**Verified build** (2026-12-13): package `com.evan.wordatlas`, versionName `1.0`, label "词光", minSdk 24 / targetSdk 36, v2 signed, `INTERNET` permission only. The full APK is ~639MB (all illustrations and audio included).

Build settings are pinned in `build-apk.sh` and `BUILD.md`: JDK 21, Android SDK 36, local Gradle 8.14.3, domestic Maven mirrors, Vite relative paths. The first full build is slow (~20 min) due to 37k media files; incremental rebuilds are fast.

> **Note**: the signing keystore (`android-signing/word-atlas.jks`) and password config are excluded by `.gitignore` and are **not in this repo**. Generate your own keystore and configure `android/keystore.properties` before building — see `BUILD.md`.

## Run the frontend locally

Requires Node.js 20+ and npm:

```bash
npm ci
npm run dev            # open http://localhost:5188
npm test               # unit tests
npm run check:atlas    # dataset & media validation
```

## Data

The full dataset and media are included in this repo:

| Asset | Content | Path |
| :--- | :--- | :--- |
| Entries | 7,298, CEFR A1–C2, 19 topics | [JSON](data/word-atlas.json) · [CSV](data/word-atlas.csv) |
| Examples | 14,596, with Chinese translations | [Schema](docs/dataset.md) |
| Illustrations | 7,298 WebP + thumbnails | [img/](public/atlas/img/) · [thumb/](public/atlas/thumb/) |
| Audio | 22,905 UK/US/example readings | [audio/](public/atlas/audio/) |

## Licenses

| Scope | License |
| :--- | :--- |
| Application code (upstream + port changes) | [MIT](LICENSE) |
| Dataset text, illustrations, audio, SFX | [CC BY 4.0](CONTENT_LICENSE.md), attribution: Word Atlas contributors（词光） |

Local-first, no account — progress stays on your device. Content was generated with AI and ElevenLabs, not human-reviewed per entry; not an official IELTS word list.

[简体中文](README.md) · [Full build guide](BUILD.md)
