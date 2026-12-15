---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-14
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
| 0.4a2 · mapa ramificado, estructuras, compras en estructuras, golpe crítico (+ navegación adelantada de 0.4b) | **hecho** | claude-code | 2026-12-13 |
| 0.4a3 · arreglo de atascos, mapa ×3, Brasas −12 %, optimización | **hecho** | claude-code | 2026-12-13 |
| 0.4a4 · estilo «pintado + realista», controles táctiles y APK de prueba | **hecho** | claude-code | 2026-12-14 |
| 0.4b · salto, salto ágil (la navegación pasa a 0.4a2) | pendiente | — | — |
| 0.4c · Relicario, armas nuevas, Forja | pendiente | — | — |
| 0.4d · Brebajes, Reliquias | pendiente | — | — |
| 0.4e · enemigos nuevos, ronda especial, jefe, rendimiento | pendiente | — | — |

## 0.4a2 · plan aprobado (pedido de Leonardo tras probar v0.4a, 2026-12-13)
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

## 0.5a5 · detalle (fase A5 de [[juego-shooter/docs/brief-06|brief-06]], 2026-12-14)
- [x] **Carbonero:** casco de minero con lámpara amarilla y bolsa de pólvora en la espalda.
- [x] **La Madre del pantano:** corona de juncos, 4 huevos brillantes en la espalda (anuncian sus crías) y algas colgando de los brazos.
- [x] **El Capataz de ceniza:** casco con lámpara, hombreras, 2 cadenas alrededor del torso y un mazo en la mano derecha. Los jefes ya no llevan los cuernos genéricos.
- Sin luces nuevas (solo materiales que brillan). Pruebas anteriores en verde (26/26, 60/60, 38/38, 31/31, 21/21, 14/14, puntería).

## 0.5a3 · detalle (fases A2 y A3 de [[juego-shooter/docs/brief-06|brief-06]], 2026-12-14)
- [x] **A2 · Guía de estilo aplicada:** brillo propio por criatura (Hueco verde, Brasa naranja, Coloso rojo, Ahogado azul, Carbonero amarillo) y 3 siluetas: **flaco** (Hueco, Ahogado, Madre), **bulbo** (Brasa, Carbonero) y **bruto** (Coloso, Capataz).
- [x] **A3 · Modelos nuevos por código:** flaco con torso encorvado, púas de hueso, cabeza alargada con mandíbula, brazos de 2 tramos con cuchilla de hueso; bulbo hinchado con ampollas y patas cortas; bruto con joroba, cabeza pequeña y brazos enormes con puños. Piel con **venas que laten** (más fuerte con furia o mecha). Las piezas arrancadas caen enteras. Mallas compartidas entre criaturas.
- [x] **Protagonista robot** (diseño propio): placas blancas, uniones negras, visor negro liso, luces en el pecho y batería en la espalda; piernas que caminan y brazo izquierdo que baja al recargar.
- [x] **Forma de jugar en PC sin exportar:** `build/jugar.cmd` abre el código actual de `game3d/` con Godot (evita el bloqueo de Windows a los .exe). Sin APK por ahora (pedido de Leonardo).
- Verificación: 26/26, 60/60, 38/38, 31/31, 21/21, 14/14 y puntería sin fallos; captura en ventana a 60 FPS.

