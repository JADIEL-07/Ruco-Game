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
