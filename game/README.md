# Ruco Game (Godot 4)

Duelo 1 vs 1 de cabezones en 2D. Windows + Android.

## Abrir
1. Instala Godot 4.3+ (version estandar, no .NET): https://godotengine.org/download
2. Godot -> Import -> selecciona `game/project.godot` -> Run (F5).

## Controles
- Jugador 1: A/D mover, W saltar, Espacio patear (contra la CPU tambien valen las flechas y Enter).
- Jugador 2 (local): flechas mover/saltar, Enter patear.
- Android: botones en pantalla. Pausa: Esc.

## Dos versiones
Al pulsar JUGAR se elige el modo:
- **Clasico**: el juego de siempre.
- **English Challenge**: antes de cada saque aparece arriba una pregunta de verbos modales (en ingles) y, en el aire, tres cajas
  de respuesta (A, B, C) en cada mitad de la cancha. Los dos jugadores tienen super salto: se elige PATEANDO encima de la caja
  (la CPU camina, salta y patea sola). Quien acierta recibe una ventaja (gol x2/x3, velocidad, salto alto, patada fuerte,
  cabeza gigante, congelar al rival, porteria propia mas chica); quien falla o no responde recibe una desventaja (cabeza pequena,
  lento, porteria propia mas grande, salto flotante, patada debil, salto bajo). Todo se reinicia con cualquier gol.
  Preguntas en `scripts/quiz_data.gd`, efectos en `scripts/effects.gd`, cajas y panel en `scripts/quiz_ui.gd`.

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