## 0.5a1 · detalle (plan [[juego-shooter/docs/brief-06|brief-06]], fase A1; OK de Leonardo 2026-12-14)
- [x] **Desmembramiento** (Hueco y Ahogado): cada brazo y pierna tiene el 35 % de la vida; el 60 % de los impactos va a una pieza (lado según el punto del impacto; también las explosiones y los aliados). La pieza cae al suelo (máximo 24 a la vez), sale sangre oscura con mancha en el suelo y se ganan Brasas (+10 con el −12 %). Sin una pierna 60 % de velocidad y cojea; sin las dos se arrastra (30 %). Sin un brazo −50 % de daño; sin los dos muerde (−80 %).
- [x] **Brasa con mecha por contacto:** a menos de 1,6 m del objetivo se hincha, se pone roja y pita cada vez más rápido; a los 1,5 s estalla (25 de daño en 3 m al jugador y aliados; no paga baja). Si se aleja más de 2,2 m, la mecha se reinicia. Sigue mordiendo mientras tanto.
- [x] **Coloso:** con menos del 50 % de vida entra en **furia** (+40 % de daño, golpes un 30 % más seguidos, brillo rojo). Cada 8 s, si usted está entre 6 y 15 m y lo ve, **lanza una roca** en arco con aviso rojo en el suelo (20 de daño en 1,8 m).
- [x] Todas las criaturas tienen piernas (caminan alternándolas). Opción **«Sangre reducida»** en Opciones (sin piezas en el suelo y menos partículas).
- Regla de inspiración: Dead Space, Left 4 Dead, Minecraft y Tesla (Optimus) añadidos a la lista de `CLAUDE.md`.
- Verificación: prueba nueva 26/26 (3 corridas) y anteriores en verde (38/38, 60/60, 31/31, 21/21, 14/14, puntería). Exportadas `build/v0.5a1.exe` y `build/v0.5a1.apk`.

## 0.4d · detalle (pedido de Leonardo tras v0.4c, 2026-12-14; el arte nuevo queda para después)
- [x] **Energía en los 3 mapas:** todo empieza apagado. Las armas de pared fuera del claro inicial, la mesa de armaduras, las cercas y el Cofre del núcleo piden energía (la etiqueta dice «requiere energía»). Generador de 1000 en el Bosque y la Aldea; en las Minas es el generador que ya había.
- [x] **Cercas eléctricas:** 2 por mapa, en los senderos más largos (en la Aldea no van en los puentes). Interruptor de 750: encendida 25 s, 150 de daño cada 0,25 s (jefes 25 %, al jugador 8), luego 30 s de recarga.
- [x] **Cofre del núcleo** en el claro inicial: 5000 Brasas y pide **todas las zonas abiertas** y energía. Entrega el **Desintegrador** (munición de energía, 20 por cargador, 120 de daño, explosión de 3 m). Si ya lo tiene, rellena a mitad de precio.
- [x] **Mesa de armaduras** (requiere energía): vida +25 (3 niveles), escudo +25 (2), velocidad +6 % (3), resistencia −8 % (3) y regeneración (3 por segundo tras 4 s sin daño). De 1000 a 4500 por nivel.
- [x] **Modo de prueba** (botón en el menú principal): inmortal, Brasas infinitas, y un panel con F1 o el botón PRUEBA en el teléfono. Permite saltar o avanzar rondas, ir al jefe o hacerlo aparecer, abrir todo, encender la energía, llamar un aliado, llenar la munición, recibir el Desintegrador y matar a las criaturas.
- Verificación: prueba nueva 38/38, y las anteriores siguen en verde (31/31, 21/21, 14/14, 60/60, puntería sin fallos). Con la cerca encendida se mantienen 59-61 FPS en PC; solo hay un tirón la primera vez que se enciende, mientras se compila su material. Exportadas `build/v0.4d.exe` y `build/v0.4d.apk`.

## 0.4c · detalle (plan `docs/brief-05.md`, parte B; OK de Leonardo 2026-12-14)
- [x] **0.4c1 · Mesa de armero** en el claro inicial de los 3 mapas (se ubica sola en un hueco libre). Pausa la partida y abre un panel para el arma en la mano: cargador +20 %/nivel, recarga −15 %/nivel, mira láser (línea verde y −30 % de dispersión), cadencia +10 %/nivel, calibre +10 %/nivel. Nivel del arma = mejoras (máximo 13), visible en la ranura y en el HUD. Las mejoras viajan con el arma (`it["mods"]`; `Items.wstats(it)` calcula los datos).
- [x] **0.4c2 · Munición especial** en un banco de las micro secciones de 6000 o más: incendiaria (3000; quema 3 s al 8 % del daño por segundo), hielo (3500; −40 % 2 s, la 4.ª bala seguida congela 1 s, jefes no) y perforante (4000; +2 criaturas atravesadas, +15 % contra jefes). Una por arma (`it["special"]`).
- [x] **0.4c3 · Aliados** (`scripts/ally.gd`): uno al matar cada jefe, con papel al azar entre los que faltan: Médico (+40 de salud bajo el 60 %), Intendente (cargador y munición), Guardián (+50 de escudo) o Artillero (más daño y ráfaga en área). Siguen al jugador, disparan solos a la criatura visible más cercana (15 m), 150 de vida y 50 de escudo, 2 ranuras de objetos (empiezan con 3 vendas; se curan solos). El jugador les da el consumible de la mano con E. Las criaturas a menos de 6 m atacan al aliado. Con 0 de vida, derribado 30 s; se levanta con E (3 s). Fichas de vida y escudo en el HUD.
- [x] **0.4c4 · Baliza de refuerzo** en las micro secciones de 7500 o más: aliado por 4000 (+1000 cada uno), tope de 5 aliados en total.
- [x] Decisiones B.6 según la recomendación: papel al azar entre los que faltan, derribado y levantar, no se conservan entre partidas, precios iniciales.
- [x] Verificado: prueba nueva **31/31** y las anteriores 21/21, 14/14, 3/3, 60/60; capturas en PC y modo teléfono (60 FPS con 4 aliados en combate). Exportados `build/v0.4c.exe` (109 403 504 bytes) y `build/v0.4c.apk` (28 515 311 bytes, firma verificada).

