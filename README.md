# Five Nights at Tux

A 3D, PS1-inspired survival-horror fan game starring GNU/Linux and Unix mascots. Built with Godot 4 and GDScript.

## Current status

**Prototype 0.1 — First-person office**

The initial prototype includes:
- A low-resolution 3D security office built from primitive geometry.
- First-person WASD movement and mouse look.
- A toggleable flashlight.
- An interactable CRT security monitor with three selectable camera feeds.
- A retro low-resolution viewport.

This is an early playable foundation. Character AI, night progression, doors, power management, sound design, and original character models are not implemented yet.

## Requirements

- Godot Engine 4.3 or newer.
- No external assets or plugins are required for the prototype.

## Run

1. Download or clone this repository.
2. Open Godot Project Manager.
3. Import the folder containing `project.godot`.
4. Open the project and press **F6** or **F5**.

## Controls

| Key | Action |
|---|---|
| W A S D | Move |
| Mouse | Look around |
| E | Use / lower the security monitor |
| F | Toggle flashlight |
| 1 / 2 / 3 | Select camera feed while the monitor is open |
| Esc | Pause / resume |

Click the game window to capture the mouse again if needed.

## Style

The project uses Godot's Compatibility renderer and a 640×360 internal viewport as a starting point for a retro low-resolution look. Original models, textures, sound, and visual effects will be added as development continues.

## License

See [LICENSE](LICENSE) for the project's license.
