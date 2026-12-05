# Blender pipeline — IslandWalk

Die Insel-Geometrie kommt aus **Blender**, nicht mehr aus Godot-Würfeln/Heightmap-Hacks.

## Voraussetzungen

- Blender 3.0+ (installiert: `C:\Program Files\Blender Foundation\Blender 3.0\`)
- Texturen in `godot/assets/textures/` (`sand.jpg`, `grass.jpg`, `rock.jpg`, `bark.jpg`, `leaf.jpg`)

## Insel neu erzeugen

```powershell
cd C:\Users\flori\AndroidStudioProjects\IslandWalk
& "C:\Program Files\Blender Foundation\Blender 3.0\blender.exe" --background --python blender\create_island.py
```

Ergebnis: `godot/assets/models/island.glb`

Danach Godot öffnen und **F5**.

## In Blender selbst bearbeiten

1. Blender GUI starten  
2. `File → Import → glTF` → `godot/assets/models/island.glb`  
   **oder** das Skript anpassen und neu exportieren  
3. Sculpt / Texturen / bessere Palmen  
4. Export: **glTF 2.0 (.glb)** nach `godot/assets/models/island.glb`

## Godot

`island_builder.gd` lädt automatisch:

`res://assets/models/island.glb`

Laufen nutzt `height_at()` (gleiche Formel wie im Blender-Skript, Koordinaten-Mapping Blender→Godot).

## Nächste Qualitätsstufen (in Blender)

1. Multires / Sculpt für Felsen und Klippen  
2. Bessere UV + baked AO  
3. Richtige Palm-Assets (z. B. Poly Haven / eigenen Model)  
4. HDRI-Himmel (separat in Godot)
