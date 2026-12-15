---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-14
descripcion: Historia de juego-shooter; la entrada más nueva arriba. Solo se añade.
---
# juego-shooter · bitácora

Entrada nueva arriba. Estado actual: [[juego-shooter/ultimo-avance|último avance]].

## 2026-12-15 · claude-code (Opus 5.5) · traspaso
- Nota `docs/continuar.md` con estado, reglas vigentes, pruebas, mapa del código y plan de las siguientes etapas, para seguir desde otra sesión.

## 2026-12-14 19:20 · claude-code (Opus 5.5) · arreglo: balas que no daban al enemigo que se arrastra
- Causa: al arrastrarse el modelo queda tendido hacia delante, pero la colisión seguía de pie en su sitio. Ahora, sin las dos piernas, la colisión pasa a una caja que cubre el cuerpo tendido (alta hasta la altura de las balas). Prueba nueva 15/15 rayos; 26/26 y 60/60 siguen en verde.

## 2026-12-14 19:00 · claude-code (Opus 5.5) · v0.5a5 detalle del Carbonero y los jefes
- «Pasa a la siguiente etapa»: fase A5 (gratis; A4 requiere pago). Carbonero con casco y lámpara; la Madre con juncos, huevos y algas; el Capataz con casco, hombreras, cadenas y mazo. Pruebas en verde. Se juega con `build/jugar.cmd`.

## 2026-12-14 18:30 · claude-code (Opus 5.5) · v0.5a3 guía de estilo y modelos nuevos
- Pedido de Leonardo: avanzar las 2 versiones siguientes (A2 y A3) y una sola forma barata de jugar en PC.
- Siluetas flaco/bulbo/bruto, venas que laten, brillo por criatura, protagonista robot. `build/jugar.cmd` abre `game3d/` con Godot, sin exportar. Pruebas anteriores en verde.
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 17:45 · claude-code (Opus 5.5) · v0.5a1 no abría en PC
- Causa: el Control inteligente de aplicaciones de Windows bloqueó `v0.5a1.exe` (sin firma); `v0.4d.exe` sí abre. Solución: `build/v0.5a1.pck` + `build/jugar-v0.5a1.cmd` (abre el paquete con Godot instalado). Probado: abre bien.
- Leonardo: dejar de hacer APK por el momento.

## 2026-12-14 17:25 · claude-code (Opus 5.5) · v0.5a1 arte nuevo fase A1
- OK de Leonardo al plan brief-06 con las recomendaciones. Desmembramiento (Hueco, Ahogado), mecha por contacto de la Brasa, furia y roca del Coloso, piernas en todas las criaturas, opción «Sangre reducida». Inspiraciones añadidas a `CLAUDE.md`.
- Verificación: 26/26 + anteriores en verde. Export `v0.5a1.exe` y `v0.5a1.apk`, APK por Tailscale (solo red privada).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 16:45 · claude-code (Opus 5.5) · plan de arte nuevo (brief-06)
- Leonardo confirma que v0.4d funciona bien. Plan de la parte A por fases (A1 mecánicas, A2 guía de estilo, A3 modelos por código, A4 prueba con Meshy opcional, A5 resto); sin código, espera OK.

## 2026-12-14 16:30 · claude-code (Opus 5.5) · v0.4d energía, cercas y modo de prueba
- Pedido de Leonardo (el arte nuevo se deja para después): energía en los 3 mapas (las armas de pared fuera del inicio la necesitan), cercas eléctricas con interruptor, Cofre del núcleo con el Desintegrador (pide todo abierto y energía), mesa de armaduras (vida, escudo, velocidad, resistencia, regeneración) y modo de prueba (inmortal, Brasas infinitas, panel F1/PRUEBA).
- Verificación: 38/38 nuevas + 31/31, 21/21, 14/14, 60/60, puntería OK. Cerca encendida 59-61 FPS en PC. Export `v0.4d.exe` y `v0.4d.apk`, APK por Tailscale (solo red privada).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 15:45 · claude-code (Opus 5.5) · v0.4c aliados y mejoras de armas
- OK de Leonardo al plan brief-05 parte B: mesa de armero (5 mejoras, nivel de arma), munición especial (incendiaria, hielo, perforante), aliados tras cada jefe (4 papeles, inventario, derribado y levantar) y baliza de refuerzo (tope 5).
- Verificación: 31/31 nuevas + 21/21, 14/14, 3/3, 60/60. Export `v0.4c.exe` y `v0.4c.apk`, APK por Tailscale (solo red privada).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 11:55 · claude-code (Opus 5.5) · plan v0.5 (brief-05)
- Plan sin código: diagnóstico y 4 caminos para el arte (recomendado híbrido), dirección de enemigos (desmembramiento, bulbo con mecha por contacto, bruto con furia) y protagonista robot; feed de comunidad, cooperativo y mods en la hoja de ruta.
- Aliados (tras jefe y comprables, tope 5), mesa de armero y munición especial: planificados en fases 0.4c1-0.4c4; esperan OK de Leonardo.

