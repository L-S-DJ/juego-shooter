---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-14
descripcion: Estado del shooter: v0.4c (aliados, mesa de armero, munición especial) verificada y exportada con APK de prueba; sigue 0.4b.
---
# Juego shooter · estado actual

## Dónde estamos
- **Modo supervivencia** aprobado por Leonardo (aparte de la historia). Plan: `docs/brief-04.md`. **Lista de avance por fases: `docs/avance-04.md`** (leer antes de tocar `game3d/`).
- **v0.4a hecha** (`game3d/`, Godot 4.7.2 Forward+): menú principal con selector de mapa y opciones, pausa y fin de partida con botones, Brasas (dinero), 5 zonas con puertas de pago, 3 armas de pared, pistola inicial infinita, curva de velocidad de enemigos (55 % → 100 % en la ronda 6), rondas nuevas. Verificada (0 errores; prueba de humo con 22 comprobaciones y 0 fallos) y exportada a `build/v0.4a.exe`.
- **v0.4a2 hecha** (pedido de Leonardo): mapa ramificado de 8 zonas (claros unidos por senderos curvos, bosque cerrado entre ellos), estructuras hechas por código (chozas, autos, aserradero, gasolinera, cabaña, capilla…), 33 compras en estructuras (armas de pared, munición, curación, maleteros, cajas registrables), golpe crítico (8 % + 2 % por rareza, ×2) y navegación de enemigos por campo de flujo. Los árboles que tapan al jugador se desvanecen. Verificada (0 errores; prueba de humo con 24 comprobaciones y 0 fallos; 63-69 FPS con ventana) y exportada a `build/v0.4a2.exe`.
- **v0.4a3 hecha** (pedido de Leonardo tras probar v0.4a2): enemigos que se atascaban entre muros (y no se podían matar) ya no quedan atrapados; mapa con el triple de área (escala 1,75 por lado); Brasas ganadas −12 %; optimización (74-131 FPS con ventana, antes 63-69). Prueba de humo 28/28. Exportada a `build/v0.4a3.exe`.
- **v0.4a4 hecha:** estilo «pintado + realista» (contorno de tinta, suelo pintado según el mapa, hierba, setas, faroles, luciérnagas, 3 tipos de árbol, color por zona), controles táctiles y **APK de prueba privado** `build/v0.4a4.apk` (28 MB). Compartido por Tailscale solo dentro de la red de Leonardo: `https://leonardo.tailbb8797.ts.net/v0.4a4.apk` (funciona mientras la PC esté encendida y el servidor local activo).
- **v0.4a5 hecha** (pedido de Leonardo tras probar el APK): disparo táctil fácil (ayuda de puntería, disparo al tocar la palanca y disparo automático opcional), menú nuevo con botones proporcionados, interfaz más grande en el teléfono, **mapa 2 «Aldea anegada»** (agua que frena, lluvia, casas sobre pilotes, molino) y **mapa 3 «Minas de ceniza»** (túneles, vías, vagonetas y generador que da luz, curación y munición), más optimización para el teléfono. Prueba de los 3 mapas 48/48 y de puntería 3/3. Exportada a `build/v0.4a5.exe` y `build/v0.4a5.apk`; APK por Tailscale (solo red privada): `https://leonardo.tailbb8797.ts.net/v0.4a5.apk` (o `http://leonardo.tailbb8797.ts.net:8080/v0.4a5.apk`).
- **v0.4a6 hecha** («dale a los nuevos mapas»): mapa 2 con enemigo **Ahogado**, **puentes que se cortan** (300 Brasas, se reparan cada ronda) y jefe **La Madre del pantano**; mapa 3 con enemigo **Carbonero** (estalla) y jefe **El Capataz de ceniza** (embiste). Jefes en la ronda 10 y cada 10, con barra de vida. Pruebas 14/14 y 48/48. `build/v0.4a6.exe` y `build/v0.4a6.apk`; APK por Tailscale: `https://leonardo.tailbb8797.ts.net/v0.4a6.apk` (el servidor local dura hasta 2 h por sesión).
- **v0.4a7 hecha** (lista de Leonardo): botón TIRAR y ranuras táctiles, 5 armas nuevas (revólver, escopeta automática, ametralladora, francotirador, lanzagranadas), disparo automático solo al moverse, sin línea roja, la Madre lanza fango y el Capataz da pisotones, sin lluvia, botín que caduca a las 2 rondas, **micro secciones** de 2000 a 10000 Brasas, pasillos más anchos, **brillo** y **dificultad** Fácil/Normal/Extremo. Pruebas 21/21, 60/60, 14/14, 3/3. `build/v0.4a7.exe` y `build/v0.4a7.apk`; APK: `https://leonardo.tailbb8797.ts.net/v0.4a7.apk` (servidor local hasta 2 h).
- Aviso: el Control inteligente de aplicaciones de Windows bloquea al azar los .exe nuevos sin firmar (pasó con `v0.4a.exe` y `v0.5a1.exe`). **Solución:** jugar con **`build/jugar.cmd`**, que abre el código actual de `game3d/` con el Godot instalado (sin exportar; Windows lo acepta).
- **v0.5a3 hecha** (fases A2 y A3): guía de estilo (brillo por criatura; siluetas flaco, bulbo y bruto), modelos nuevos por código con venas que laten, y **protagonista robot**. Se juega con `build/jugar.cmd` (sin .exe ni APK).
- **v0.5a5 hecha** (fase A5): detalles propios del Carbonero (casco y lámpara), La Madre del pantano (juncos, huevos, algas) y El Capataz de ceniza (casco, hombreras, cadenas, mazo).
- **APK en pausa** (pedido de Leonardo, 2026-12-14): por ahora solo se hace la versión de PC.
- **GitHub (privado):** https://github.com/L-S-DJ/juego-shooter (rama `main`). Colaborador invitado: cremita222 (escritura; debe aceptar la invitación). `build/` no se sube (los .exe pasan de 100 MB).
- v0.1–v0.3 siguen en `build/`. Nombre del juego: por definir. Venta solo en PC; el APK es una prueba privada.