## 0.4a7 · detalle (lista de Leonardo tras v0.4a6, 2026-12-14)
- [x] **Tirar objetos**: botón TIRAR en el teléfono (G en PC) y tocar una ranura de la barra la elige.
- [x] **5 armas nuevas**: Revólver, Escopeta automática, Ametralladora, Francotirador (atraviesa 3 criaturas más) y Lanzagranadas (explota, radio 3,5 m). Se compran en las micro secciones; los jefes sueltan una al morir (rareza Rara o mejor).
- [x] **Disparo táctil**: el disparo automático solo actúa mientras se mueve la palanca izquierda (quieto no dispara); la palanca derecha dispara al moverla. Interpretación de «que solo se dispare cuando se mueve el joystick izquierdo»; se puede apagar en Opciones.
- [x] **Sin línea roja** de mira al fijar criaturas.
- [x] **Jefes**: La Madre del pantano lanza 3 bolas de fango cada 3,2 s (marca en el suelo, 14 de daño, charco 5 s que frena al jugador a la mitad) además de invocar ahogados; El Capataz de ceniza da un pisotón en área (aviso de 0,7 s con anillo, 22 de daño a 5,5 m) además de embestir.
- [x] **Sin lluvia** en el mapa 2 (más FPS).
- [x] **El botín del suelo caduca**: parpadea la ronda siguiente y desaparece dos rondas después (venda de la ronda 1 → se va al empezar la 3).
- [x] **Micro secciones** («Anexo: …») junto a los claros comprables: 4 por mapa, puertas de 2000 a **10000** Brasas. Traen tablón de arma nueva y caja; desde 6000, cajón de munición; desde 7000, también la Ametralladora; desde 9000, curación. Se ubican solas en huecos del bosque (el «Sendero de troncos» del mapa 1 no tiene hueco).
- [x] **Pasillos ×1,4 de ancho** en los tres mapas.
- [x] **Brillo** (0,6 a 1,8) en Opciones y en la pausa.
- [x] **Dificultad** Fácil / Normal / Extremo (al elegir mapa): vida y número de criaturas, daño recibido, velocidad y Brasas.
- [x] Verificado: prueba nueva **21/21**, 3 mapas **60/60**, v0.4a6 **14/14**, puntería **3/3**; capturas con ventana (PC y modo teléfono, 60 FPS). Exportados `build/v0.4a7.exe` (109 372 104 bytes) y `build/v0.4a7.apk` (28 486 496 bytes, firma verificada).

