# Realistic Driving Game

A Godot 4.4.1 3D driving prototype targeting Android, built around free CC0 assets.

## Current implemented systems

### City and roads
- Connected multi-street grid with intersections, sidewalks, curbs, zebra crossings, stop lines, lane markings and reflective road studs.
- Thirty imported CC0 city-building/landmark instances, plus twelve storefronts, four bus shelters, marked parking courts, parked vehicles, benches, bins, bollards and directional signs.
- Elevated two-lane bypass with ramps, guardrails and support piers.
- Recessed two-way underpass with connected ramps, collision geometry, reflective lane guidance and automatic headlights.
- Industrial logistics area with warehouses, loading doors, containers, a gated yard and a freight mission destination.
- Imported city meshes use distance-based visibility fading for mobile performance.

### Player vehicle
- One imported CC0 player car with cockpit, steering wheel, four independently suspended wheel assemblies, front-wheel Ackermann steering, wheel spin, body pitch/roll/heave and three camera views.
- Vehicle controller includes acceleration, braking, reverse, speed-sensitive steering, lateral tyre forces, combined grip limits, load transfer, handbrake oversteer and yaw recovery.
- Collision damage affects engine output, braking and tyre grip.
- Fuel use, refuelling, repair and paint purchases are connected to the in-game economy.
- Six CC0 engine audio loop layers are blended by the simulated RPM target; actual sound quality still needs listening tests on a phone.

### Traffic, weather and career
- Ten moving traffic cars using up to seven distinct CC0 models, with north/south and east/west routes.
- Traffic lights, red-light stopping and same-lane queue following with progressive braking.
- Eight lightweight animated sidewalk pedestrians and synchronized pedestrian signal heads.
- Selectable sunny, cloudy, rain, fog and storm presets; rain particles, wet-road material response and weather-dependent tyre grip.
- Twelve-minute day/night cycle, adaptive low beams, reverse lamps and turn indicators.
- Four graphics presets, three camera modes and touch controls designed to allow simultaneous steering and throttle input.
- Delivery missions, cash rewards, fuel/repair/paint spending, autosave and persistence for vehicle state, progress and graphics/weather settings.

## Controls

- W / Up: accelerate
- S / Down: brake, then reverse
- A / Left and D / Right: steer
- Space: handbrake
- On-screen controls: touch driving
- Camera: cycle rear, cockpit and hood views
- Settings: change weather and graphics quality

## Build and validation

GitHub Actions downloads the pinned CC0 assets, imports the project, launches the main scene headlessly and exports a debug Android APK.

- Godot validation: `.github/workflows/godot-check.yml`
- Android APK build: `.github/workflows/android-apk.yml`
- Asset sources and licenses: [assets/THIRD_PARTY_ASSETS.md](assets/THIRD_PARTY_ASSETS.md)

## Honest project status and remaining work

This is still a prototype, not a finished realistic driving simulator. Successful headless startup and APK export confirm project import/build health, not visual or physical correctness on a real Android device.

The largest remaining work is:
- Add several distinct selectable player cars and a proper garage/vehicle selection flow; current player garage has one imported car.
- Expand the city into clearly differentiated residential, downtown, highway and industrial districts with more unique architecture and road connections.
- Improve traffic lane changes, junction turning, yielding, obstacle avoidance and interaction with the player; current traffic is limited to two straight route axes and queue following.
- Replace the simple procedural pedestrians with varied animated models and real crossing/avoidance behavior.
- Tune the player car's tyre, suspension, braking, drivetrain and collision response against recorded in-game tests; automated math checks do not establish realistic handling.
- Visually verify imported wheel axes, steering, paint material matching, cockpit alignment, tunnel/overpass clearances, camera obstruction and rain/night lighting.
- Listen to engine, tyre, braking and environment audio on device and tune mix, attenuation and RPM transitions.
- Profile frame time, memory and thermal behavior across low-, mid- and high-end Android devices.
- Improve UI scaling and verify multi-touch controls on different screen sizes.

All bundled third-party assets are documented in `assets/THIRD_PARTY_ASSETS.md`. The current CI APK is a debug build and should not be treated as a store-ready release.
