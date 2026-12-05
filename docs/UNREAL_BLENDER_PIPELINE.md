# IslandWalk — Unreal Engine 5 + Blender

Ziel: **hyperrealistische** First-Person-Insel.  
Godot bleibt als früher Prototyp; die **Hauptlinie** ist Unreal 5.1 + Blender.

## Warum dieser Stack

| Tool | Rolle |
|------|--------|
| **Epic Games Launcher** | Unreal Engine 5.1, Fab/Quixel, Updates |
| **Unreal Engine 5.1** | Spiel: First Person, Landscape, Water, Lumen, Nanite, HUD |
| **Blender** | Eigene Meshes (Felsen, Props, ggf. Insel-Highpoly → Lowpoly) |
| **Fab / Quixel Megascans** | Photorealistische Scan-Assets (Felsen, Vegetation, Sand) |

Godot-Prozedural-Meshes können das optisch nicht zuverlässig liefern.

## Installiert bei dir

- Epic Games Launcher: `C:\Program Files (x86)\Epic Games\Launcher\...`
- Unreal Engine **5.1**: `C:\Program Files\Epic Games\UE_5.1\`
- Blender **3.0**: `C:\Program Files\Blender Foundation\Blender 3.0\`

## Projekt

```
C:\Users\flori\AndroidStudioProjects\IslandWalkUE\
  IslandWalkUE.uproject
  Config\
  Content\          # Maps, Meshes, Materials, Textures
```

Godot-Prototype (Referenz): `...\IslandWalk\`

## Empfohlener Aufbau in Unreal

### 1. Projekt öffnen / anlegen

**Option A — vorhanden:** Doppelklick `IslandWalkUE.uproject`  
(oder Epic Launcher → Unreal 5.1 → Project öffnen)

**Option B — sauberer First-Person-Start (empfohlen beim ersten Mal):**

1. Epic Games Launcher → **Unreal Engine** → **Launch** (5.1)  
2. **Games → First Person** (Blueprint)  
3. Projektname: `IslandWalkUE`  
4. Speicherort: `AndroidStudioProjects`  
   (wenn der Skeleton stört: alten Ordner umbenennen und neu anlegen)

### 2. Welt

1. **Landscape** anlegen (große tropische Form)  
2. **Water** Plugin (schon im `.uproject` aktiviert) — Ozean  
3. Landscape-Material: Sand / Gras / Fels-Layer (Megascans)  
4. **Lumen** + Virtual Shadow Maps (Renderer Defaults gesetzt)

### 3. Spieler

- First-Person Character (Template)  
- Touch-Steuerung später für Android (oder Desktop zuerst fertig)  
- HUD Widget unten rechts: Kompass, Distanz, Zone, Zeit, Minimap

### 4. Blender → Unreal

| Export aus Blender | Import Unreal |
|--------------------|---------------|
| **FBX** (empfohlen für UE) | Content Browser → Import |
| glTF 2.0 | möglich, FBX oft robuster in UE5.1 |

Workflow:

1. In Blender modellieren (Felsen, Props, Custom-Mesh)  
2. Scale: 1 Blender Unit = 1 Meter  
3. Apply Transform (Ctrl+A)  
4. Export FBX: *Apply Scalings = FBX Units Scale*, Forward `-Z`, Up `Y`  
5. Unreal: Import in `Content/Meshes/`  
6. Collision: *Auto Generate* oder einfache Capsule/Box

Insel-**Gesamtform** besser als **Landscape in Unreal** (nicht alles als ein Riesen-Mesh aus Blender).

### 5. Realismus-Quellen (Epic)

Im Launcher / Editor:

- **Fab** / **Quixel Bridge** (Megascans)  
- Sand, Felsen, Palmen, Cliffs  
- Nanite wo sinnvoll (statische High-Poly-Meshes)

### 6. Android (später)

UE5 Android:  
Epic → Project Settings → Platforms → Android  
SDK/NDK, Packaging — **erst Desktop-Prototype fertig**, dann Mobile.

## Blender-Insel-Skript (optional)

Im Godot-Repo liegt noch:

```
IslandWalk\blender\create_island.py
```

Erzeugt `island.glb` für Godot.  
Für Unreal: Skript auf **FBX-Export** erweitern oder Landscape in UE nutzen und nur **Props** aus Blender.

## Rollen-Trennung (klar)

| Arbeit | Wo |
|--------|-----|
| Laufen, Kamera, HUD, Gameplay | **Unreal** |
| Terrain / Ocean / Beleuchtung | **Unreal** |
| Custom Props, Unique Rocks | **Blender → FBX → Unreal** |
| Photogrammetrie-Look Materials | **Megascans / Fab** |

## Erste Session (Checkliste)

- [ ] Epic Launcher starten, in UE 5.1 eingeloggt  
- [ ] First-Person-Projekt `IslandWalkUE` öffnen/erzeugen  
- [ ] Landscape + Water anlegen  
- [ ] Ein Megascans-Felsen + Sand-Material testen  
- [ ] FP-Charakter auf Landscape spawnen, laufen  
- [ ] Blender: ein Prop exportieren und in UE importieren  

## Godot?

Nicht löschen — Referenz für HUD-Logik und Design-Spec:

`IslandWalk\docs\superpowers\specs\2026-07-24-islandwalk-design.md`