## 0.4a6 · detalle (pedido de Leonardo: «dale a los nuevos mapas», 2026-12-14)
- [x] **Ahogado** (mapa 2, desde la ronda 2): 80 de vida, el agua no lo frena.
- [x] **Puentes que se cortan** (mapa 2): dos puentes de tablas sobre canales, a mitad de los senderos que hacen de atajo (Muelle–Iglesia y Arrozal–Molino). Se cortan desde cualquier extremo por 300 Brasas: las tablas caen, el paso queda cerrado para todos (cuerpo de colisión + celdas bloqueadas en el campo de flujo) y se reparan solos al empezar la ronda siguiente (`world.cut_bridge`, `restore_bridges`). Faroles en cada puente.
- [x] **Carbonero** (mapa 3, desde la ronda 2): rápido (5,2), 45 de vida; al llegar enciende la mecha 0,7 s y estalla (30 de daño a menos de 3,2 m, no atraviesa muros). Si estalla solo, no paga Brasas.
- [x] **Jefes** en la ronda 10 y cada 10 (la mitad de criaturas normales esa ronda): **La Madre del pantano** (mapa 2; 1800 de vida × ronda, invoca 3 ahogados cada 8 s, el agua no la frena) y **El Capataz de ceniza** (mapa 3; 2000 de vida × ronda, embiste a 13 m/s tras un aviso de 0,6 s, 25 de daño). Cuernos, luz propia, barra de vida arriba en el HUD, +500 Brasas (×0,88) y botín al morir. El jefe del mapa 1 sigue en 0.4e.
- [x] Fin de partida con el nombre del lugar (bosque, aldea, mina). Menú con descripciones nuevas.
- [x] Verificado: prueba nueva **14/14** (puentes, cobro, reparación, ahogado, aparición del jefe en la ronda 10, invocación, +440 Brasas, carbonero estalla/hiere/no paga, el Capataz embiste y hiere) y la de los 3 mapas **48/48**; capturas con ventana. Exportados `build/v0.4a6.exe` (109 357 048 bytes) y `build/v0.4a6.apk` (28 470 112 bytes, firma verificada).

## 0.4a5 · detalle (pedido de Leonardo, 2026-12-14)
- [x] **Disparo táctil más fácil:** ayuda de puntería (`player._update_touch_aim`): con la palanca derecha fija la criatura más cercana dentro de un cono de 40° y hasta 18 m (solo si está a la vista); el disparo empieza al tocar la palanca (12 %, antes 35 %) y mantener el dedo repite también con pistola y escopeta. **Disparo automático** (opción, activada por defecto): sin tocar la palanca dispara solo a la criatura visible más cercana a menos de 11 m. Línea de mira roja cuando hay objetivo fijado.
- [x] **Proporciones táctiles:** palancas y botones medidos con el lado corto de la pantalla (iguales en cualquier teléfono); botones E, R y ARMA en arco sobre la palanca derecha; pausa arriba a la izquierda. En táctil, salud y escudo suben arriba a la izquierda y munición y ranuras van abajo al centro (`hud.set_touch_layout`). Interfaz ×1,3 en el teléfono (`Settings.ui_scale`, `content_scale_factor`).
- [x] **Menú nuevo:** dos columnas (título | tarjeta con la página), botones más grandes, tarjetas de mapa con franja de color y descripción, controles explicados para táctil, opción «Disparo automático»; sin «Salir» ni «Pantalla completa» en el teléfono.
- [x] **Mapa 2 · Aldea anegada** (5 zonas: Plaza 0, Arrozal inundado 750, Molino anegado 1000, Muelle de pescadores 1250, Iglesia hundida 1500): casas sobre pilotes, molino con rueda que gira, secaderos de redes, muelles y botes, iglesia hundida con tumbas; lluvia con sonido; **agua poco honda que frena a todos ×0,6** (`world.slow_factor`), lago profundo que bloquea; juncos.
- [x] **Mapa 3 · Minas de ceniza** (5 zonas: Boca de la mina 0, Galería de vagonetas 750, Sala del generador 1000, Pozo de ceniza 1250, Veta profunda 1500): paredes de roca en lugar de bosque, túneles con entibado (postes y vigas) y vías con traviesas, vagonetas con carbón, bidones con fuego, pozo de brasas, cristales de ceniza, ceniza y brasas que caen. **Generador** (1000): sin encenderlo, las bombillas están apagadas y la curación y los cajones de munición del mapa no funcionan («Sin energía»); al encenderlo hay más luz y suena el motor.
- [x] Los 3 mapas se eligen en el menú (`world.map_id`, variable estática). Cada mapa tiene sus colores de suelo, follaje, cielo, niebla, luz y tinte por zona.
- [x] **Gráficos y optimización:** suelo en 36 losas de 45 m (recorte por cámara y, en el teléfono, cada losa recibe solo sus luces cercanas); en el teléfono el 3D se dibuja al 75 % (la interfaz sigue nítida); calidad baja: sombra de luna de una cascada, más exposición y luz ambiente (sin niebla volumétrica la escena quedaba muy oscura); charcos menos negros; agua poco honda de color turbio.
- [x] Verificado: prueba de humo de los 3 mapas **48/48** (zonas, puertas, armas de pared, celdas por zona, puntos de aparición alcanzables, agua que frena, generador y «sin energía», enemigos en la ronda 1); prueba de puntería **3/3**; capturas con ventana en Forward+ y en el renderizador del teléfono (calidad baja, táctil); 60 FPS con V-Sync en PC. Exportados `build/v0.4a5.exe` (109 347 096 bytes) y `build/v0.4a5.apk` (28 461 920 bytes, firma de depuración verificada).
- Pendiente de los mapas 2 y 3 (brief-04): jefes, enemigos propios de cada mapa, puentes que se pueden cortar, y que el generador también controle la Forja y los Brebajes (aún no existen; llegan en 0.4c-0.4e).
- Pruebas: los guiones de prueba quedaron en `build/pruebas/tmp_test/` (fuera del proyecto para que no entren en la exportación). Con `-- --tactil --baja` se prueba en PC como en el teléfono.

