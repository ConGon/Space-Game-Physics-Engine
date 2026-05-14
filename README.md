# Advanced Orbital Physics Simulation

This is a Godot 4 spaceflight sandbox inspired by Kerbal Space Program. It uses a structured `src/` layout and custom orbital simulation code so the ship can launch, coast, orbit, enter atmosphere, experience drag, land, and interact with multiple celestial bodies.

The project now starts at a professional main menu with New Flight, Continue placeholder, Settings, Controls, Credits, and Quit. New Flight launches the simulation scene.

## Features

- 3D launch vehicle with throttle, fuel, attitude control, and prograde stability assist.
- Scaled Newtonian gravity from multiple celestial bodies.
- Atmospheric drag, dynamic pressure, surface contact, bounce, and ground friction.
- Time scale cycling and fixed substeps for more stable orbital prediction.
- Live telemetry HUD with altitude, speed, target orbital speed, gravity load, thrust acceleration, drag acceleration, and dynamic pressure.
- Procedural planet, moons, atmosphere shell, starfield, camera, and trajectory line.
- Kerbin-scale starting planet: Astra has a 6,000-unit radius with a larger atmosphere and moon distances tuned for longer orbital flight.
- Main menu with persistent graphics settings for resolution, window mode, VSync, quality preset, MSAA, render scale, shadows, and bloom toggle.

## Controls

- `W/S`: pitch
- `A/D`: yaw
- `Q/E`: roll
- `Up/Down`: throttle
- `Z`: full throttle
- `X`: cut throttle
- `B`: hold prograde stability assist
- `V`: cycle time scale
- `T`: toggle trajectory prediction
- `R`: reset launch
- Right mouse drag: orbit camera
- Mouse wheel: zoom

## Run

Open this folder in Godot 4.x and run the project. The project entry point is:

`res://src/ui/MainMenu.tscn`

The flight scene is still available at:

`res://src/main/SpaceGame.tscn`

## Validate

From this machine, the local Godot binary can run a headless smoke test:

`C:\Godot\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64.exe --headless --path E:\GameDev\Godot\PhysicsSimulation --script res://src/tests/SmokeTest.gd`

## Structure

- `src/main`: scene composition and game loop
- `src/simulation`: spacecraft, celestial bodies, gravity, drag, and contact physics
- `src/camera`: orbital camera controller
- `src/ui`: main menu, graphics settings, and telemetry HUD
- `src/visuals`: trajectory prediction renderer
- `src/tests`: headless project smoke tests
