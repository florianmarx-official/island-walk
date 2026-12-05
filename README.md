# IslandWalk

First-person tropical island explorer (Godot 4.7) for desktop preview and Android export.

## Quick start

1. Install **Godot 4.7+** (Standard).
2. Open folder `godot/` in Godot.
3. Press **F5**.

### Island mesh (Blender)

Geometry is authored in Blender and exported as glTF:

```powershell
& "C:\Program Files\Blender Foundation\Blender 3.0\blender.exe" --background --python blender\create_island.py
```

See `blender/README.md`. Output: `godot/assets/models/island.glb`.

## Controls

| Input | Action |
|-------|--------|
| **WASD** / arrows | Walk |
| **Shift** | Sprint |
| **Right mouse** drag | Look |
| Green stick (bottom-left) | Touch / mouse walk |
| Right half of screen drag | Look |
| HUD bottom-right | Tap = minimap on/off |

You spawn on **Nordstrand** (sand beach). Walk inland for grass, west for higher ground.

## What you should see

- Turquoise water around a tropical island
- **Wide sand beach** (especially north)
- Grass interior, gentle hills (no knife-edge cliffs)
- Palms along the coast
- HUD: compass, distance, zone, time

## Tests

```powershell
godot --path godot --headless -s res://tests/run_tests.gd
```

On play, console should print:

```
[IslandWalk] SELF-CHECK PASSED
```

## Android

1. Godot → Manage Export Templates  
2. Project → Export → Android (`com.islandwalk.app`, arm64, **Landscape**)  
3. Export APK to `export/`

## Project layout

```
godot/           game
assets/imagine/  concept / promo stills
docs/            design + implementation plan
```

## Design goals

Pure explorer (no survival yet), first-person, tropical only, Godot 4, Imagine offline art.


---
## Hinweis zum GitHub-Backup (2026-12-05)

Privates Backup der Quelltexte von Florian Marx. Quelle: PC: C:\Users\flori\AndroidStudioProjects\IslandWalk.

Nicht enthalten (Secrets/Binärdateien): große Modelle/Texturen und Binärdateien weggelassen.
Die Werte wurden entfernt oder durch `REDACTED` ersetzt; bitte vor dem Einsatz aus der lokalen Konfiguration ergänzen (siehe `.env.example`/`config.example`, falls vorhanden).
