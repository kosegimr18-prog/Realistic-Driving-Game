# Realistic Driving Game

A free Godot 4.4.1 driving-game prototype targeting Android.

## Current prototype features

- Procedural test-road environment with lane markings, blockout buildings, trees and street lamps.
- Player vehicle controller with acceleration, braking, reverse, steering, lateral grip and handbrake behavior.
- Touch controls plus keyboard controls for desktop testing.
- Three camera views: chase, cockpit and hood.
- Basic cockpit layout, steering-wheel response and brake-light response on the fallback vehicle.
- Six simple traffic vehicles and a live speed display in km/h.
- Pinned CC0 1.0 vehicle asset fetched by GitHub Actions during validation and Android builds. When the asset is present, it replaces the primitive fallback visuals.

## Controls

- W / Up: accelerate
- S / Down: brake, then reverse
- A / Left: steer left
- D / Right: steer right
- Space: handbrake
- On-screen buttons: touch driving controls
- Camera button: cycle rear, cockpit and hood views

## Build and validation

GitHub Actions downloads the pinned CC0 vehicle model, imports the Godot project, runs the main scene headlessly and exports a debug Android APK.

- Godot validation workflow: `.github/workflows/godot-check.yml`
- Android APK workflow: `.github/workflows/android-apk.yml`

The imported model is sourced from [spectral-gt-rs](https://github.com/JaronKBragg7337/spectral-gt-rs). Its provenance and license notes are in [assets/THIRD_PARTY_ASSETS.md](assets/THIRD_PARTY_ASSETS.md).

## Honest project status

This remains an early playable prototype, not a finished realistic driving simulator. The imported vehicle is now part of the automated build path, but the project still needs visual inspection on an Android device, higher-quality world assets, more advanced vehicle physics, recorded engine and environment audio, richer traffic behavior, and performance tuning. A successful CI export does not by itself mean the APK has been tested on a physical phone.
