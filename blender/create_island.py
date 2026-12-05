"""
IslandWalk — Blender island generator (Blender 3.0+).

Usage:
  blender --background --python create_island.py

Exports:
  ../godot/assets/models/island.glb
"""

import math
import os
import sys

import bpy
from mathutils import Vector, noise

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(SCRIPT_DIR)
OUT_GLB = os.path.join(ROOT, "godot", "assets", "models", "island.glb")
OUT_FBX = os.path.join(ROOT, "IslandWalkUE", "Content", "SourceArt", "island.fbx")
TEX_DIR = os.path.join(ROOT, "godot", "assets", "textures")


# ---------------------------------------------------------------------------
# Reset scene
# ---------------------------------------------------------------------------
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in bpy.data.meshes:
        bpy.data.meshes.remove(block)
    for block in bpy.data.materials:
        bpy.data.materials.remove(block)


clear_scene()


# ---------------------------------------------------------------------------
# Height function — tropical island with beach ring
# ---------------------------------------------------------------------------
def island_height(x: float, y: float) -> float:
    # Blender XY plane, Z up. Godot uses Y up — glTF export converts.
    rx = x / 42.0
    ry = y / 36.0
    dist = math.sqrt(rx * rx + ry * ry)

    if dist > 1.2:
        return -2.5
    if dist > 1.0:
        t = (dist - 1.0) / 0.2
        return (1.0 - t) * 0.1 + t * (-2.5)

    # Noise (Blender noise)
    n = noise.noise(Vector((x * 0.04, y * 0.04, 0.0)))
    d = noise.noise(Vector((x * 0.12, y * 0.12, 2.0))) * 0.35

    # Beach band (outer)
    beach_w = _smoothstep(0.42, 0.78, dist)
    beach_h = 0.45 + n * 0.06

    # Strong north beach
    if y > 12.0 and abs(x) < 20.0:
        ns = _smoothstep(12.0, 18.0, y)
        beach_w = max(beach_w, ns)
        beach_h = beach_h * (1.0 - ns) + (0.42 + n * 0.03) * ns

    inland = 1.0 - beach_w
    interior = 1.2 + n * 1.0 + d
    hills = max(n, 0.0) * 2.2 * inland * inland

    # West ridge
    ridge = 0.0
    if x < -6.0 and inland > 0.3:
        ridge = _smoothstep(-6.0, -22.0, -x) * inland * (3.5 + n * 1.0)

    land = interior * inland + beach_h * beach_w + hills + ridge

    # Shore falloff
    if dist > 0.9:
        land = land * (1.0 - _smoothstep(0.9, 1.0, dist)) + 0.12 * _smoothstep(0.9, 1.0, dist)

    return max(land, 0.05) if dist < 1.0 else land


def _smoothstep(a, b, x):
    if b == a:
        return 0.0
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)


# ---------------------------------------------------------------------------
# Materials
# ---------------------------------------------------------------------------
def load_image(name: str):
    path = os.path.join(TEX_DIR, name)
    if not os.path.isfile(path):
        print("WARN missing texture:", path)
        return None
    img = bpy.data.images.load(path)
    img.colorspace_settings.name = "sRGB"
    return img


def make_pbr(name: str, image_name: str, rough: float = 0.85):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nodes = nt.nodes
    links = nt.links
    nodes.clear()

    out = nodes.new("ShaderNodeOutputMaterial")
    out.location = (400, 0)
    bsdf = nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.location = (100, 0)
    links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    img = load_image(image_name)
    if img:
        tex = nodes.new("ShaderNodeTexImage")
        tex.image = img
        tex.location = (-300, 0)
        # Triplanar-ish: use generated coords scaled
        tc = nodes.new("ShaderNodeTexCoord")
        tc.location = (-700, 0)
        mapn = nodes.new("ShaderNodeMapping")
        mapn.location = (-500, 0)
        mapn.inputs["Scale"].default_value = (0.08, 0.08, 0.08)
        links.new(tc.outputs["Generated"], mapn.inputs["Vector"])
        links.new(mapn.outputs["Vector"], tex.inputs["Vector"])
        links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    else:
        # fallback colors
        colors = {
            "Sand": (0.86, 0.78, 0.55, 1),
            "Grass": (0.25, 0.5, 0.22, 1),
            "Rock": (0.45, 0.43, 0.4, 1),
            "Water": (0.1, 0.4, 0.5, 1),
        }
        bsdf.inputs["Base Color"].default_value = colors.get(name, (0.5, 0.5, 0.5, 1))

    # Principled roughness input name differs slightly by version
    if "Roughness" in bsdf.inputs:
        bsdf.inputs["Roughness"].default_value = rough
    return mat


