"""Build the TankSim B1 Molly base kit in Blender and export GLB.

Run:
  blender.exe -b --factory-startup -P tools/blender/build_molly_base.py

Outputs:
  assets/molly/molly_base.glb
  assets/molly/molly_base_meta.json

Coordinates while authoring (Blender): head -Y, up +Z, side X.
After glTF export (Godot): head +Z, up +Y, side X.
The adult round-tail fish is 1.0 unit nose-to-tail-tip (~6 cm in game).

The script is intentionally deterministic and dependency-free (pure Python +
bpy/bmesh) so the base kit can be regenerated or edited from source control.
"""

import json
import math
import os
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "assets" / "molly"
GLB_PATH = OUT_DIR / "molly_base.glb"
META_PATH = OUT_DIR / "molly_base_meta.json"

# ---------------------------------------------------------------------------
# math helpers
# ---------------------------------------------------------------------------

BODY_Y_HEAD = -0.50
BODY_Y_TAIL = 0.30
BODY_LEN = BODY_Y_TAIL - BODY_Y_HEAD  # 0.80
TAIL_ANCHOR_Y = 0.30

# Profile keys parameterised by t along the body (0 snout .. 1 peduncle).
PROFILE_T = [0.00, 0.05, 0.10, 0.17, 0.25, 0.35, 0.48, 0.62, 0.75, 0.85, 0.92, 0.97, 1.00]
PROFILE_UP = [0.006, 0.038, 0.062, 0.092, 0.118, 0.140, 0.152, 0.155, 0.149, 0.134, 0.112, 0.080, 0.045]
PROFILE_DN = [0.006, 0.034, 0.056, 0.080, 0.102, 0.122, 0.136, 0.140, 0.136, 0.123, 0.104, 0.078, 0.040]
PROFILE_W = [0.005, 0.022, 0.040, 0.060, 0.075, 0.084, 0.089, 0.088, 0.082, 0.073, 0.061, 0.046, 0.030]

# Deform amounts for age shape keys (head enlargement only; body length unchanged).
AGE_AMP = {"age_fry": 0.22, "age_juvenile": 0.10, "age_subadult": 0.04}

# Shape-key names, in export order.
SHAPE_KEYS = ["body_balloon", "body_male", "body_gravid", "age_fry", "age_juvenile", "age_subadult"]


def clamp(x, lo, hi):
    return lo if x < lo else (hi if x > hi else x)


