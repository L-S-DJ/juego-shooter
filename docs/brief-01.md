# Brief v0.1 — Prototipo de diversión (juego-shooter)

> Generado por Gea (orquestación). Vista **cenital 2D** (decisión provisional, reversible).
> Motor: Godot 4.7.2. Sin assets externos: todo el arte con primitivas _draw(). Sin audio aún.

## Objetivo
Comprobar si el núcleo (moverse + disparar + un enemigo que persigue) es divertido.
Salida: un proyecto Godot jugable en la carpeta game/.

## Estructura de archivos (todo bajo juego-shooter/game/)
- project.godot — Godot 4.7, escena principal scenes/Main.tscn, ventana 1280x720, stretch/mode="canvas_items", stretch/aspect="keep".
- scenes/Main.tscn — raíz con arena, player, spawner, HUD, cámara, Game.
- scripts/player.gd — CharacterBody2D del jugador.
- scripts/enemy.gd — CharacterBody2D del enemigo perseguidor.
- scripts/bullet.gd — Area2D perdigón.
- scripts/weapon.gd — lógica de disparo (escopeta).
- scripts/spawner.gd — oleadas.
- scripts/game.gd — máquina de estados y reinicio.
- scripts/hud.gd — CanvasLayer de interfaz.
- scripts/feedback.gd — shake, hitstop, números de daño.

## Sistema de jugador (player.gd)
- CharacterBody2D, colisión contra muros de la arena.
- Movimiento WASD con move_and_slide(), velocidad ~300 px/s. Normalizar el vector.
- Apuntado con el ratón (get_global_mouse_position()): el jugador rota hacia el cursor.
- Disparo con clic izquierdo, cooldown de 0.45 s.
- Vida: 100. Al recibir daño: invulnerabilidad 0.8 s (parpadeo), retroceso (knockback) en dirección contraria al enemigo.
- Al morir: se notifica al Game y se congela la acción (game over).

## Arma: escopeta corta (weapon.gd)
- Dispara 5 perdigones con dispersión de ~20°.
- Cada perdigón: daño 8, daño con caída por distancia (daño completo a <150 px, cae a 25% a 300 px), vida 0.6 s.
- Rango efectivo corto: obliga a acercarse.

## Enemigo (enemy.gd)
- 1 tipo: persigue al jugador (velocidad ~120 px/s, algo menor que el jugador).
- Daño por contacto: 15, con un pequeño empuje.
- Vida: 30. Al recibir daño: retroceso y flash blanco.
- Al morir: desaparece (con un pequeño destello) y suma una baja al contador.

## Oleadas (spawner.gd)
- 3 oleadas. Conteo: oleada 1 = 3, oleada 2 = 5, oleada 3 = 8 enemigos.
- Los enemigos aparecen en los bordes de la arena, no encima del jugador.
- La siguiente oleada empieza al morir todos los de la anterior.

## Feedback (feedback.gd)
- Sacudida de cámara breve al disparar (muy leve) y al recibir daño (más fuerte).
- Hitstop de 40–60 ms al matar un enemigo.
- Número de daño flotante encima del enemigo al golpearlo.

## HUD (hud.gd)
- Barra de vida del jugador.
- Etiqueta de oleada actual.
- Contador de bajas.
- Cronómetro de supervivencia.
- Pantalla de Game Over con "Presiona R para reiniciar"; la tecla R reinicia la escena.

## Cámara
- Camera2D que sigue al jugador con suavizado (position_smoothing).
- Límites dentro de la arena.

## Reglas duras
- Solo GDScript y escenas .tscn. Nada de C#, addons ni assets descargados.
- Todo el arte con _draw() o nodos simples (ColorRect/Polygon2D). Sin texturas externas.
- Sin archivos de audio.
- Comentarios en español, cortos.
- No tocar ningún archivo fuera de juego-shooter/game/.
- El proyecto debe arrancar sin errores de script al ejecutar la escena principal.

## Criterio de aceptación técnico (lo verifico yo, no tú)
1. project.godot importa sin errores.
2. La escena principal corre 10 s en headless sin errores de script ni de escena.
3. Compila/exporta sin warnings fatales.

Construye todo el proyecto. Al terminar, lista los archivos creados.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

