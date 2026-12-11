# Pallanguzhi (பல்லாங்குழி)

Traditional South Indian Tamil Mancala board game built in **Godot 4.7.2** for **Android**, **iOS**, and **Desktop**.

## Features
- **Play vs AI ("Kaveri")** with Easy, Medium, and Hard difficulty
- **2 Players**: Pass & Play (same device) and **Wi-Fi / Mobile Hotspot (1v1)** with automatic LAN discovery and always-bottom-row player perspective
- **Classic Multi-Round (*Kattai*)** & **Single Round** modes
- **5 or 6 Seeds / Pit**, toggleable **Pasu** (4-seed instant claim) rule, and **Cowrie Shells / Tamarind Seeds**
- **Bilingual UI**: Live **English / தமிழ்** switching
- **Animated Sowing**: Flying shell arcs, *Pasu*/capture sparkle bursts, `1x` / `2x` speed toggle, Undo, Hint, and custom animated launch splash screen

## Automated Builds (GitHub Actions)
Every push to `main` or tag `v*` triggers `.github/workflows/build-release.yml`:
- **Android**: Builds & signs `Pallanguzhi.apk` (`armeabi-v7a` + `arm64-v8a`)
- **iOS**: Exports Xcode project on `macos-latest` and builds `Pallanguzhi-unsigned.ipa` (ready for sideloading via Sideloadly / AltStore)
- **Releases**: Pushing a version tag (e.g. `git tag v1.0.0 && git push origin v1.0.0`) automatically publishes both `Pallanguzhi.apk` and `Pallanguzhi-unsigned.ipa` to GitHub Releases.