## 2026-12-14 11:35 · claude-code (Opus 5.5) · v0.4a7 lista de mejoras de Leonardo
- Tirar objetos (botón TIRAR, tocar ranura), 5 armas nuevas, disparo automático solo al moverse, sin línea roja, fango de la Madre y pisotón del Capataz, sin lluvia, botín que caduca a las 2 rondas, micro secciones de 2000 a 10000, pasillos ×1,4, brillo y dificultad Fácil/Normal/Extremo.
- Verificación: 21/21, 60/60, 14/14, 3/3. Export `v0.4a7.exe` y `v0.4a7.apk`, APK por Tailscale (solo red privada).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 10:25 · claude-code (Opus 5.5) · v0.4a6 contenido de los mapas 2 y 3
- Pedido de Leonardo: «dale a los nuevos mapas». Se hizo lo pendiente del brief para los mapas 2 y 3 (los jefes de 2 y 3 no estaban diseñados: se definieron aquí y quedan como provisionales).
- Mapa 2: enemigo Ahogado, puentes que se cortan (300, se reparan cada ronda), jefe La Madre del pantano (invoca ahogados). Mapa 3: enemigo Carbonero (estalla), jefe El Capataz de ceniza (embiste). Barra de jefe en el HUD, +500 por jefe.
- Verificación: 14/14 contenido nuevo, 48/48 mapas. Export `v0.4a6.exe` y `v0.4a6.apk`, APK por Tailscale (solo red privada).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 01:45 · claude-code (Opus 5.5) · v0.4a5 disparo táctil, menú y mapas 2 y 3
- Pedido de Leonardo: «es difícil disparar en el APK», mejorar el menú y la proporción de los botones, construir los siguientes niveles, mejorar gráficos y optimizar.
- Disparo: ayuda de puntería (cono 40°, a la vista), disparo al tocar la palanca, repetición con armas semiautomáticas en táctil y disparo automático opcional (por defecto activado) a menos de 11 m.
- Menú en dos columnas y tarjetas de mapa; interfaz ×1,3 en el teléfono; botones táctiles medidos con el lado corto de la pantalla; HUD reubicado en táctil.
- Mapas 2 «Aldea anegada» (agua que frena, lluvia, pilotes, molino) y 3 «Minas de ceniza» (túneles, vías, vagonetas, generador que da luz, curación y munición). Se adelantaron de v0.5/v0.6; faltan jefes y enemigos propios.
- Optimización: suelo en losas, 3D al 75 % en el teléfono, sombra simple en calidad baja. Ajuste de brillo para el renderizador del teléfono.
- Verificación: 48/48 en los 3 mapas, 3/3 puntería, capturas Forward+ y mobile. Export: `v0.4a5.exe` y `v0.4a5.apk` (firmado, verificado), compartido por Tailscale (solo red privada).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-14 01:06 · claude-code (Opus 5.5) · v0.4a4 estilo pintado, táctil y APK
- Pedido de Leonardo: mejora gráfica «estilo Minigore de dibujo mezclado con realismo» y APK para Android compartido por Tailscale.
- Gráficos: pase de tinta + bandas + tinte por zona, suelo pintado desde la rejilla, detalle (hierba, helechos, setas, tocones, ramas, piedras), faroles, luciérnagas, 3 tipos de árbol con tono por árbol.
- Móvil: controles táctiles propios (`touch.gd`), renderizador mobile, calidad baja por defecto. Decisión de Leonardo: venta solo en PC; el APK es prueba privada (regla actualizada en `CLAUDE.md`).
- Herramientas instaladas con OK de Leonardo (licencia de Google aceptada): JDK 17 portátil en `AppData/Local/Android/jdk`, Android SDK (cmdline-tools, build-tools 35, platform-tools, android-35) en `AppData/Local/Android/Sdk`, llave de depuración en `AppData/Roaming/Godot/keystores`. El instalador MSI de Java se quedó esperando permiso de administrador: se usó el .zip portátil.
- Verificación: 0 errores; prueba táctil con ventana 13/13; 68-125 FPS en PC. Export: `v0.4a4.exe` y `v0.4a4.apk` (28 416 864 bytes, firmado y verificado). No hizo falta compilar en GitHub.
- Tailscale: `serve` de carpeta pide administrador → servidor local en 127.0.0.1:8765 + `tailscale serve` como proxy (solo red privada, sin funnel).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-13 13:20 · claude-code (Opus 5.5) · v0.4a3 atascos, mapa ×3, Brasas −12 %, optimización
- Pedido de Leonardo tras probar v0.4a2: enemigos que se quedan entre muros y no se pueden matar; mapa inicial al triple; −12 % de dinero; optimizar.
- Interpretación: «mapa inicial» = el mapa 1 completo, triple de **área** (escala 1,75 por lado); las estructuras no cambian de tamaño.
- Causas del atasco: desvío de aparición que metía criaturas en el muro del bosque; cabaña y capilla huecas marcadas como macizas en la rejilla. Arreglo: aparición en suelo libre, bloqueo solo de muros y vigilante que recoloca a la criatura sin ruta o trabada.
- Brasas ×0,88 en `add_money()`. Optimización: flujo solo al cambiar de celda, caché de enemigos, bosque en bloques, ajustes de SSIL/SSR/sombras/niebla. Corte de copas hacia la cámara.
- Verificación: 0 errores headless; prueba de humo 28/28; 74-131 FPS con ventana (antes 63-69). Export: `build/v0.4a3.exe` (109 279 568 bytes).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-13 13:01 · claude-code (Opus 5.5) · v0.4a2 mapa ramificado
- Leonardo dio el OK al plan 0.4a2 con los valores recomendados.
- `world.gd` rehecho: rejilla de 1,5 m, 6 claros + 7 senderos curvos, 8 zonas (se añadió «Atajo del bosque» 750), 8 puertas, bosque cerrado con MultiMesh (972 árboles), estructuras por código y 33 compras. Navegación por campo de flujo (BFS cada 0,2 s) en vez de NavigationAgent3D.
- Golpe crítico (`items.gd`, `player.gd`, `main.gd`), compras nuevas (munición, curación, maletero, registrar) en `main.gd`/`player.gd`/`hud.gd`, sonidos `buy`/`door`/`crit`.
- Problemas encontrados y resueltos: celdas del bosque contaban como zona 0; spawns sin ruta (filtro por alcanzables); troncos que cerraban el Sendero; árboles que tapaban al jugador (desvanecido con uniform global `player_pos`); escena muy oscura (más luz); etiquetas cortadas.
- Verificación: 0 errores headless; prueba de humo (24 comprobaciones) 0 fallos; 63-69 FPS con ventana (antes 89). Export: `build/v0.4a2.exe` (109 274 400 bytes).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-13 13:00 · claude-code (Opus 5.5) · subida a GitHub
- Pedido de Leonardo: subir el proyecto a GitHub e invitar a cremita222.
- Repo **privado** `L-S-DJ/juego-shooter` (rama `main`), 102 archivos. Autor del commit con correo noreply. `.gitignore`: `build/` (exe de 104 MB, sobre el límite de 100 MB), `.godot/`, `.claude/`, `.ccgui/`. Revisado: sin llaves ni tokens.
- Invitación enviada a cremita222 con permiso de escritura (pendiente de que la acepte).