## 0.4a4 · detalle (pedido de Leonardo, 2026-12-13/14)
- [x] **Estilo «pintado + realista»** (inspiración: aspecto dibujado de Minigore; nada copiado):
  - `shaders/ink.gdshader`: pase de pantalla en un QuadMesh hijo de la cámara (`main._setup_ink`, `render_priority -100` para que fuego y carteles vayan encima): contorno de tinta por profundidad (laplaciano relativo), luz en 4 bandas mezclada al 32 %, saturación ×1,18 y tinte por zona (`world.ZONE_TINTS`, lo interpola `main._update_camera`).
  - `ground.gdshader`: suelo pintado desde `layout_tex` (textura N×N generada en `world._ground_layout`: R tierra de sendero, G hierba de claro, B hojarasca, A grava de carretera) + barro alrededor del estanque y charcos solo en tierra.
  - `world._details()`: hierba, helechos, setas luminosas (cian/naranja), tocones, ramas y piedras en MultiMesh por bloques de 70 m, sin colisión. `_lanterns()`: faroles cada ~14 m en los senderos (con luz solo en calidad alta). `_fireflies()`: luciérnagas por claro (solo calidad alta).
  - Árboles: pino alto, pino ancho y árbol seco (`_multimesh_xf` para ramas); tono por árbol en `foliage.gdshader` (`tree_var` sale de la posición de la instancia).
- [x] **Controles táctiles** (`scripts/touch.gd`): palanca izquierda flotante (moverse; al fondo corre), palanca derecha (apunta; pasado el 35 % dispara), botones E, R, ARMA y pausa. Se activan en Android o en PC con `-- --tactil`. `player.touch_mode` / `touch_aim`.
- [x] **APK de prueba privado** (decisión de Leonardo: venta solo en PC). Renderizador `mobile` en Android, compresión ETC2/ASTC, horizontal, calidad baja por defecto (`Settings.is_mobile()`), preajuste «Android» (arm64, `com.lsdj.juegoshooter`, firma de depuración).
- [x] Verificado: 0 errores headless; prueba táctil con ventana 13/13 (palancas, botones, ronda sin criaturas en el bosque); 68-125 FPS en PC. Exportados `build/v0.4a4.exe` y `build/v0.4a4.apk` (28,4 MB).
- Nota para pruebas: en `--headless` los toques simulados con `Input.parse_input_event` no llegan; probar los controles táctiles con ventana.

