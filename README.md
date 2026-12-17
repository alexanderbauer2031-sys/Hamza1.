# Medieval Duel – V0.1

A first playable Godot 4.8 prototype focused on first-person directional sword combat.

Created by Free0Kira.

The arena, longsword, arms and training dummy are built from procedural low-poly geometry; no external assets are required.

## Run

1. Extract the ZIP.
2. Open `project.godot` in Godot 4.8.
3. Press F6/F5 or the Play button.

## PC controls

- **WASD** – Move
- **Right mouse button + mouse movement** – Rotate camera
- **Left mouse button + drag** – Directional sword attack
- **Left mouse click without dragging** – Pierce
- **F** – Toggle focus on the training dummy

## Mobile controls

- **Lower-left circle** – Virtual movement joystick
- **Fixed lower-right fighting cursor** – Touch and drag from the cursor, then release to attack
- **Touch anywhere else** – Rotate camera
- **FOCUS button** – Toggle focus on the dummy
- Landscape orientation is configured in the project settings.

## Combat

There are eight directional slash sectors plus a stationary-tap pierce. Attacks use predefined sword motions. The player cannot start another attack until the current swing and recovery finish. A successful hit deals 20 damage. The dummy has 100 health, falls when defeated, disappears briefly, then respawns.

## Prototype limitations

This is a mechanics-first prototype. Character arms, sword, arena and dummy are temporary procedural models. The attack hit check currently uses distance and forward-facing alignment rather than detailed blade collision. Mobile touch controls are implemented, but should be tested on a real device and tuned for its screen dimensions.