def smoothstep(e0, e1, x):
    if e0 == e1:
        return 0.0 if x < e0 else 1.0
    t = clamp((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def interp(t, xs, ys):
    """Cubic Hermite interpolation through (xs, ys); xs ascending."""
    if t <= xs[0]:
        return ys[0]
    if t >= xs[-1]:
        return ys[-1]
    i = 0
    while i < len(xs) - 2 and t > xs[i + 1]:
        i += 1
    h = xs[i + 1] - xs[i]
    u = (t - xs[i]) / h
    m0 = (ys[i + 1] - ys[i - 1]) / (xs[i + 1] - xs[i - 1]) if i > 0 else (ys[i + 1] - ys[i]) / h
    m1 = (ys[i + 2] - ys[i]) / (xs[i + 2] - xs[i]) if i + 2 < len(xs) else (ys[i + 1] - ys[i]) / h
    h00 = 2 * u**3 - 3 * u**2 + 1
    h10 = u**3 - 2 * u**2 + u
    h01 = -2 * u**3 + 3 * u**2
    h11 = u**3 - u**2
    return h00 * ys[i] + h10 * h * m0 + h01 * ys[i + 1] + h11 * h * m1


def profile_at_y(y):
    t = (y - BODY_Y_HEAD) / BODY_LEN
    return (
        interp(t, PROFILE_T, PROFILE_UP),
        interp(t, PROFILE_T, PROFILE_DN),
        interp(t, PROFILE_T, PROFILE_W),
    )


def to_godot(p):
    """Blender (x, y, z) -> glTF/Godot (x, y=up, z=-forward_y)."""
    return (p[0], p[2], -p[1])


def smooth(a, b, x):
    return smoothstep(a, b, x)


# ---------------------------------------------------------------------------
# body shape deformations (used for Body shape keys and fin/eye anchors)
# ---------------------------------------------------------------------------

def torso_weight(y):
    return smooth(-0.34, -0.15, y) * (1.0 - smooth(0.18, 0.30, y))


def deform_balloon(p):
    x, y, z = p
    yy = y if y <= -0.35 else -0.35 + (y + 0.35) * 0.86
    w = torso_weight(y)
    return (x * (1.0 + 0.14 * w), yy, z * (1.0 + 0.32 * w))


def deform_male(p):
    x, y, z = p
    w = torso_weight(y)
    return (x * (1.0 - 0.07 * w), y, z * (1.0 - 0.06 * w))


def deform_gravid(p):
    x, y, z = p
    w = smooth(-0.27, -0.10, y) * (1.0 - smooth(0.15, 0.28, y))
    zz = z * (1.0 + 0.25 * w) if z < 0.0 else z
    xx = x * (1.0 + 0.05 * w)
    return (xx, y, zz)


def deform_age(p, amp):
    x, y, z = p
    hw = 1.0 - smooth(-0.38, -0.25, y)
    f = 1.0 + amp * hw
    return (x * f, y, z * f)


SHAPE_FUNCS = {
    "body_balloon": deform_balloon,
    "body_male": deform_male,
    "body_gravid": deform_gravid,
    "age_fry": lambda p: deform_age(p, AGE_AMP["age_fry"]),
    "age_juvenile": lambda p: deform_age(p, AGE_AMP["age_juvenile"]),
    "age_subadult": lambda p: deform_age(p, AGE_AMP["age_subadult"]),
}


# ---------------------------------------------------------------------------
# anchors (base Blender positions) and module geometry definitions
# ---------------------------------------------------------------------------

def build_anchors():
    a = {}
    tail = (0.0, TAIL_ANCHOR_Y, 0.0)
    for n in ("FinTailRound", "FinTailVeil", "FinTailLyre", "FinTailButterfly"):
        a[n] = tail

    up, dn, _ = profile_at_y(0.04)
    dorsal = (0.0, 0.04, up - 0.005)
    for n in ("FinDorsalShort", "FinDorsalSail", "FinDorsalVeil"):
        a[n] = dorsal

    up, dn, _ = profile_at_y(0.155)
    a["FinAnalFemale"] = (0.0, 0.155, -dn + 0.004)
    up, dn, _ = profile_at_y(0.14)
    a["FinAnalMaleGonopodium"] = (0.0, 0.14, -dn + 0.004)

    up, dn, w = profile_at_y(0.02)
    a["FinPelvicL"] = (-0.030, 0.02, -dn + 0.005)
    a["FinPelvicR"] = (0.030, 0.02, -dn + 0.005)

    up, dn, w = profile_at_y(-0.18)
    px = w - 0.004
    pz = -0.006
    a["FinPectoralNormalL"] = (-px, -0.18, pz)
    a["FinPectoralNormalR"] = (px, -0.18, pz)
    a["FinPectoralLongfinL"] = (-px, -0.18, pz)
    a["FinPectoralLongfinR"] = (px, -0.18, pz)
    a["FinPectoralButterflyL"] = (-px, -0.18, pz)
    a["FinPectoralButterflyR"] = (px, -0.18, pz)

    up, dn, w = profile_at_y(-0.33)
    ex = w - 0.006
    ez = 0.050
    a["EyeL"] = (-ex, -0.33, ez)
    a["EyeR"] = (ex, -0.33, ez)
    return a


BASE_ANCHORS = build_anchors()


# ---------------------------------------------------------------------------
# Blender scene / materials
# ---------------------------------------------------------------------------

def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0


def make_material(name, color, metallic=0.0, roughness=0.5):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    mat.diffuse_color = (*color, 1.0)
    return mat


def new_root(name="MollyBase"):
    root = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(root)
    root.empty_display_size = 0.05
    return root


def link_object(obj, root):
    bpy.context.scene.collection.objects.link(obj)
    if root is not None:
        obj.parent = root
    return obj


def add_vertex_colors(mesh, colors):
    """colors: list of (r,g,b,a) per vertex. Writes a CORNER FLOAT_COLOR attr."""
    attr = mesh.color_attributes.new(name="Color", type="FLOAT_COLOR", domain="CORNER")
    for poly in mesh.polygons:
        for li in poly.loop_indices:
            vi = mesh.loops[li].vertex_index
            attr.data[li].color = colors[vi]
    mesh.color_attributes.active_color = attr
    return attr


def add_uvs(mesh, uvs):
    uv = mesh.uv_layers.new(name="UVMap")
    for poly in mesh.polygons:
        for li in poly.loop_indices:
            vi = mesh.loops[li].vertex_index
            uv.data[li].uv = uvs[vi]
    return uv


def make_mesh_object(name, verts, faces, colors, uvs, material, root, location=(0, 0, 0)):
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    mesh.materials.append(material)
    for p in mesh.polygons:
        p.use_smooth = True
    if colors is not None:
        add_vertex_colors(mesh, colors)
    if uvs is not None:
        add_uvs(mesh, uvs)
    obj = bpy.data.objects.new(name, mesh)
    obj.location = Vector(location)
    link_object(obj, root)
    return obj


# ---------------------------------------------------------------------------
# body
# ---------------------------------------------------------------------------

def build_body(material, root):
    segs = 16
    rings = 40
    verts = []
    colors = []
    uvs = []
    for i in range(rings):
        t = i / (rings - 1)
        y = BODY_Y_HEAD + BODY_LEN * t
        up, dn, w = profile_at_y(y)
        for j in range(segs):
            th = 2.0 * math.pi * j / segs
            c = math.cos(th)
            s = math.sin(th)
            x = w * (1 if c >= 0 else -1) * abs(c) ** 0.90
            if s >= 0:
                z = up * (abs(s) ** 0.90)
            else:
                z = -dn * (abs(s) ** 0.90)
            verts.append((x, y, z))
            uvs.append((j / segs, t))
            # masks: R belly, G head, B back, A reserved
            belly = smooth(0.08, 0.92, -z / max(dn, 1e-5)) if z < 0 else 0.0
            back = smooth(0.08, 0.92, z / max(up, 1e-5)) if z > 0 else 0.0
            head = 1.0 - smooth(-0.40, -0.25, y)
            colors.append((belly, head, back, 1.0))
    front_center = len(verts)
    verts.append((0.0, BODY_Y_HEAD, 0.0))
    uvs.append((0.5, 0.0))
    colors.append((0.0, 1.0, 0.0, 1.0))
    back_center = len(verts)
    verts.append((0.0, BODY_Y_TAIL, 0.0))
    uvs.append((0.5, 1.0))
    colors.append((0.0, 0.0, 0.0, 1.0))

    faces = []
    for i in range(rings - 1):
        for j in range(segs):
            j2 = (j + 1) % segs
            v0 = i * segs + j
            v1 = i * segs + j2
            v2 = (i + 1) * segs + j2
            v3 = (i + 1) * segs + j
            faces.append((v0, v1, v2, v3))
    for j in range(segs):
        j2 = (j + 1) % segs
        faces.append((front_center, j2, j))
        faces.append((back_center, (rings - 1) * segs + j, (rings - 1) * segs + j2))

    mesh = bpy.data.meshes.new("BodyMesh")
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    # Make normals consistently outward before shape keys / colors / UVs.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    mesh.materials.append(material)
    for p in mesh.polygons:
        p.use_smooth = True
    add_vertex_colors(mesh, colors)
    add_uvs(mesh, uvs)

    obj = bpy.data.objects.new("Body", mesh)
    link_object(obj, root)

    # Shape keys from the final base vertex positions.
    base_coords = [v.co.copy() for v in mesh.vertices]
    obj.shape_key_add(name="Basis", from_mix=False)
    for shape in SHAPE_KEYS:
        kb = obj.shape_key_add(name=shape, from_mix=False)
        fn = SHAPE_FUNCS[shape]
        for i, co in enumerate(base_coords):
            kb.data[i].co = Vector(fn((co.x, co.y, co.z)))
    return obj


# ---------------------------------------------------------------------------
# fin builders
# ---------------------------------------------------------------------------

def tail_profile(kind, v):
    v2 = clamp(v, -1.0, 1.0)
    if kind == "round":
        return max(0.001, (1.0 - v2 * v2) ** 0.5)
    if kind == "lyre":
        notch = 1.0 - 0.92 * math.exp(-((v2 / 0.30) ** 2))
        edge = max(0.0, 1.0 - v2 * v2) ** 0.25
        return max(0.002, notch * edge)
    if kind == "veil":
        notch = 1.0 - 0.10 * math.exp(-((v2 / 0.18) ** 2))
        edge = max(0.0, 1.0 - v2 * v2) ** 0.55
        return max(0.002, notch * edge)
    if kind == "butterfly":
        notch = 1.0 - 0.35 * math.exp(-((v2 / 0.25) ** 2))
        edge = max(0.0, 1.0 - v2 * v2) ** 0.45
        return max(0.002, notch * edge)
    return max(0.001, (1.0 - v2 * v2) ** 0.5)


def pectoral_profile(kind, v):
    v2 = clamp(v, -1.0, 1.0)
    if kind == "butterfly":
        return max(0.002, (1.0 - v2 * v2) ** 0.40)
    return max(0.002, (1.0 - v2 * v2) ** 0.50)


TAIL_SHAPES = {
    # kind: (length, root half-height, tip half-height)
    "round": (0.20, 0.045, 0.125),
    "lyre": (0.36, 0.045, 0.280),
    "veil": (0.46, 0.050, 0.320),
    "butterfly": (0.28, 0.050, 0.270),
}

PECTORAL_SHAPES = {
    # kind: (length, root half-height, tip half-height, shear, droop)
    "normal": (0.080, 0.018, 0.055, 0.25, 0.30),
    "longfin": (0.280, 0.020, 0.140, 0.55, 0.45),
    "butterfly": (0.220, 0.022, 0.170, 0.80, 0.25),
}


def make_vertex_colors_grid(rows, cols):
    colors = []
    uvs = []
    for i in range(rows):
        s = i / (rows - 1)
        for j in range(cols):
            v = -1.0 + 2.0 * j / (cols - 1)
            r = s
            g = 1.0 if (j % 2 == 0) else 0.0
            b = s * s
            colors.append((r, g, b, 1.0))
            uvs.append(((v + 1.0) * 0.5, s))
    return colors, uvs


def make_fan(name, kind, params, root, side=1.0, tail_or_pectoral="tail"):
    L, r_root, r_tip = params[0], params[1], params[2]
    shear = params[3] if tail_or_pectoral == "pectoral" else 0.0
    droop = params[4] if tail_or_pectoral == "pectoral" else 0.0
    rows = 10
    rays = 12 if tail_or_pectoral == "tail" else 8
    cols = 2 * rays + 1
    verts = []
    for i in range(rows):
        s = i / (rows - 1)
        for j in range(cols):
            v = -1.0 + 2.0 * j / (cols - 1)
            if tail_or_pectoral == "tail":
                f = tail_profile(kind, v)
            else:
                f = pectoral_profile(kind, v)
            y = s * L * f
            z = v * (r_root + s * (r_tip - r_root)) - droop * y
            x = side * shear * y
            # subtle camber to make the fin read as a surface, not a flat card
            x += side * 0.006 * math.sin(math.pi * s) * math.sin(math.pi * v)
            verts.append((x, y, z))
    colors, uvs = make_vertex_colors_grid(rows, cols)
    faces = []
    for i in range(rows - 1):
        for j in range(cols - 1):
            v0 = i * cols + j
            v1 = (i + 1) * cols + j
            v2 = (i + 1) * cols + j + 1
            v3 = i * cols + j + 1
            faces.append((v0, v1, v2, v3))
    anchor = BASE_ANCHORS[name]
    return make_mesh_object(name, verts, faces, colors, uvs, MAT_FIN, root, location=anchor)


def loft_profile(kind, t):
    # Dorsal/anal height profile along the base.
    if kind == "short":
        return max(0.0, math.sin(math.pi * t)) ** 0.80
    if kind == "sail":
        return max(0.0, math.sin(math.pi * (t ** 0.88))) ** 0.85
    if kind == "veil":
        return max(0.0, math.sin(math.pi * (t ** 0.90))) ** 0.75
    return max(0.0, math.sin(math.pi * t)) ** 0.80


def make_loft(name, kind, base_len, height, sweep, root, direction=1.0):
    rows = 8
    rays = 7
    cols = 2 * rays + 1
    verts = []
    for i in range(rows):
        s = i / (rows - 1)
        for j in range(cols):
            t = j / (cols - 1)
            h = loft_profile(kind, t)
            y = (-0.5 * base_len + t * base_len) + s * sweep * (0.5 + 0.5 * t)
            z = direction * s * height * h
            x = 0.0
            verts.append((x, y, z))
    colors, uvs = make_vertex_colors_grid(rows, cols)
    faces = []
    for i in range(rows - 1):
        for j in range(cols - 1):
            v0 = i * cols + j
            v1 = (i + 1) * cols + j
            v2 = (i + 1) * cols + j + 1
            v3 = i * cols + j + 1
            faces.append((v0, v1, v2, v3))
    anchor = BASE_ANCHORS[name]
    return make_mesh_object(name, verts, faces, colors, uvs, MAT_FIN, root, location=anchor)


def make_gonopodium(root):
    name = "FinAnalMaleGonopodium"
    L = 0.16
    stations = 8
    sides = 10
    verts = []
    colors = []
    uvs = []
    for i in range(stations):
        t = i / (stations - 1)
        rx = 0.012 * (1.0 - 0.82 * t) + 0.0015
        rz = 0.023 * (1.0 - 0.82 * t) + 0.002
        cy = 0.008 * t
        cz = -0.035 * t
        for j in range(sides):
            a = 2.0 * math.pi * j / sides
            x = rx * math.cos(a)
            z = cz + rz * math.sin(a)
            verts.append((x, L * t, z))
            colors.append((t, 0.5 + 0.5 * (j % 2), t * t, 1.0))
            uvs.append((j / sides, t))
    faces = []
    for i in range(stations - 1):
        for j in range(sides):
            j2 = (j + 1) % sides
            faces.append((i * sides + j, (i + 1) * sides + j, (i + 1) * sides + j2, i * sides + j2))
    anchor = BASE_ANCHORS[name]
    return make_mesh_object(name, verts, faces, colors, uvs, MAT_FIN, root, location=anchor)


def make_eye(name, root):
    radius = 0.027
    rings = 10
    segs = 18
    verts = []
    uvs = []
    for i in range(1, rings):
        theta = math.pi * i / rings
        x = radius * math.cos(theta)
        rr = radius * math.sin(theta)
        for j in range(segs):
            phi = 2.0 * math.pi * j / segs
            y = rr * math.cos(phi)
            z = rr * math.sin(phi)
            verts.append((x, y, z))
            uvs.append((j / segs, i / rings))
    front = len(verts)
    verts.append((radius, 0.0, 0.0))
    uvs.append((0.5, 0.0))
    back = len(verts)
    verts.append((-radius, 0.0, 0.0))
    uvs.append((0.5, 1.0))
    faces = []
    for i in range(rings - 2):
        for j in range(segs):
            j2 = (j + 1) % segs
            v0 = i * segs + j
            v1 = (i + 1) * segs + j
            v2 = (i + 1) * segs + j2
            v3 = i * segs + j2
            faces.append((v0, v1, v2, v3))
    first_ring = 0
    last_ring = (rings - 2) * segs
    for j in range(segs):
        j2 = (j + 1) % segs
        faces.append((front, j, j2))
        faces.append((back, last_ring + j2, last_ring + j))
    anchor = BASE_ANCHORS[name]
    return make_mesh_object(name, verts, faces, None, uvs, MAT_EYE, root, location=anchor)


# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------

def main():
    global MAT_BODY, MAT_FIN, MAT_EYE
    reset_scene()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    root = new_root("MollyBase")

    MAT_BODY = make_material("Mat_Body", (0.62, 0.65, 0.64), metallic=0.15, roughness=0.40)
    MAT_FIN = make_material("Mat_Fin", (0.75, 0.78, 0.77), metallic=0.05, roughness=0.45)
    MAT_EYE = make_material("Mat_Eye", (0.05, 0.05, 0.06), metallic=0.0, roughness=0.08)

    build_body(MAT_BODY, root)

    for kind in ("round", "lyre", "veil", "butterfly"):
        name = "FinTail" + kind.capitalize()
        make_fan(name, kind, TAIL_SHAPES[kind], root, tail_or_pectoral="tail")

    make_loft("FinDorsalShort", "short", 0.13, 0.055, 0.03, root, direction=1.0)
    make_loft("FinDorsalSail", "sail", 0.20, 0.240, 0.12, root, direction=1.0)
    make_loft("FinDorsalVeil", "veil", 0.22, 0.180, 0.16, root, direction=1.0)

    make_loft("FinAnalFemale", "short", 0.085, 0.055, 0.025, root, direction=-1.0)
    make_gonopodium(root)

    for side, suffix in ((-1.0, "L"), (1.0, "R")):
        name = "FinPelvic" + suffix
        # use a small fan with the same profile helper
        L, rr, rt, shear, droop = (0.08, 0.012, 0.035, 0.16, 0.80)
        make_fan(name, "pelvic", (L, rr, rt, shear, droop), root, side=side, tail_or_pectoral="pectoral")

    for kind in ("normal", "longfin", "butterfly"):
        for side, suffix in ((-1.0, "L"), (1.0, "R")):
            name = "FinPectoral" + kind.capitalize() + suffix
            make_fan(name, kind, PECTORAL_SHAPES[kind], root, side=side, tail_or_pectoral="pectoral")

    make_eye("EyeL", root)
    make_eye("EyeR", root)

    # ------------------------------------------------------------------ meta
    anchors_godot = {n: to_godot(p) for n, p in BASE_ANCHORS.items()}
    shape_deltas = {}
    for shape, fn in SHAPE_FUNCS.items():
        sd = {}
        for n, p in BASE_ANCHORS.items():
            q = fn(p)
            d = to_godot(q)
            b = to_godot(p)
            sd[n] = [round(d[i] - b[i], 6) for i in range(3)]
        shape_deltas[shape] = sd
    meta = {
        "model": "molly_base",
        "version": 1,
        "units": "adult round-tail female is 1.0 unit nose to tail tip (~6 cm)",
        "axes": "Godot: head +Z, up +Y, side X; Blender authoring head -Y, up +Z",
        "shape_keys": SHAPE_KEYS,
        "anchors": {n: [round(v, 6) for v in p] for n, p in anchors_godot.items()},
        "shape_deltas": shape_deltas,
        "fin_shapes": {
            k: {"length": v[0], "root_half_height": v[1], "tip_half_height": v[2]}
            for k, v in TAIL_SHAPES.items()
        },
    }
    META_PATH.write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # --------------------------------------------------------------- export
    bpy.ops.object.select_all(action="DESELECT")
    root.select_set(True)
    for obj in root.children_recursive:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = root
    bpy.ops.export_scene.gltf(
        filepath=str(GLB_PATH),
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_morph=True,
        export_morph_normal=True,
        export_morph_tangent=False,
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=False,
        export_active_vertex_color_when_no_material=True,
        export_animations=False,
        export_skins=False,
        export_cameras=False,
        export_lights=False,
    )

    tris = 0
    mesh_count = 0
    for obj in root.children_recursive:
        if obj.type == "MESH":
            mesh_count += 1
            tris += sum(len(p.vertices) - 2 for p in obj.data.polygons)
    print(f"[molly] exported {GLB_PATH} ({GLB_PATH.stat().st_size} bytes)")
    print(f"[molly] mesh objects: {mesh_count}, triangles: {tris}")
    print(f"[molly] nodes: {len(root.children_recursive) + 1}")
    for n in sorted(BASE_ANCHORS):
        print(f"[molly] anchor {n}: {meta['anchors'][n]}")
    print(f"[molly] meta: {META_PATH}")

    # Save a .blend beside the glb for debugging/editing if requested.
    blend_path = os.environ.get("MOLLY_BLEND_PATH")
    if blend_path:
        bpy.ops.wm.save_as_mainfile(filepath=blend_path)
        print(f"[molly] saved {blend_path}")


if __name__ == "__main__":
    main()
