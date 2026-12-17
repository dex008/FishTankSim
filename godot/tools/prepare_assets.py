#!/usr/bin/env python3
"""Prepare Godot-compatible copies of the TankSim molly GLBs.

The web app bakes fin weights into a custom glTF attribute (`_FIN`). Godot's
glTF importer ignores custom attributes, so this tool:
  * copies `_FIN` to the standard `COLOR_0` attribute (reads as COLOR in the
    Godot fish shader),
  * extracts each embedded base-colour PNG to godot/assets/textures/<id>.png,
  * strips the embedded image/material PBR data (the custom shader replaces it).

Usage (from anywhere):
    python godot/tools/prepare_assets.py
"""
from pathlib import Path
import json
import struct

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets" / "fish" / "molly"
DST_FISH = ROOT / "godot" / "assets" / "fish"
DST_TEX = ROOT / "godot" / "assets" / "textures"


def convert_glb(path: Path) -> tuple[int, str]:
    data = path.read_bytes()
    magic, version, total = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2:
        raise ValueError(f"{path}: not a glTF 2.0 binary")
    off = 12
    chunks = []
    while off < total:
        length, kind = struct.unpack_from("<II", data, off)
        off += 8
        chunks.append((kind, data[off:off + length]))
        off += length
    j = json.loads(chunks[0][1].decode("utf-8"))
    binary = bytearray(chunks[1][1])
    prim = j["meshes"][0]["primitives"][0]
    attrs = prim["attributes"]
    if "_FIN" in attrs:
        attrs["COLOR_0"] = attrs.pop("_FIN")
    stem = path.stem
    tex_note = "-"
    if j.get("images"):
        image = j["images"][0]
        if image.get("mimeType") != "image/png":
            raise ValueError(f"{path}: expected a PNG base-colour texture, got {image.get('mimeType')}")
        view = j["bufferViews"][image["bufferView"]]
        start = view.get("byteOffset", 0)
        raw = bytes(binary[start:start + view["byteLength"]])
        (DST_TEX / f"{stem}.png").write_bytes(raw)
        tex_note = str(len(raw))
        j.pop("images", None)
        j.pop("textures", None)
        j.pop("samplers", None)
        for material in j.get("materials", []):
            material.clear()
            material.update({
                "pbrMetallicRoughness": {
                    "baseColorFactor": [1, 1, 1, 1],
                    "metallicFactor": 0.0,
                    "roughnessFactor": 0.46,
                }
            })
    js = json.dumps(j, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    bn = bytes(binary) + b"\0" * ((-len(binary)) % 4)
    out = struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(bn))
    out += struct.pack("<II", len(js), 0x4E4F534A) + js
    out += struct.pack("<II", len(bn), 0x004E4942) + bn
    (DST_FISH / path.name).write_bytes(out)
    return len(out), tex_note


def main() -> None:
    DST_FISH.mkdir(parents=True, exist_ok=True)
    DST_TEX.mkdir(parents=True, exist_ok=True)
    models = sorted(SRC.glob("*.glb"))
    if not models:
        raise SystemExit(f"no GLBs found in {SRC}")
    for path in models:
        size, tex = convert_glb(path)
        print(f"{path.name}: {size} bytes, texture {tex} bytes")


if __name__ == "__main__":
    main()
