---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-13
descripcion: Estado del shooter: v0.4a4 (estilo pintado + realista, controles táctiles y APK de prueba) verificada y exportada; sigue 0.4b.
---
# Juego shooter · estado actual

## Dónde estamos
- **Modo supervivencia** aprobado por Leonardo (aparte de la historia). Plan: `docs/brief-04.md`. **Lista de avance por fases: `docs/avance-04.md`** (leer antes de tocar `game3d/`).
- **v0.4a hecha** (`game3d/`, Godot 4.7.2 Forward+): menú principal con selector de mapa y opciones, pausa y fin de partida con botones, Brasas (dinero), 5 zonas con puertas de pago, 3 armas de pared, pistola inicial infinita, curva de velocidad de enemigos (55 % → 100 % en la ronda 6), rondas nuevas. Verificada (0 errores; prueba de humo con 22 comprobaciones y 0 fallos) y exportada a `build/v0.4a.exe`.
- **v0.4a2 hecha** (pedido de Leonardo): mapa ramificado de 8 zonas (claros unidos por senderos curvos, bosque cerrado entre ellos), estructuras hechas por código (chozas, autos, aserradero, gasolinera, cabaña, capilla…), 33 compras en estructuras (armas de pared, munición, curación, maleteros, cajas registrables), golpe crítico (8 % + 2 % por rareza, ×2) y navegación de enemigos por campo de flujo. Los árboles que tapan al jugador se desvanecen. Verificada (0 errores; prueba de humo con 24 comprobaciones y 0 fallos; 63-69 FPS con ventana) y exportada a `build/v0.4a2.exe`.
- **v0.4a3 hecha** (pedido de Leonardo tras probar v0.4a2): enemigos que se atascaban entre muros (y no se podían matar) ya no quedan atrapados; mapa con el triple de área (escala 1,75 por lado); Brasas ganadas −12 %; optimización (74-131 FPS con ventana, antes 63-69). Prueba de humo 28/28. Exportada a `build/v0.4a3.exe`.
- **v0.4a4 hecha:** estilo «pintado + realista» (contorno de tinta, suelo pintado según el mapa, hierba, setas, faroles, luciérnagas, 3 tipos de árbol, color por zona), controles táctiles y **APK de prueba privado** `build/v0.4a4.apk` (28 MB). Compartido por Tailscale solo dentro de la red de Leonardo: `https://leonardo.tailbb8797.ts.net/v0.4a4.apk` (funciona mientras la PC esté encendida y el servidor local activo).
- Aviso: el Control inteligente de aplicaciones de Windows bloqueó la ejecución de `v0.4a.exe` en esta PC (.exe nuevo sin firmar); puede pasar lo mismo con `v0.4a2.exe`.
- **GitHub (privado):** https://github.com/L-S-DJ/juego-shooter (rama `main`). Colaborador invitado: cremita222 (escritura; debe aceptar la invitación). `build/` no se sube (los .exe pasan de 100 MB).
- v0.1–v0.3 siguen en `build/`. Nombre del juego: por definir. Venta solo en PC; el APK es una prueba privada.

## Entregas vigentes
- `game/` · 2D (v0.1–v0.2); `game3d/` · 3D (v0.4a4); `build/` · v0.1 … v0.4a3, v0.4a4 (.exe y .apk)
- `docs/brief-01` a `brief-04`, `docs/balance-02.md`, `docs/avance-04.md`
- `docs/00` a `03` · historia (borrador no aprobado), GDD, marketing, monetización

## Pendientes
1. Leonardo: probar el APK en el teléfono (controles, FPS, aspecto) y `build/v0.4a4.exe` en PC.
2. Fase **0.4b**: salto y salto ágil (los troncos del Sendero serán saltables).
3. Fases 0.4c a 0.4e; después mapas 2 y 3 (v0.5, v0.6).
4. Historia (sesión aparte), GDD, marketing, precios de DLC; acceso anticipado al llegar a Steam.

## Siguiente paso
Leonardo prueba v0.4a4 (PC y teléfono); con su visto bueno, fase 0.4b (salto).

## Relacionado
- [[juego-shooter/docs/avance-04|Avance v0.4]] · [[juego-shooter/bitacora|Bitácora]] · [[_agentes/TABLERO|Tablero]] · [[_conocimiento/godot-verificar-headless-y-prueba-de-humo|Verificar Godot]]

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/_indice|juego-shooter]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

