# IslandWalk — Design Spec

**Date:** 2026-07-24  
**Status:** Approved for planning  
**Platform:** Android (Godot 4 export)  
**Project root:** `C:\Users\flori\AndroidStudioProjects\IslandWalk`

## 1. Product summary

IslandWalk is a **first-person tropical island walking simulator** for Android. The player explores a single hyperrealistic-looking CGI island with free movement, a bottom-right explorer HUD, and an expandable minimap. There is no combat, survival pressure, or required quests in the core product.

### Goals (v1)

- Freely walk a tropical 3D island in first person.
- Hyperrealistic *mobile cinematic* look (PBR, sky, ocean, lighting) — not desktop path-traced AAA.
- Touch controls: virtual joystick (move) + right-side swipe (look), landscape only.
- HUD bottom-right: compass, session distance, zone name, island clock; minimap expands on tap.
- Content layers: landscape → viewpoints → POIs/collectible traces.
- Visual identity and promo media produced with **Imagine** (offline assets, not runtime AI).

### Explicit non-goals (v1)

- Third-person camera (planned only after first-person is complete).
- Survival systems (hunger, day-threat, crafting) — optional only after explorer is complete.
- Alternate biomes (Mediterranean, volcanic, northern) — optional later.
- Online multiplayer, accounts, stores, inventory UI, underwater gameplay.

### Deferred roadmap (after core explorer)

| Later | Description |
|-------|-------------|
| Camera C | Switchable first/third person once FP is solid |
| Survival C | Survival/adventure layer on same island systems |
| Biomes | Optional other island looks |

## 2. Approach

**Chosen:** Godot 4 first-person world + Imagine asset pipeline + staged content.

Rejected:

- 360° panorama walker — photoreal fast, but not free walking; poor survival path.
- Parallel mega-scope — delays a playable build.

## 3. Architecture

```
Android device
└── Godot 4 runtime
    ├── World scene
    │   ├── Terrain, vegetation, ocean, sky, lighting
    │   ├── Player (CharacterBody3D + Camera3D, first person)
    │   ├── Zone volumes (Area3D)
    │   └── POI / viewpoint markers (Area3D)
    ├── UI CanvasLayer
    │   ├── Virtual joystick (bottom-left)
    │   ├── Look capture (right half; HUD excluded)
    │   └── Explorer HUD + expandable minimap (bottom-right)
    └── Game state
        ├── Session distance
        ├── Current zone id/name
        ├── Island simulation clock
        └── Discovery progress (viewpoints / POIs)
```

### Modules

| Module | Responsibility |
|--------|----------------|
| `PlayerController` | Touch move/look, first-person camera limits, CharacterBody3D motion |
| `IslandWorld` | Terrain, materials, ocean, environment, spawn |
| `ZoneSystem` | Enter/exit zones → HUD zone label |
| `POISystem` | Viewpoints + collectible traces; one-shot discovery |
| `HUD` | Compass, meters, zone, time; tap toggles minimap |
| `ProgressStore` | Optional `user://progress.cfg` for discoveries |
| `ImagineAssetPipeline` | Offline generation of concepts, textures/sky refs, promo video |

## 4. Player experience & controls

- **Orientation:** Landscape locked.
- **Start:** Optional short splash with Imagine key art, then direct drop into the world.
- **Move:** Virtual joystick, bottom-left.
- **Look:** Drag/swipe on right half of screen (yaw free; pitch clamped; no camera roll).
- **HUD priority:** Touches on the HUD consume UI events and do not rotate the camera.
- **Sprint:** Optional later (outer stick ring or secondary control); not required for landscape layer.

### HUD specification

**Collapsed (default)**

- Compass: cardinal + degrees from camera yaw.
- Session walk distance in meters (increases only while moving on ground).
- Current zone display name.
- Island clock time (simulated day cycle, not device wall-clock forced).

**Expanded (tap HUD panel)**

- All collapsed fields plus minimap: island silhouette, player position, discovered POI/viewpoint markers.
- Second tap (or equivalent) collapses again.

**Style:** Semi-transparent dark glass, thin light border, calm readable type — cinematic, not arcade chrome. No baked text inside image assets (labels set in code/theme for localization readiness).

**Discovery feedback (layers 2–3):** Short non-blocking toast; no quest log in v1.

## 5. World & content

### Setting

