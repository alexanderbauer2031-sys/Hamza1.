# Medieval Duel

A first-person medieval sword-fighting game built with **Godot 4.8**.

The project focuses on directional sword combat, realistic defensive stances, character animations and touch-friendly controls. The initial target platform is **iPad and mobile devices in landscape orientation**, with PC controls available for development and testing.

---

## Current Development Status

**Current development stage:** Combat System & Character Animation Integration

The project is under active development. Some systems are functional, while others are still prototypes or require further work.

### Implemented

- First-person player controller.
- 3D medieval duel environment.
- Directional attack input.
- Eight directional attack classifications:
  - Top
  - Bottom
  - Left
  - Right
  - Top Left
  - Top Right
  - Bottom Left
  - Bottom Right
- Pierce attack classification.
- Attack wind-up and strike animations for horizontal attacks.
- Guard-related input and stance functionality.
- Enemy focus system.
- Touch-oriented movement and combat input.
- Beggar 01 character model integration.
- Recovery animation integration.

### Character Recovery Animations

The current Beggar 01 GLB asset is:

`assets/characters/beggar_01_recovery_animations_v02.glb`

Godot currently recognizes these animations:

- `BalanceLoss`
- `BalanceRecover`
- `StandRecover`

These animations are available for integration into the gameplay and enemy reaction systems.

### Still In Progress

- Fixing and validating the existing Idle, Walk and Run animations.
- Fixing and validating the guard animations.
- Improving sword positioning and attack movement.
- Improving the visual quality of the sword and character arms.
- Integrating character animations into the combat system.
- Improving enemy behaviour and reactions.
- Developing the complete mobile touch interface.
- Improving the arena and character models.

---

## Controls

### PC – Development and Testing

| Input | Action |
|---|---|
| WASD | Move |
| Right Mouse Button + Mouse | Rotate camera |
| Left Mouse Button + Drag | Directional attack |
| Left Mouse Button + Click | Pierce attack |
| F | Focus enemy |

### Mobile / iPad

The intended mobile interface consists of:

- Left movement cursor for player movement.
- Right combat cursor for attacks and defensive stances.
- Camera rotation using the remaining touchscreen area.
- Enemy focus button.

The mobile interface is designed for landscape orientation.

---

## Project Structure

```text
Medieval-Duel/
├── assets/
│   └── characters/
│       └── beggar_01_recovery_animations_v02.glb
├── scenes/
│   └── main.tscn
├── scripts/
│   ├── duel.gd
│   └── player_controller.gd
├── project.godot
└── README.md
```

Additional assets and scenes may be added as development continues.

---

## Technology

- **Engine:** Godot 4.8
- **Language:** GDScript
- **3D Assets:** Blender
- **Version Control:** Git / GitHub

---

## Development Instructions

1. Clone the repository.
2. Open the project using Godot 4.8.
3. Allow Godot to import the assets.
4. Run `scenes/main.tscn`.

```bash
git clone https://github.com/free0fish/Medieval-Duel.git
```

The `main` branch is intended to contain the latest stable development version.

---

## Instructions for AI Assistants

If you are an AI assistant continuing development of Medieval Duel, follow these instructions carefully.

### 1. Understand Before Changing

- Inspect the existing project structure and relevant scripts before making changes.
- Read the current implementation instead of assuming how a system works.
- Never invent functions, node paths, animation names or variables.
- Check how existing systems interact before modifying them.

### 2. Code Changes

- Prefer complete file replacements over isolated snippets.
- Preserve existing functionality unless a change is explicitly requested.
- Explain which files will be changed and why.
- Avoid unnecessary refactoring.
- Never claim that something works without testing it.

### 3. Collaboration Workflow

- Work step by step.
- For debugging, request all relevant files and diagnostic output together whenever practical.
- Give exact terminal commands and complete code.
- Explain errors instead of simply dumping a solution.
- Ask before making major design decisions or destructive changes.

### 4. Combat System Priorities

The combat system is one of the most important parts of the game.

Its core concept:

- Attacks are prepared while the player holds a directional input.
- Releasing the input triggers the attack.
- Holding a direction is intended to establish a defensive guard.
- The player should be able to change direction before releasing, allowing feints.
- Attack and guard directions must correspond correctly to the player's perspective and input directions.

Do not casually change the directional mapping. Verify it carefully.

### 5. Animation Priorities

Continue working on:

1. Idle animation.
2. Walk and Run animations.
3. Guard animations.
4. BalanceLoss, BalanceRecover and StandRecover integration.
5. Correct transitions between combat, movement and recovery states.

The recovery animations are already recognized by Godot. The other existing animations still need validation.

### 6. Important Design Goals

- First-person medieval sword combat.
- Mobile/iPad landscape as the primary target.
- PC controls for development.
- Procedural and low-poly visuals during early development.
- Responsive directional combat.
- Natural sword and arm movement.
- No unnecessary lobby or menu systems at this stage.

### 7. Git Workflow

- Use `main` as the primary development branch.
- Pull before starting collaborative work.
- Commit meaningful changes.
- Avoid force-pushing.
- Do not overwrite another developer's work.
- Keep the repository in a runnable state whenever possible.

---

## Project Goal

Create a responsive first-person medieval duel game in which sword fighting feels deliberate, directional and skill-based.

The priority is to build a solid combat and animation foundation before expanding the game with additional content.
