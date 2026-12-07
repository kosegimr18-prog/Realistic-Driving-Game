# Realistic Driving Game

A free Godot 4.4.1 driving-game prototype targeting Android.

## Current prototype features

- Connected multi-street city grid with cross streets, intersections, sidewalks, crosswalks and lane markings.
- Thirty imported CC0 city-building and landmark instances, including Middle Eastern homes, glass office towers, apartment blocks, a gas station and a car dealership; assets are fetched during CI.
- Player vehicle controller with acceleration, braking, reverse, steering, lateral grip and handbrake behavior.
- Touch controls plus keyboard controls for desktop testing.
- Three camera views: chase, cockpit and hood.
- Basic cockpit layout, steering-wheel response and brake-light response on the fallback vehicle.
- Six simple traffic vehicles and a live speed display in km/h.
- City sidewalks, curbs, zebra crossings, stop lines, shopfronts and facade windows; repeated facade and road details are batched with MultiMesh for mobile efficiency.
- CC0 Poly Haven asphalt PBR albedo, OpenGL normal and roughness maps with world-triplanar road mapping.
- Six CC0 pre-pitched engine loop samples crossfaded by simulated RPM and gear changes, avoiding audible restarts from a long looping recording.
- Imported vehicle wheel-mesh animation and front-wheel steering response.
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

The imported model is sourced from [spectral-gt-rs](https://github.com/JaronKBragg7337/spectral-gt-rs). The engine loop layers are from [OpenGameArt's racing car engine sound loops](https://opengameart.org/content/racing-car-engine-sound-loops), licensed CC0 1.0. Asset provenance is in [assets/THIRD_PARTY_ASSETS.md](assets/THIRD_PARTY_ASSETS.md).

## Honest project status

This remains an early playable prototype, not a finished realistic driving simulator. The imported vehicle and city models are part of the automated build path, but the project still needs visual inspection on an Android device, improved vehicle physics and collision response, reliable multi-touch steering, RPM-based crossfaded engine loop layers and in-car audio tuning, richer traffic behavior, pedestrians, weather and performance tuning. A successful CI export does not by itself mean the APK has been tested on a physical phone. A successful CI export does not by itself mean the APK has been tested on a physical phone.