## 2026-12-13 12:40 · claude-code (Opus 5.5) · plan 0.4a2
- Leonardo probó v0.4a: le agrada. Pide mapa con ramificaciones, estructuras (chozas, autos), golpe crítico y compras dentro de las estructuras.
- Plan 0.4a2 escrito en `docs/avance-04.md` (7 zonas en árbol con un atajo, navegación adelantada de 0.4b, 4 tipos de compra, crítico 8 % + 2 % por rareza, ×2). Sin código: espera OK.

## 2026-12-13 · claude-code (Opus 5.5) · decisión de inspiración
- Leonardo: Call of Duty (modo zombis) y Minigore 2 son inspiración; no se añaden a las marcas prohibidas. Registrado en `CLAUDE.md`, `brief-04`, `avance-04` y `decisiones/decision-shooter-inspiracion-cod-minigore.md`.

## 2026-12-13 12:05 · claude-code (Opus 5.5) · v0.4a modo supervivencia + menú
- Leonardo eligió **modo supervivencia** y pidió empezar por 0.4a con un menú y una lista de avance para otros agentes.
- Creado `docs/avance-04.md` (lista por fases y notas técnicas).
- Código (`game3d/`): `menu.gd` + `scenes/menu.tscn` (escena de inicio), `settings.gd` (opciones guardadas); cambios en `world.gd` (5 zonas, empalizadas con MultiMesh, puertas, armas de pared, cabaña, tumbas, rutas por puertas, calidad baja), `main.gd` (Brasas, compras, rondas, spawns por zona, menú), `enemy.gd` (velocidad por ronda, despertar, rutas, no golpea a través de muros), `player.gd` (pistola infinita, +10 por impacto, compras con E), `hud.gd` (Brasas, avisos, pausa y fin con botones), `items.gd` (pistola), `sfx.gd` (sonidos de compra y puerta).
- Errores encontrados al compilar: 2 de tipado en `world.gd` (variables inferidas de un Array sin tipo) → tipo explícito `Vector3`.
- Verificación: 0 errores headless; prueba de humo con 22 comprobaciones y 0 fallos; con ventana sin errores, unos 89 FPS sin V-Sync; capturas revisadas (se añadió luz a las puertas). Export: `build/v0.4a.exe` (109 249 696 bytes); Windows bloqueó ejecutarlo (Control inteligente de aplicaciones).
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-13 · claude-code (Opus 5.5) · plan de v0.4
- Pedido de Leonardo (aprobó v0.3): planificar la siguiente versión en el estilo de modo zombis por rondas, solo plan, sin código.
- Creado `docs/brief-04.md`: 3 mapas con zonas que se compran, rondas sin fin con ronda especial y jefe, 5 enemigos nuevos, dinero «Brasas», Relicario (caja de armas), Forja, 6 Brebajes, 5 Reliquias, salto y salto ágil, curva de velocidad (55 % en la ronda 1 → 100 % en la 6), 7 fases.
- Nombres propios; recomendación de añadir Call of Duty / Black Ops a las marcas prohibidas.