## 0.4a3 · detalle (pedido de Leonardo tras probar v0.4a2, 2026-12-13)
- [x] **Enemigos atascados entre muros** (no se podían matar). Causas: aparecían con un desvío de hasta 1,5 m que a veces los metía en el muro del bosque; la cabaña y la capilla son huecas pero la rejilla las marcaba enteras como bloqueadas (una criatura empujada adentro quedaba sin ruta). Arreglo: aparecen en la 2.ª fila desde el borde y el desvío solo se aplica sobre suelo libre; cabaña, capilla y torre bloquean solo sus muros/patas (`_block_wall`); vigilante en `enemy._watch_stuck`: sin ruta 1,5 s → `world.rescue_point()` (celda libre más cercana o punto de aparición); sin moverse 1,5 m en 4 s → `world.flow_step(pos, 2)`.
- [x] **Mapa ×3 de área:** todo el trazado se multiplica por `S = 1,75` (`HALF` 105, `N` 140). Los datos siguen en unidades de diseño (`CLEARINGS`, `PATHS`, posiciones con `_p(x, z)`) y se escalan en `_scale_layout()` → `clearings`, `paths`. Las estructuras conservan su tamaño. Área transitable: ~3 200 → 12 190 m². Más elementos: 20 árboles en llamas, 60 rocas, 10 troncos, 28 tumbas, 80 puntos de botín, 35 puntos de aparición; un cobertizo y una carretilla más en el Claro.
- [x] **Brasas −12 %:** `main.MONEY_RATE = 0.88` en `add_money()` (devuelve lo sumado). Impacto 9, baja 53, crítico +18, ronda 44×n, cajas 18-53. Los precios no cambian.
- [x] **Optimización:** campo de flujo solo si el jugador cambia de celda o se abre una zona; lista de enemigos en caché por cuadro (`world.enemy_list()`); bosque en bloques de 35 m (recorte por cámara), arbustos sin sombra; SSIL apagado, SSR 32 pasos, sombras de luna a 45 m, niebla volumétrica a 50 m, 4 luces de fuego con sombra (antes 5).
- [x] Corte hacia la cámara en `foliage`/`bark`: las copas entre el jugador y el borde inferior de la pantalla se aclaran (los troncos bajos quedan). Más luz en claros (1,7) y ambiente (0,85).
- [x] Verificado y exportado a `build/v0.4a3.exe`.

## Verificación de 0.4a3 (2026-12-13)
- Headless (menú y partida, 600 cuadros): 0 errores.
- Prueba de humo `--fixed-fps 60` (28 comprobaciones, **0 fallos**): las de 0.4a2 con coordenadas escaladas + área ≥ 8 500 m², baja paga 53, criatura metida en el bosque que se recoloca sola, ninguna criatura dentro del bosque durante 50 s de ronda.
- Con ventana (RTX 2050, 1600×900, sin V-Sync): 74-131 FPS según el sitio (v0.4a2: 63-69) con el triple de mapa.
- `build/v0.4a3.exe` (109 279 568 bytes).

## 0.4a2 · detalle (hecho 2026-12-13)
- [x] Mapa ramificado: 6 claros irregulares + 7 senderos curvos; el resto es bosque cerrado (972 árboles y 503 arbustos con MultiMesh). 8 zonas: las 7 del plan + **Atajo del bosque** (750, Campamento ↔ Carretera; tiene puerta en sus dos extremos)
- [x] 8 puertas de pago con dos carteles (uno a cada lado); al pagar se abren todas las puertas de esa zona
- [x] Estructuras hechas por código: chozas, fogata, carretilla, aserradero, torre de vigilancia, muelle, bote, auto hundido, 4 autos (uno quemado), gasolinera, cabaña, cobertizo, capilla y 16 tumbas
- [x] Compras en estructuras (33 en total): armas de pared (Escopeta 500, Subfusil 1000, Rifle 1200), cajones de munición 600, estación de curación 500, maleteros 250 y cajas registrables gratis (E, 1,5 s); maletero, curación y cajas: una vez por ronda
- [x] Golpe crítico: 8 % + 2 % por rareza, daño ×2, una tirada por disparo, número naranja «¡CRÍTICO!», sonido `crit`, +20 Brasas si la baja es por crítico
- [x] Navegación de enemigos: campo de flujo en rejilla (ver notas)
- [x] Árboles que tapan al jugador se desvanecen (tramado) y labels de compra solo a menos de 16 m
- [x] Más luz: ambiente 0,7, luna 0,5 y una luz azulada sobre cada claro
- [x] Verificado y exportado a `build/v0.4a2.exe`

