# Third-party assets

## Spectral GT RS vehicle model

- Source: https://github.com/JaronKBragg7337/spectral-gt-rs
- File: `spectral_gt_rs_game_ready.glb`
- Pinned source revision: `34499c501908818a2b08e589a7aecf963343cee7`
- License: CC0 1.0 Universal, as declared by the source repository's LICENSE file.
- Build integration: GitHub Actions downloads this exact pinned file into `assets/vehicles/` before Godot imports and exports the project.
- Orientation note: the source vehicle faces +X; the game aligns it to its road-forward axis (-Z).

## Recorded Ferrari 250 GTO engine sound

- Source page: https://commons.wikimedia.org/wiki/File:Ferrari_250_GTO,_Engine_Sound.ogg
- Direct file: https://upload.wikimedia.org/wikipedia/commons/8/8a/Ferrari_250_GTO%2C_Engine_Sound.ogg
- File: `assets/audio/ferrari_250_gto_engine.ogg`
- Creator: Provo rossi (self-published work on Wikimedia Commons).
- License: Creative Commons Attribution 4.0 International (CC BY 4.0).
- Required credit: "Ferrari 250 GTO, Engine Sound" by Provo rossi, licensed under CC BY 4.0.
- Changes: used as an in-game looping engine layer; playback pitch and volume are adjusted according to vehicle speed and throttle.
- Build integration: GitHub Actions downloads the original OGG file into `assets/audio/` before Godot imports and exports the project.

## City architecture models

All six city models below are published by Mint as GLB files under CC0 1.0 Universal. The license permits commercial use, modification and redistribution without attribution. GitHub Actions downloads the original files from their published asset URLs before importing the Godot project.

| In-game asset | Source page | License |
|---|---|---|
| Middle Eastern Town Building | https://mint.gg/free-3d-models/middle-eastern-town-building | CC0 1.0 |
| Glass Office Building | https://mint.gg/free-3d-models/glass-office-building | CC0 1.0 |
| Glass Skyscraper Tower | https://mint.gg/free-3d-models/glass-skyscraper-tower | CC0 1.0 |
| Apartment Tower Block | https://mint.gg/free-3d-models/apartment-tower-block | CC0 1.0 |
| Modern Gas Station | https://mint.gg/free-3d-models/modern-gas-station | CC0 1.0 |
| Car Dealership Showroom | https://mint.gg/free-3d-models/car-dealership-showroom | CC0 1.0 |

The source pages publish embedded textures with the GLB models and explicitly state that the mesh and textures are covered by CC0 1.0. The project scales the models uniformly for use as city buildings and roadside landmarks.

The binary assets are fetched during CI rather than committed to this repository. If you open the project outside CI without downloading these assets, the built-in fallback car remains available and the game runs without the recorded engine audio.
