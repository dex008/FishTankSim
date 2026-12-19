"""Build the hidden TripoSR safety core for the hybrid molly kits.

Run with Blender 4.5:
    blender --background --python godot/tools/build_hybrid_triposr_core.py

Source: the user-supplied fish_cut.obj (TripoSR image-to-3d, closed manifold,
33,188 tris / 16,596 verts, vertex colours only). The source is not committed
to Git; set FISH_CUT_OBJ to its path if it is not in Downloads.

Output: godot/assets/molly/molly_hybrid_triposr_core.glb, two node copies
(Normal_Core, Balloon_Core), 2,500 tris / 1,252 verts each, fitted inside the
hybrid body bounds. Runtime assigns the mode-2 safety-core shader material.
"""
import os
import sys

import bpy

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(os.path.dirname(SCRIPT_DIR))
SRC = os.environ.get('FISH_CUT_OBJ') or r'C:\Users\eddys\Downloads\Telegram Desktop\fish_cut.obj'
OUT_GLB = os.path.join(REPO_ROOT, 'godot', 'assets', 'molly', 'molly_hybrid_triposr_core.glb')
TARGET_TRIS = 2500

if not os.path.isfile(SRC):
    raise SystemExit('Set FISH_CUT_OBJ to the provided fish_cut.obj; not found: ' + SRC)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.obj_import(filepath=SRC)
obj = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
me = obj.data
# OBJ: x width, y height, z length (head -Z). Kit Blender axes: x width,
# y length (head -Y), z height. (x,y,z)->(-x,z,y) is a proper rotation (det +1)
# and preserves outward winding.
for v in me.vertices:
    x, y, z = v.co
    v.co = (-x, z, y)
me.update()
print('mapped bounds',
      [tuple(round(x, 4) for x in (min(v.co[i] for v in me.vertices), max(v.co[i] for v in me.vertices))) for i in range(3)])

bpy.context.view_layer.objects.active = obj
obj.select_set(True)
mod = obj.modifiers.new('TripoSRCoreDecimate', 'DECIMATE')
mod.decimate_type = 'COLLAPSE'
mod.ratio = float(TARGET_TRIS) / float(len(me.polygons))
bpy.ops.object.modifier_apply(modifier=mod.name)
me = obj.data
for p in me.polygons:
    p.use_smooth = True
print('decimated tris', len(me.polygons), 'verts', len(me.vertices))

# Fit inside the current hybrid body bounds with a margin; the core is a
# hidden backstop, not an outer art layer. Re-check if the kit bodies change.
FITS = {
    'Normal':  {'s': (1.15, 0.72, 0.50), 'c': (0.0, -0.0142, -0.0197)},
    'Balloon': {'s': (1.08, 0.48, 0.62), 'c': (0.0, -0.12345, -0.0240)},
}
made = []
for kit, spec in FITS.items():
    dup = obj.copy()
    dup.data = obj.data.copy()
    dup.name = kit + '_Core'
    dup.data.name = kit + '_CoreMesh'
    bpy.context.scene.collection.objects.link(dup)
    sx, sy, sz = spec['s']
    cx, cy, cz = spec['c']
    for v in dup.data.vertices:
        x, y, z = v.co
        v.co = (x * sx + cx, y * sy + cy, z * sz + cz)
    dup.data.update()
    dup.data.materials.clear()
    made.append(dup)
    pts = [v.co for v in dup.data.vertices]
    print(kit, 'core bounds',
          tuple(round(min(p[i] for p in pts), 4) for i in range(3)),
          tuple(round(max(p[i] for p in pts), 4) for i in range(3)))

for o in bpy.context.scene.objects:
    o.select_set(False)
for o in made:
    o.select_set(True)
bpy.context.view_layer.objects.active = made[0]
os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=OUT_GLB, export_format='GLB', use_selection=True,
    export_apply=False, export_yup=True, export_texcoords=False,
    export_normals=True, export_morph=False, export_animations=False,
    export_materials='NONE', export_cameras=False, export_lights=False,
    export_skins=False, export_attributes=False,
)
print('EXPORTED', OUT_GLB, os.path.getsize(OUT_GLB))
