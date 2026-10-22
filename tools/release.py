#!/usr/bin/env python3
"""Genera web/frontend/downloads/release.json a partir de los archivos reales y docs/changelog.json.

Uso (despues de copiar el instalador y el APK a web/frontend/downloads/):
    python tools/release.py
La version sale de la primera entrada de docs/changelog.json.
"""
import json
import os
from datetime import datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DL = os.path.join(ROOT, "web", "frontend", "downloads")
FILES = {"windows": "RucoGame-Setup.exe", "linux": "RucoGame-Linux.tar.gz", "android": "RucoGame.apk"}

with open(os.path.join(ROOT, "docs", "changelog.json"), encoding="utf-8") as f:
    changelog = json.load(f)

latest = changelog[0]


def sync_version(v):
    """Pone la version del changelog en el proyecto, los presets y el instalador."""
    code = None
    edits = [
        ("game/project.godot", r'config/version="[^"]*"', 'config/version="%s"' % v),
        ("game/export_presets.cfg", r'version/name="[^"]*"', 'version/name="%s"' % v),
        ("game/export_presets.cfg", r'application/file_version="[^"]*"', 'application/file_version="%s.0"' % v),
        ("game/export_presets.cfg", r'application/product_version="[^"]*"', 'application/product_version="%s.0"' % v),
        ("game/installer/ruco-game.iss", r'#define AppVersion "[^"]*"', '#define AppVersion "%s"' % v),
    ]
    for rel, pat, rep in edits:
        path = os.path.join(ROOT, rel)
        txt = open(path, encoding="utf-8").read()
        open(path, "w", encoding="utf-8").write(re.sub(pat, rep, txt))
    # version/code de Android: subir uno si cambio la version
    path = os.path.join(ROOT, "game", "export_presets.cfg")
    txt = open(path, encoding="utf-8").read()
    return txt


import re
files = {}
for key, name in FILES.items():
    path = os.path.join(DL, name)
    files[key] = {
        "file": "downloads/" + name,
        "bytes": os.path.getsize(path) if os.path.exists(path) else 0,
        "updated": datetime.fromtimestamp(os.path.getmtime(path)).strftime("%Y-%m-%d") if os.path.exists(path) else None,
    }

sync_version(latest["version"])
out = {"version": latest["version"], "date": latest["date"], "files": files, "changelog": changelog}
with open(os.path.join(DL, "release.json"), "w", encoding="utf-8") as f:
    json.dump(out, f, ensure_ascii=False, indent=2)
print("release.json -> v%s" % out["version"], {k: round(v["bytes"] / 1048576, 1) for k, v in files.items()}, "MB")