## Verificación de 0.4a2 (2026-12-13)
- Headless (menú y partida, 600 cuadros): 0 errores de script y de shader.
- Prueba de humo con `--fixed-fps 60` (24 comprobaciones): zonas y puertas, bosque cerrado entre zonas, el flujo no entra en zonas cerradas, conectividad (9 de 1432 celdas sin ruta, rincones), todos los spawns con ruta, las 33 compras alcanzables, tasa de crítico (8,1 % común y 15,8 % legendario en 3000 disparos), puertas, curación y maletero una vez por ronda, cajón de munición, registrar caja, enemigos que llegan al Campamento por el Sendero y ninguno dentro del bosque, pausa, fin de partida y menú. **0 fallos.**
- Con ventana (RTX 2050, 1600×900, sin V-Sync): 63-69 FPS (v0.4a: 89). El coste viene sobre todo del bosque denso; reducir en 0.4e si hace falta.
- `build/v0.4a2.exe` (109 274 400 bytes). Igual que v0.4a, Windows puede bloquearlo por ser un .exe sin firmar.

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
- **Mapa (0.4a2/0.4a3, `world.gd`):** rejilla de `CELL` 1,5 m, `N` 140 sobre [-105, 105] (escala `S` 1,75; coordenadas de diseño ×S con `_p()`). `CLEARINGS` y `PATHS` definen lo caminable (`walk`); `cell_zone` da la zona de cada celda (el primer elemento que la contiene gana, por eso importa el orden de `PATHS`). `blocked` marca celdas ocupadas por estructuras (`_block`, `_block_box`). `zone_of(pos)` devuelve -1 en el bosque. `passable(c)` = caminable, no bloqueada y zona abierta.
- **Zonas:** `ZONES` (0 Claro, 1 Sendero, 2 Campamento, 3 Orilla, 4 Carretera, 5 Cabaña, 6 Cementerio, 7 Atajo), `zone_open[]`, `open_zone(k)`. `GATES` = [sendero, en qué extremo, zona que abre].
- **Navegación:** campo de flujo. `world.flow_target` = jugador; cada 0,2 s `compute_flow()` hace un BFS desde su celda. El enemigo llama a `world.flow_dir(pos)` (vecino de 8 con menor distancia, sin cortar esquinas) cuando está a más de 2,5 m. Se eligió en vez de NavigationAgent3D porque las zonas se abren durante la partida y hay hasta 24 enemigos. Si hay un muro entre enemigo y jugador, no golpea (`_clear_to_target`).
- **Compras:** `world.buyables` con `type`: `door`, `wall`, `ammo`, `heal`, `trunk`, `search`. El jugador calcula `nearest_buy`; E llama a `main.try_buy(b)` (`search` inicia `player.start_search`, que termina en `main.finish_search`). «Una vez por ronda» = `b["used"] == wave`. Las etiquetas se ven a menos de 16 m (`world._labels`).
- **Crítico:** `Items.crit_chance(rarity)`, `CRIT_MULT`; tirada en `player._shoot`, marca `enemy.last_crit`; `main.damage_number(pos, dmg, crit)`.
- **Desvanecido de árboles:** uniform global `player_pos` (declarado en `project.godot [shader_globals]`, se actualiza en `main._update_camera`). `foliage.gdshader` y `bark.gdshader` descartan con tramado Bayer lo que está cerca de la línea cámara → jugador.
- **Dinero:** `main.money` / `main.add_money(n)`. Impacto +10 en `player._shoot`; baja +60 (+20 si es crítico); ronda +50×n.
- **Rondas:** `main.enemies_for_round`, `hp_mult_for_round`, `speed_mult_for_round` (`SPEED_CURVE`).
- **Armas:** se compran; ya no salen del suelo ni de los enemigos. `main._random_weapon()` queda para el Relicario (0.4c). La pistola usa `"infinite": true`.
- **Troncos:** `world._one_log(p, rot_y)` los pone y bloquea su caja en la rejilla; en el Sendero van alineados con el camino. **0.4b** debe marcarlos como saltables (que el jugador los pase saltando) sin abrirlos para el flujo de los enemigos, o darles un rodeo.
- **Sonidos:** `buy`, `door`, `crit` (en `sfx.gd`).

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

