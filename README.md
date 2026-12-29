# Five Nights at Tux

A 3D, PS1-inspired survival-horror fan game starring GNU/Linux and Unix mascots. Built with Godot 4 and GDScript.

## Current status

**Prototype 0.3 — First playable night**

Included:
- Low-resolution 3D security office built from procedural geometry.
- First-person WASD movement and mouse look.
- Toggleable flashlight and interactive CRT monitor.
- Three selectable prototype camera feeds.
- Original low-poly 3D models for Tux, GNU, BSD Beastie, and Glenda.
- Title screen with a playable Night 1 start/restart flow.\n- Mascots patrol a route toward the office, turn as they move, and use procedural walking cycles.\n- Separate left and right security doors; close the correct door before a mascot reaches it.\n- Limited power that drains over time and faster when doors or the flashlight are active.\n- A six-minute Night 1 survival loop with win and game-over screens.
- Godot Compatibility renderer and 640×360 internal viewport.

The mascots now move along simple scripted patrol routes toward the office doors. This is an early gameplay prototype: camera feeds are still text-based, routes are not full navigation/pathfinding, and sound design and jumpscare presentation remain future work.

## Play from source

1. Install Godot 4.4.1 or newer.
2. Clone or download this repository.
3. Import the folder containing `project.godot` in Godot Project Manager.
4. Open the project and press **F6** or **F5**.

No external asset packs or plugins are required.

## Download a build

GitHub Actions automatically exports Windows and Linux builds on pushes to `main`. Open the repository's **Actions** tab and download the latest `Five-Nights-at-Tux-builds` artifact.

Tagged versions (for example, `v0.2.0`) publish downloadable release packages automatically.

### Linux

1. Download `Five-Nights-at-Tux-linux-x86_64.tar.gz`.
2. Extract it.
3. Open a terminal in the extracted folder.
4. Run `./install.sh`.

The installer is per-user: it installs into `~/.local/share` and adds an application-menu entry. It does not require root or administrator privileges. Run `./uninstall.sh` from the extracted package to remove it.

### Windows

1. Download `Five-Nights-at-Tux-windows-x86_64.zip` and extract it.
2. Run `install.ps1` from PowerShell (the package README has the exact command).
3. Launch **Five Nights at Tux** from the Start Menu.

The installer is per-user and writes to `%LOCALAPPDATA%`; it does not require administrator privileges. You can also run `FiveNightsAtTux.exe` directly as a portable game. Use `uninstall.ps1` to remove the installed copy.

## Controls

| Key | Action |
|---|---|
| W A S D | Move |
| Mouse | Look around |
| E | Use / lower the security monitor |\n| Q | Toggle the left security door |\n| R | Toggle the right security door |
| F | Toggle flashlight |
| 1 / 2 / 3 | Select camera feed while the monitor is open |
| Esc | Pause / resume |

Click the game window to capture the mouse again if needed.

## Visual style

The project uses Godot's Compatibility renderer and a 640×360 internal viewport for a retro low-resolution look. Character meshes are original procedural low-poly interpretations; additional textures, models, lighting effects, environments, and audio will be developed over time.

## License

See [LICENSE](LICENSE) for the project's license.