One contiguous **tropical paradise** island: sand beaches, palm/vegetation zones, interior jungle, rocky lookouts, surrounding ocean. Soft boundary at deep water / map edge (push-back or invisible wall). No underwater gameplay in v1.

### Example zones

- Nordstrand  
- Südlagune  
- Palmenhain  
- Felsgrat  
- Innenland-Dschungel  

Zones are volumes that set `current_zone` for the HUD.

### Content layers

| Layer | Content | Done when |
|-------|---------|-----------|
| **1 Landscape** | Terrain, materials, ocean, sky, light, paths, zones, FP controls, HUD+minimap | Player can walk and navigate with full HUD |
| **2 Viewpoints** | 3–5 scenic points | One-shot discover toast; optional minimap marks |
| **3 POIs / traces** | Many light finds (shells, markers, hidden corners) | Internal counter; marks after discovery |

Layers share the same world and systems; 2 and 3 are content + small scripts on the layer-1 foundation.

## 6. Visual fidelity & Imagine pipeline

**Target look:** Mobile cinematic PBR — strong lighting, ocean shader, detailed ground/veg textures, atmospheric sky/fog. Honest mobile performance envelope (mid-range Android; 60 fps ideal, 30 fps acceptable under load).

**Imagine (offline only)**

1. Island key art / look anchor (tropical, hyperreal CGI).  
2. Sky and material references (sand, foliage, water mood).  
3. Promo stills and short walk clips via image→video for docs/store.  
4. Import chosen results into Godot (`assets/imagine/…`); do not call AI at runtime.

Style consistency: generate a base look image first; derive variants with edit/video from that base where possible.

## 7. Data flow

```
Touch → PlayerController → CharacterBody3D position/rotation
                ↓
        ZoneSystem → HUD zone name
        DistanceTracker → HUD meters
        Compass (camera yaw) → HUD heading
        IslandClock → HUD time
        POISystem overlaps → ProgressStore + toast + minimap
                ↓
              HUD / Minimap
```

## 8. Error handling & edge cases

| Case | Behavior |
|------|----------|
| Map edge / deep water | Soft constraint; no fall-through or crash |
| Joystick finger lost | Input zeros; player stops |
| Re-enter discovered POI | No re-count; no toast spam |
| Corrupt progress file | Load defaults; continue playable |
| Low-end device | Quality preset (shadows/vegetation density) |

## 9. Persistence

- Session distance: resets each app launch (not persisted).  
- Discoveries: persisted in `user://progress.cfg` keyed by POI/viewpoint ids (created when layer 2+ ships).  
- No accounts, cloud, or analytics required for v1.

## 10. Testing / acceptance

1. Landscape: joystick + look work; HUD does not steal look when not touched.  
2. Compass tracks yaw; distance increases only when walking; zones update at boundaries.  
3. Minimap toggles on HUD tap; player marker follows.  
4. Layers 2–3: one-shot discovery.  
5. Android export launches on device/emulator; ≥30 fps in default view.  
6. Imagine key art + 1–2 promo clips present in repo/docs.

### Layer-1 ship definition

Playable Godot project, tropical walkable island, FP touch controls, explorer HUD + minimap, zones, Imagine look references, README with build/export steps.

## 11. Project layout (planned)

```
IslandWalk/
  docs/superpowers/specs/     # this design + later plans
  godot/                      # Godot 4 project (project.godot, scenes, scripts)
  assets/imagine/             # generated stills/videos and imported textures
  README.md
```

Exact Godot folder names may be refined in the implementation plan; the separation of **docs**, **godot game**, and **imagine assets** is required.

## 12. Risks

| Risk | Mitigation |
|------|------------|
| “Hyperreal” expectations vs mobile GPU | Define cinematic-PBR target; quality presets; focus light/sky/water |
| Scope creep (survival, biomes, 3rd person) | Hard defer list; layer gates |
| Touch + HUD conflicts | Hit-test order; exclusive HUD rect |
| Godot Android export setup on Windows | Document export templates; verify early smoke build |

## 13. Open decisions resolved in brainstorming

- Core loop: pure explorer first; survival later.  
- Camera: first person first; switchable later.  
- Biome v1: tropical only.  
- Engine: Godot 4.  
- Controls: classic mobile FPS layout.  
- Orientation: landscape.  
- HUD: explorer defaults + expandable minimap.  
- Content: layers 1→2→3 all in product ambition, staged delivery.
