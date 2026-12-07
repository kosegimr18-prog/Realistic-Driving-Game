# Third-party assets

## Spectral GT RS vehicle model

- Source: https://github.com/JaronKBragg7337/spectral-gt-rs
- File: `spectral_gt_rs_game_ready.glb`
- Pinned source revision: `34499c501908818a2b08e589a7aecf963343cee7`
- License: CC0 1.0 Universal, as declared by the source repository's LICENSE file.
- Build integration: GitHub Actions downloads this exact pinned file into `assets/vehicles/` before Godot imports and exports the project.
- Orientation note: the source vehicle faces +X; the game aligns it to its road-forward axis (-Z).

## Engine RPM loop layers

- Source: https://opengameart.org/content/racing-car-engine-sound-loops
- Author: domasx2.
- Files: `assets/audio/engine_loops/loop_0.wav` through `loop_5.wav`.
- License: CC0 1.0 Universal, as listed on the OpenGameArt asset page. The author states the loops were remade from a public-domain source recording; attribution is optional.
- Purpose: six pre-pitched engine loop samples are blended according to simulated engine RPM and gear changes. This replaces the old single 60-second clip, whose full-file loop made the restart audible.
- Build integration: GitHub Actions downloads all six WAV files before Godot imports the project.

The previously tested Ferrari 250 GTO OGG sample is no longer used by the active engine audio system.

## Road surface PBR textures

- Source: https://polyhaven.com/a/asphalt_02
- Asset: Asphalt 02 by Rob Tuytel.
- Files: `assets/textures/asphalt_02_albedo.jpg`, `asphalt_02_normal.jpg`, and `asphalt_02_roughness.jpg`.
- License: CC0 1.0 Universal, public domain dedication; commercial use and modification are permitted without attribution.
- Use: world-triplanar asphalt albedo, OpenGL normal, and roughness maps on the connected road network.
- Build integration: GitHub Actions fetches the 2K JPG maps before Godot import.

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


## Expanded realistic city architecture (Mint CC0)

The first city pass now mixes ten distinct building GLBs instead of repeating only four building types. Six additional models are fetched during CI and are CC0 1.0 Universal, including their embedded textures:

| In-game asset | Source page | License |
|---|---|---|
| Egyptian Apartment Building | https://mint.gg/free-3d-models/egyptian-apartment-building | CC0 1.0 |
| Middle Eastern Bazaar Street | https://mint.gg/free-3d-models/middle-eastern-bazaar-street | CC0 1.0 |
| Modern Apartment Building | https://mint.gg/free-3d-models/modern-apartment-building | CC0 1.0 |
| Modern Commercial Building | https://mint.gg/free-3d-models/modern-commercial-building | CC0 1.0 |
| Concrete Parking Garage | https://mint.gg/free-3d-models/concrete-parking-garage | CC0 1.0 |
| Convenience Store Building | https://mint.gg/free-3d-models/convenience-store-building | CC0 1.0 |

Source pages declare each model as a textured GLB, free for commercial use and modification under CC0 1.0. Models are downloaded from their published Mint artifact URLs in both validation and Android build workflows. Their in-game scales are starting values and will be visually tuned in the next scene review.

## Distinct city traffic vehicles (Mint CC0)

The moving traffic pool now uses seven separate realistic vehicle silhouettes rather than recoloring one sports car. All seven are Mint GLB models published under CC0 1.0 Universal, including embedded textures; the CI workflows download the exact artifact URLs before Godot import.

| In-game asset | Source page | License |
|---|---|---|
| 1990s Family Sedan | https://mint.gg/free-3d-models/1990s-family-sedan | CC0 1.0 |
| Black Crossover SUV | https://mint.gg/free-3d-models/black-crossover-suv | CC0 1.0 |
| Silver Sedan Car | https://mint.gg/free-3d-models/silver-sedan-car | CC0 1.0 |
| White Taxi Sedan | https://mint.gg/free-3d-models/white-taxi-sedan | CC0 1.0 |
| White Delivery Van | https://mint.gg/free-3d-models/white-delivery-van | CC0 1.0 |
| White Crossover SUV | https://mint.gg/free-3d-models/white-crossover-suv | CC0 1.0 |
| Blue Pickup Truck | https://mint.gg/free-3d-models/blue-pickup-truck | CC0 1.0 |

These are background traffic models, not player-selectable garage cars. Their wheels are static meshes in the source assets; wheel animation and model-specific fit are separate follow-up work.
