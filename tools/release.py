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
files = {}
for key, name in FILES.items():
    path = os.path.join(DL, name)
    files[key] = {
        "file": "downloads/" + name,
        "bytes": os.path.getsize(path) if os.path.exists(path) else 0,
        "updated": datetime.fromtimestamp(os.path.getmtime(path)).strftime("%Y-%m-%d") if os.path.exists(path) else None,
    }

out = {"version": latest["version"], "date": latest["date"], "files": files, "changelog": changelog}
with open(os.path.join(DL, "release.json"), "w", encoding="utf-8") as f:
    json.dump(out, f, ensure_ascii=False, indent=2)
print("release.json -> v%s" % out["version"], {k: round(v["bytes"] / 1048576, 1) for k, v in files.items()}, "MB")
