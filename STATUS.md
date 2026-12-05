# IslandWalk — Status (auto-verified)

**Last full rebuild:** 2026-07-24 (overnight pass)  
**Branch:** `feature/islandwalk-core`  
**Engine:** Godot 4.7.1

## Self-check results (must stay green)

```
ALL TESTS PASSED
[IslandWalk] SELF-CHECK PASSED
height samples: nordstrand≈0.45  inland≈1.18  ocean=-2.5  west≈1.04
terrain cells: sand≈9464  grass≈2225  sea≈13592
palms=60
spawn on Nordstrand sand beach
```

## What you get

| Feature | Status |
|---------|--------|
| First-person walk | OK (WASD + stick) |
| Tropical island | OK |
| **Wide sand beach** (Nordstrand) | OK — spawn height ~0.45 m |
| Grass interior | OK |
| Gentle hills (no knife cliffs) | OK — slope limited + smoothed |
| Continuous mesh (no holes) | OK — full grid |
| Sand/grass/rock textures | OK — ImageTexture + mipmaps + StandardMaterial triplanar |
| Water + sky + lighting | OK |
| Palms | OK |
| HUD + minimap | OK |
| Zones + POIs | OK |
| Unit tests | OK |

## How to play when you're back

1. Open Godot → import/open `godot/`
2. **F5**
3. You should stand on **sand**, face the water (look around), walk inland to **grass**

Controls: **WASD**, **Shift** sprint, **right mouse** look, or green stick bottom-left.

## Intentionally deferred (as designed)

- Third-person camera  
- Survival  
- Other biomes  
- Android APK (needs your SDK once; docs in README)

## If something looks wrong

Check Godot **Output** for `SELF-CHECK FAILED` or red script errors.  
Re-run: `godot --path godot --headless --quit-after 6`