mat_sand = make_pbr("Sand", "sand.jpg", 0.92)
mat_grass = make_pbr("Grass", "grass.jpg", 0.88)
mat_rock = make_pbr("Rock", "rock.jpg", 0.75)
mat_water = make_pbr("Water", "sand.jpg", 0.05)
# tint water
if mat_water.use_nodes:
    bsdf = next(n for n in mat_water.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (0.12, 0.45, 0.55, 1.0)
    if "Transmission" in bsdf.inputs:
        bsdf.inputs["Transmission"].default_value = 0.6
    if "Alpha" in bsdf.inputs:
        bsdf.inputs["Alpha"].default_value = 0.85
    mat_water.blend_method = "BLEND"


# ---------------------------------------------------------------------------
# Terrain grid mesh
# ---------------------------------------------------------------------------
RES = 160
SIZE = 100.0  # meters across
half = SIZE * 0.5


def build_terrain():
    verts = []
    for j in range(RES):
        for i in range(RES):
            x = -half + (i / (RES - 1)) * SIZE
            y = -half + (j / (RES - 1)) * SIZE
            z = island_height(x, y)
            verts.append((x, y, z))

    faces = []
    for j in range(RES - 1):
        for i in range(RES - 1):
            i0 = j * RES + i
            i1 = i0 + 1
            i2 = i0 + RES
            i3 = i2 + 1
            # CCW for normals up (+Z in Blender)
            faces.append((i0, i1, i3, i2))

    mesh = bpy.data.meshes.new("IslandTerrain")
    mesh.from_pydata(verts, [], faces)
    mesh.update()

    obj = bpy.data.objects.new("IslandTerrain", mesh)
    scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)

    # Shade smooth
    bpy.ops.object.shade_smooth()
    # Recalculate normals
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")

    # Vertex paint groups by height for material assign via geometry nodes? Simpler: 3 objects
    # Split by height into sand/grass/rock using separate meshes
    return obj


def build_layered_terrain():
    """Three meshes: sand (beach), grass (inland), rock (high/steep)."""
    layers = {
        "sand": {"faces": [], "mat": mat_sand},
        "grass": {"faces": [], "mat": mat_grass},
        "rock": {"faces": [], "mat": mat_rock},
        "sea": {"faces": [], "mat": mat_rock},
    }
    verts = []
    for j in range(RES):
        for i in range(RES):
            x = -half + (i / (RES - 1)) * SIZE
            y = -half + (j / (RES - 1)) * SIZE
            z = island_height(x, y)
            verts.append((x, y, z))

    def avg_z(i0, i1, i2, i3):
        return (verts[i0][2] + verts[i1][2] + verts[i2][2] + verts[i3][2]) * 0.25

    for j in range(RES - 1):
        for i in range(RES - 1):
            i0 = j * RES + i
            i1 = i0 + 1
            i2 = i0 + RES
            i3 = i2 + 1
            h = avg_z(i0, i1, i2, i3)
            face = (i0, i1, i3, i2)
            if h < 0.08:
                layers["sea"]["faces"].append(face)
            elif h < 1.05:
                layers["sand"]["faces"].append(face)
            elif h > 3.0:
                layers["rock"]["faces"].append(face)
            else:
                layers["grass"]["faces"].append(face)

    root = bpy.data.objects.new("Island", None)
    scene.collection.objects.link(root)

    for name, data in layers.items():
        if not data["faces"]:
            continue
        mesh = bpy.data.meshes.new("Terrain_" + name)
        mesh.from_pydata(verts, [], data["faces"])
        mesh.update()
        obj = bpy.data.objects.new("Terrain_" + name, mesh)
        scene.collection.objects.link(obj)
        obj.parent = root
        if data["mat"]:
            if obj.data.materials:
                obj.data.materials[0] = data["mat"]
            else:
                obj.data.materials.append(data["mat"])
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.shade_smooth()
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.object.mode_set(mode="OBJECT")
        obj.select_set(False)
        print("Layer", name, "faces", len(data["faces"]))

    return root


