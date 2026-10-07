# Ruco Game (Godot 4)

Duelo 1 vs 1 de cabezones en 2D. Windows + Android.

## Abrir
1. Instala Godot 4.3+ (version estandar, no .NET): https://godotengine.org/download
2. Godot -> Import -> selecciona `game/project.godot` -> Run (F5).

## Controles
- Jugador 1: A/D mover, W saltar, Espacio patear (contra la CPU tambien valen las flechas y Enter).
- Jugador 2 (local): flechas mover/saltar, Enter patear.
- Android: botones en pantalla. Pausa: Esc.

## Estructura
- `scripts/game.gd` (autoload): constantes del campo, entradas, transiciones, UI.
- `scripts/match.gd`: partido, reloj de 90 s, goles, prorroga, fin.
- `scripts/ball.gd`, `player.gd`, `ai.gd`: balon, jugador (cabeza + pie), CPU.
- `scripts/stadium.gd`: fondo con tarimas, publico, porterias y red.
- `assets/sprites`: portada, iconos y caras. `assets/audio`: sonidos de prueba.

## Exportar
Project -> Export -> Add: Windows Desktop y Android (necesita JDK 17 y Android SDK;
Editor Settings -> Export -> Android). Iconos Android: `assets/sprites/icon_android_*`.
Guarda las builds en `../builds` y los archivos finales en `../web/frontend/downloads`.