## 2026-12-13 10:05 · claude-code (Opus 5.5) · v0.3 compilada y exportada
- Importación y ejecución headless (600 cuadros) con Godot 4.7.2: **0 errores** de script y de shader. No hizo falta corregir código.
- Ejecución con ventana (20 s, Vulkan Forward+, RTX 2050): 0 errores de render o de shader; 60 FPS con V-Sync y unos 109 FPS (9,2 ms) sin V-Sync. Un bajón a 24 FPS en el arranque (compilación de shaders).
- Prueba de humo temporal (disparo, movimiento, cambio de ranura, recarga, recoger, soltar, inventario, muertes de enemigos, muerte del jugador y reinicio): sin errores. El script temporal se borró.
- Exportado `build/v0.3.exe` (109 218 808 bytes) y probado: arranca y cierra con código 0.
- Avisos pendientes (inofensivos, al salir): «ObjectDB instances leaked» y «7 RIDs of type Texture leaked».
- Riesgos de rendimiento: niebla volumétrica + FogVolumes, SSR, SSAO, TAA y glow a la vez; 14 luces de fuego (6 con sombra) más la luna con sombra; unos 200 árboles como nodos sueltos (sin MultiMesh); un GPUParticles3D nuevo por cada impacto (la escopeta crea varios por disparo); tirones por compilación de shaders al arrancar.
- Costo: una sesión de Claude Code, sin gastos externos.

## 2026-12-13 · claude-code · v0.3 Bosque tenebroso
- Pedido de Leonardo: segunda versión con el primer mapa en un bosque tenebroso, con libertad para elegir motor.
- Decisión: Godot 4.7 Forward+ en un proyecto nuevo, `game3d/` (3D con cámara cenital). Three.js y Unreal se descartaron (ver `docs/brief-03.md`).
- Construido: niebla volumétrica + FogVolumes, 14 árboles en llamas, SSR + sonda de reflejo, shaders de suelo, corteza, follaje y agua, 3 enemigos, 3 armas con 5 rarezas, 4 consumibles, botín, oleadas, HUD completo, inventario de 5 ranuras y audio sintetizado.
- Límite: la sesión no podía ejecutar Godot ni usar la red, así que el código **no está compilado**. Se dejó `game3d/verificar-y-exportar.cmd`.
- `game/` no se tocó.

## 2026-12-04 · claude-desktop · creación
- Se crea la bitácora y el primer `ultimo-avance.md`, armado con `CLAUDE.md`, reportes y archivos recientes.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/_indice|juego-shooter]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

