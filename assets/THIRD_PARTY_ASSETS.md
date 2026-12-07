# Third-party assets

## Spectral GT RS vehicle model

- Source: https://github.com/JaronKBragg7337/spectral-gt-rs
- File: `spectral_gt_rs_game_ready.glb`
- Pinned source revision: `34499c501908818a2b08e589a7aecf963343cee7`
- License: CC0 1.0 Universal, as declared by the source repository's LICENSE file.
- Build integration: GitHub Actions downloads this exact pinned file into `assets/vehicles/` before Godot imports and exports the project.
- Orientation note: the source vehicle faces +X; the game aligns it to its road-forward axis (-Z).

The binary is fetched during CI rather than committed to this repository. If you open the project outside CI without the asset, the built-in fallback vehicle remains available.