# ---------------------------------------------------------------------------
# Water plane
# ---------------------------------------------------------------------------
def build_water():
    bpy.ops.mesh.primitive_plane_add(size=280, location=(0, 0, 0.05))
    water = bpy.context.active_object
    water.name = "Ocean"
    water.data.materials.append(mat_water)
    # Subdivide lightly
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.subdivide(number_cuts=8)
    bpy.ops.object.mode_set(mode="OBJECT")
    return water


# ---------------------------------------------------------------------------
# Simple palm instances (low poly markers — replace later with assets)
# ---------------------------------------------------------------------------
def build_palms(count=24):
    trunk_mat = make_pbr("Bark", "bark.jpg", 0.9)
    leaf_mat = make_pbr("Leaf", "leaf.jpg", 0.65)
    parent = bpy.data.objects.new("Palms", None)
    scene.collection.objects.link(parent)

    import random
    rng = random.Random(11)
    made = 0
    for i in range(count * 3):
        if made >= count:
            break
        ang = rng.random() * math.tau
        rad = 26.0 + rng.random() * 10.0
        x = math.cos(ang) * rad
        y = math.sin(ang) * rad
        z = island_height(x, y)
        if z < 0.3 or z > 1.3:
            continue

        # Trunk
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.15, depth=5.0, location=(x, y, z + 2.5), vertices=10
        )
        trunk = bpy.context.active_object
        trunk.name = "PalmTrunk_%d" % made
        trunk.data.materials.append(trunk_mat)
        trunk.parent = parent

        # Crown
        bpy.ops.mesh.primitive_uv_sphere_add(radius=1.4, location=(x, y, z + 5.2), segments=12, ring_count=8)
        crown = bpy.context.active_object
        crown.name = "PalmCrown_%d" % made
        crown.scale = (1.6, 1.6, 0.55)
        crown.data.materials.append(leaf_mat)
        crown.parent = parent
        made += 1
    print("Palms:", made)
    return parent


# ---------------------------------------------------------------------------
# Build + export
# ---------------------------------------------------------------------------
print("Building island layers...")
island = build_layered_terrain()
water = build_water()
palms = build_palms(28)

# Select exportables
bpy.ops.object.select_all(action="DESELECT")
for obj in scene.collection.all_objects:
    if obj.type in {"MESH", "EMPTY"}:
        obj.select_set(True)

os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)

# Export glTF 2.0 binary
# Blender 3.0 export_scene.gltf
bpy.ops.export_scene.gltf(
    filepath=OUT_GLB,
    export_format="GLB",
    use_selection=False,
    export_apply=True,
    export_texcoords=True,
    export_normals=True,
    export_materials="EXPORT",
    export_image_format="AUTO",
)

print("Exported:", OUT_GLB)

# FBX for Unreal Engine
os.makedirs(os.path.dirname(OUT_FBX), exist_ok=True)
bpy.ops.export_scene.fbx(
    filepath=OUT_FBX,
    use_selection=False,
    apply_scale_options="FBX_SCALE_ALL",
    axis_forward="-Z",
    axis_up="Y",
    bake_space_transform=True,
    object_types={"MESH", "EMPTY"},
    use_mesh_modifiers=True,
    mesh_smooth_type="FACE",
    embed_textures=True,
    path_mode="COPY",
)
print("Exported:", OUT_FBX)
print("Done.")

