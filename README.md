# Ruco Play

- `game/`: proyecto Godot 4 (Windows + Android)
- `web/frontend/`: pagina web (HTML/CSS/JS)
- `web/backend/`: logica del servidor (si aplica)
- `docs/`: documentacion
- `builds/`: exportaciones (ignorado por git)

## Despliegue web (Docker)

```
cd web
docker compose up -d --build
```

Se sirve en `http://SERVIDOR:8080` (cambia el puerto con `WEB_PORT=80`). Los descargables se colocan en `web/frontend/downloads/` y se ven sin reconstruir.

## Publicar una version nueva
1. Agrega la entrada arriba de `docs/changelog.json` (version, fecha y novedades en espanol).
2. Ejecuta `python tools/release.py`: copia la version del changelog a `project.godot` (la usa el aviso de actualizacion), `export_presets.cfg` y el instalador. Sube a mano `version/code` (Android) en `export_presets.cfg`.
3. Exporta (Windows/Android/Web), compila el instalador y copia `RucoGame-Setup.exe` y `RucoGame.apk` a `web/frontend/downloads/`.
4. Ejecuta `python tools/release.py`: genera `downloads/release.json` con el peso real de los archivos y las novedades. La web muestra la version, el peso y las novedades desde ese archivo (no hay que editar el HTML).
5. Commit, PR y merge; despues Redeploy en Coolify.
