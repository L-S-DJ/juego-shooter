---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-13
descripcion: Lista de avance de v0.4 (modo supervivencia) por fases; cada agente marca lo que hizo para que otro continúe sin pisar.
---
# v0.4 · lista de avance (modo supervivencia)

Plan completo: [[juego-shooter/docs/brief-04|brief-04]]. Código en `game3d/`.

## Reglas para continuar
1. Antes de empezar, mire el `TABLERO`: si la fila de juego-shooter está `en curso` con otro dueño y tiene menos de 2 h, no toque el código.
2. Tome **una** fase, ponga su ID en la columna «quién» y márquela `en curso`. Al terminar: `[x]`, fecha y verificación.
3. Verificación mínima por fase: ver [[_conocimiento/godot-verificar-headless-y-prueba-de-humo|Verificar Godot]] (headless 600 cuadros + ventana 20 s + prueba de humo + exportar).
4. No cambie nombres ni valores de una fase ya hecha sin anotarlo aquí.

## Decisiones tomadas
- 2026-12-13 · Leonardo: es un **modo supervivencia** aparte de la historia. Empezar por 0.4a y añadir un menú.
- 2026-12-13 · Leonardo: Call of Duty (modo zombis) y Minigore 2 son **inspiración**; no se añaden a las marcas prohibidas.
- Nombres provisionales del plan (Brasas, Relicario, Brebajes, Reliquias, Forja): en uso hasta que Leonardo diga lo contrario.

## Fases
| Fase | Estado | Quién | Fecha |
|---|---|---|---|
| 0.4a · curva de velocidad, Brasas, zonas, armas de pared + menú | **hecho** | claude-code | 2026-12-13 |
| 0.4a2 · mapa ramificado, estructuras, compras en estructuras, golpe crítico (+ navegación adelantada de 0.4b) | **esperando OK de Leonardo** | — | — |
| 0.4b · salto, salto ágil (la navegación pasa a 0.4a2) | pendiente | — | — |
| 0.4c · Relicario, armas nuevas, Forja | pendiente | — | — |
| 0.4d · Brebajes, Reliquias | pendiente | — | — |
| 0.4e · enemigos nuevos, ronda especial, jefe, rendimiento | pendiente | — | — |

## 0.4a2 · plan (pedido de Leonardo tras probar v0.4a, 2026-12-13)
Pedido: mapa con ramificaciones (menos cuadrado), estructuras decorativas (chozas, autos…), golpe crítico, y cosas que comprar dentro de las estructuras.

### Mapa ramificado (sustituye la cruz de 5 zonas)
| Zona | Precio | Conecta con | Estructuras | Qué se compra |
|---|---|---|---|---|
| Claro inicial | gratis | Sendero, Camino del estanque, Carretera vieja, Senda de las tumbas | 2 chozas en ruinas, fogata | Escopeta de pared 500, cajón de munición |
| Sendero de troncos | 750 | Claro → Campamento | troncos caídos, carretilla | — (paso) |
| Campamento de leñadores | 1000 | Sendero, atajo a la Carretera (750) | 3 chozas, aserradero, torre de vigilancia | Subfusil 1000, estación de curación 500 |
| Orilla del estanque | 1000 | Claro | muelle, bote, auto hundido | Rifle 1200, maletero del auto |
| Carretera vieja | 1250 | Claro, Cabaña, atajo al Campamento | 3 autos y una camioneta abandonados, caseta de gasolinera | Maleteros, cajón de munición |
| Cabaña del leñador | 1500 | Carretera | cabaña, cobertizo | (Forja en 0.4c) |
| Cementerio de raíces | 1500 | Claro | capilla en ruinas, tumbas | (arena del jefe en 0.4e) |

- Zonas como claros irregulares unidos por senderos curvos de 6-8 m; el resto es bosque cerrado (no se pasa). El atajo crea un circuito para correr en círculo.
- **Navegación de enemigos adelantada** desde 0.4b: con caminos curvos, la ruta en línea recta de 0.4a ya no sirve. Malla de navegación generada al construir el mapa.

### Compras en estructuras
| Compra | Precio | Efecto |
|---|---|---|
| Maletero de auto / cajón | 250 | Botín al azar (munición o consumible); una vez por ronda |
| Cajón de munición | 600 | Llena la reserva de todas las armas que lleva |
| Estación de curación | 500 | Salud al máximo; recarga de 1 ronda |
| Cajas registrables | gratis (E, 1,5 s) | 20-60 Brasas o munición; se reponen cada ronda |

### Golpe crítico
- Probabilidad: 8 % + 2 % por nivel de rareza (común 8 % → legendario 16 %); daño ×2.
- Se tira una vez por disparo (la escopeta no hace 9 tiradas).
- Número de daño grande y naranja con «¡CRÍTICO!», sonido propio; una baja por crítico paga +20 Brasas extra.

