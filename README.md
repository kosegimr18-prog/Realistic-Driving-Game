# Realistic Driving Game

A free Godot 4 project targeting Android.

## Implemented in the current prototype
- Procedurally generated road, lane markings, blockout buildings, roadside trees and street lamps
- Player car assembled from 3D primitives
- Keyboard controls and on-screen touch buttons
- Acceleration, braking, reverse and steering baseline
- Follow camera with speed-responsive smoothing
- Live speed display in km/h

## Controls
- W / Up: accelerate
- S / Down: brake, then reverse
- A / Left: steer left
- D / Right: steer right
- Touch controls are displayed in-game.

## Run
Open this folder in Godot 4.3 or newer and run `res://scenes/main.tscn`.

## Important status
This is an early prototype foundation, not a finished realistic simulator or Android APK. It has not yet been run through the Godot editor or tested on a physical Android device in this workflow. Physics tuning, mobile layout checks, traffic, engine audio, higher-quality 3D assets and Android export remain to be implemented and verified.