- **v0.4c hecha** (plan `docs/brief-05.md`, parte B): **mesa de armero** en el claro inicial (5 mejoras y nivel de arma), **munición especial** (incendiaria, hielo, perforante) en micro secciones de 6000+, **aliados** tras cada jefe (Médico, Intendente, Guardián, Artillero; disparan solos, se curan, derribado y levantar con E) y **baliza de refuerzo** (4000 +1000, tope 5). Pruebas 31/31 y anteriores en verde. `build/v0.4c.exe` y `build/v0.4c.apk`; APK: `https://leonardo.tailbb8797.ts.net/v0.4c.apk` (servidor local hasta 2 h).
- **v0.4d hecha** (pedido de Leonardo; el arte nuevo queda para después): **energía** en los 3 mapas (generador; las armas de pared fuera del claro inicial, las cercas, la mesa de armaduras y el cofre la necesitan), **cercas eléctricas** (750, 25 s encendidas, 30 s de recarga), **Cofre del núcleo** (5000; pide todas las zonas abiertas y energía; da el **Desintegrador**, munición de energía explosiva), **mesa de armaduras** (vida, escudo, velocidad, resistencia, regeneración) y **modo de prueba** en el menú (inmortal, Brasas infinitas, panel con F1 o PRUEBA: saltar rondas, jefe, abrir todo, energía, aliado, munición). Pruebas 38/38 y anteriores en verde. `build/v0.4d.exe` y `build/v0.4d.apk`; APK: `https://leonardo.tailbb8797.ts.net/v0.4d.apk` (servidor local hasta 2 h).
- Leonardo confirmó que **v0.4d funciona bien** (2026-12-14). **Plan de arte nuevo** en `docs/brief-06.md` (fases A1-A5), aprobado.
- **v0.5a1 hecha** (fase A1): **desmembramiento** del Hueco y el Ahogado (sin piernas cojean o se arrastran, sin brazos pegan menos; piezas y sangre en el suelo), **Brasa** que estalla si se queda pegada 1,5 s, **Coloso** con furia bajo el 50 % y roca lanzada, opción «Sangre reducida». Prueba 26/26 y anteriores en verde. `build/v0.5a1.exe` y `build/v0.5a1.apk`; APK: `https://leonardo.tailbb8797.ts.net/v0.5a1.apk` (servidor local hasta 2 h).
- **Plan v0.5** (`docs/brief-05.md`): arte propio con desmembramiento, enemigos y protagonista nuevos, feed de comunidad, cooperativo y mods siguen como plan, sin código.

## Entregas vigentes
- `game/` · 2D (v0.1–v0.2); `game3d/` · 3D (**v0.5a5**, 3 mapas). Se juega con `build/jugar.cmd`.
- `build/` · v0.1 … v0.4d y v0.5a1 (.exe y .apk antiguos); pruebas en `build/pruebas/tmp_test/`.
- `docs/brief-01` a `brief-06`, `docs/balance-02.md`, `docs/avance-04.md`, **`docs/continuar.md`** (traspaso)
- `docs/00` a `03` · historia (borrador no aprobado), GDD, marketing, monetización

## Pendientes
1. Leonardo: probar v0.5a5 con `build/jugar.cmd` (modelos nuevos, robot, jefes, enemigo que se arrastra).
2. Fase **0.4b**: salto y salto ágil (los troncos del Sendero serán saltables).
3. Jefe del mapa 1, **El Guardabosques**.
4. A4 (Meshy) solo con aprobación de pago; 0.4e (ronda especial, rendimiento); parte C de brief-05 (comunidad, cooperativo, mods) como plan.
5. Historia (sesión aparte), GDD, marketing, precios de DLC; acceso anticipado al llegar a Steam.

## Siguiente paso
Para seguir desde otra sesión, leer **[[juego-shooter/docs/continuar|continuar]]** (estado, reglas, pruebas, mapa del código y plan). Con el visto bueno de Leonardo a v0.5a5: fase 0.4b (salto).

## Relacionado
- [[juego-shooter/docs/avance-04|Avance v0.4]] · [[juego-shooter/bitacora|Bitácora]] · [[_agentes/TABLERO|Tablero]] · [[_conocimiento/godot-verificar-headless-y-prueba-de-humo|Verificar Godot]]

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/_indice|juego-shooter]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