### Arte
Estructuras hechas por código con piezas simples (mismo estilo que v0.4a). Modelos gratuitos CC0 (Kenney, Poly Haven) solo con aprobación de Leonardo.

## 0.4a · detalle
- [x] Curva de velocidad por ronda (55 → 100 %) y «despertar» de 2 s al 70 %
- [x] Rondas: cantidad 6+3n (≤10) y luego +5; vida +12 % hasta la 9 y ×1,08 después; máx. 24 vivos; descanso 10 s; Retroceso salta el descanso
- [x] Brasa desde la ronda 3, Coloso desde la 6
- [x] Brasas: empieza con 500; +10 por disparo que impacta sin matar (una vez por enemigo y disparo), +60 por baja, +50×ronda
- [x] HUD: contador de Brasas con «+N» flotante y aviso de compra
- [x] Mapa 1 en 5 zonas con empalizadas y puertas de pago (750/1000/1250/1500)
- [x] Spawns y botín solo en zonas abiertas
- [x] Enemigos cruzan por las puertas (ruta por la zona central; la navegación real es 0.4b)
- [x] Armas de pared: Escopeta 500, Subfusil 1000 (claro), Rifle 1200 (estanque); munición a mitad de precio
- [x] Pistola inicial con reserva infinita; las armas ya no salen del suelo ni de los enemigos
- [x] Menú principal (Jugar, Opciones, Controles, Salir), selector de mapa, pausa y fin de partida con botones
- [x] Opciones guardadas: volumen, calidad gráfica, pantalla completa
- [x] Verificado y exportado a `build/v0.4a.exe`

## Verificación de 0.4a (2026-12-13)
- Headless (menú 300 cuadros y partida 600): 0 errores de script y de shader.
- Prueba de humo (22 comprobaciones): menú → partida, 500 Brasas iniciales, pistola infinita, curva de velocidad, cantidades por ronda, zonas, compra de pared y munición, falta de dinero, puerta este, enemigos que cruzan la puerta y alcanzan al jugador, +60 por baja, pausa, fin de partida y vuelta al menú. **0 fallos.**
- Con ventana (RTX 2050): sin errores de render; unos 89 FPS sin V-Sync (v0.3: 109).
- `build/v0.4a.exe` (109 249 696 bytes). Windows (Control inteligente de aplicaciones) **bloqueó su ejecución** en esta PC por ser un .exe nuevo sin firmar.

## Notas técnicas para el siguiente
- **Escenas:** `scenes/menu.tscn` (`scripts/menu.gd`) es la escena de inicio; «Jugar» → elegir mapa → `scenes/main.tscn`. `main.go_to_menu()` vuelve.
- **Opciones:** `scripts/settings.gd` (estático, `user://ajustes.cfg`): `volumen`, `calidad` (`alta`/`baja`), `pantalla_completa`. `world.gd` lee la calidad al construir el entorno.
- **Zonas** (`world.gd`): `ZONES` (0 claro, 1 oeste, 2 este, 3 norte, 4 sur), `zone_of(pos)`, `zone_open[]`, `open_zone(k)`. El claro va de -20 a 20; cada puerta está en `dir * 20`.
- **Compras:** `world.buyables` (puertas y `WALL_BUYS`). El jugador calcula `nearest_buy`; E llama a `main.try_buy(b)`. La munición de pared cuesta la mitad: llena el cargador y suma 4 cargadores.
- **Dinero:** `main.money` / `main.add_money(n)` (también suma a `score`). Impacto +10 en `player._shoot`; baja +60 en `main._on_enemy_died`; ronda +50×n en `_wave_cleared`.
- **Rondas:** `main.enemies_for_round`, `hp_mult_for_round`, `speed_mult_for_round` (`SPEED_CURVE`).
- **Enemigos:** `enemy.setup(kind, player, hp_mult, speed_mult, world)`. `world.route()` lleva al enemigo por la puerta (el mapa es una estrella alrededor del claro). Si hay un muro entre el enemigo y el jugador, no golpea (rayo en `_clear_to_target`). **0.4b** debe sustituir `route()` por una malla de navegación si los obstáculos saltables rompen las rutas rectas.
- **Armas:** se compran; ya no salen del suelo ni de los enemigos. `main._random_weapon()` queda para el Relicario (0.4c). La pistola usa `"infinite": true`.
- **Troncos del sendero:** `world._logs_in_west()` los coloca; serán los obstáculos saltables de 0.4b.
- **Sonidos nuevos:** `buy`, `door` (en `sfx.gd`).

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

