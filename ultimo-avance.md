---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-13
descripcion: Estado del shooter: v0.4a (modo supervivencia con menú, Brasas, zonas y armas de pared) verificada y exportada; sigue 0.4b.
---
# Juego shooter · estado actual

## Dónde estamos
- **Modo supervivencia** aprobado por Leonardo (aparte de la historia). Plan: `docs/brief-04.md`. **Lista de avance por fases: `docs/avance-04.md`** (leer antes de tocar `game3d/`).
- **v0.4a hecha** (`game3d/`, Godot 4.7.2 Forward+): menú principal con selector de mapa y opciones, pausa y fin de partida con botones, Brasas (dinero), 5 zonas con puertas de pago, 3 armas de pared, pistola inicial infinita, curva de velocidad de enemigos (55 % → 100 % en la ronda 6), rondas nuevas. Verificada (0 errores; prueba de humo con 22 comprobaciones y 0 fallos) y exportada a `build/v0.4a.exe`.
- Aviso: el Control inteligente de aplicaciones de Windows bloqueó la ejecución de `v0.4a.exe` en esta PC (.exe nuevo sin firmar).
- **GitHub (privado):** https://github.com/L-S-DJ/juego-shooter (rama `main`). Colaborador invitado: cremita222 (escritura; debe aceptar la invitación). `build/` no se sube (los .exe pasan de 100 MB).
- v0.1–v0.3 siguen en `build/`. Nombre del juego: por definir. Móvil descartado.

## Entregas vigentes
- `game/` · 2D (v0.1–v0.2); `game3d/` · 3D (v0.4a); `build/` · v0.1, v0.2, v0.3, v0.4a
- `docs/brief-01` a `brief-04`, `docs/balance-02.md`, `docs/avance-04.md`
- `docs/00` a `03` · historia (borrador no aprobado), GDD, marketing, monetización

## Pendientes
1. Leonardo probó v0.4a (le agrada). Pidió cambios → plan **0.4a2** en `docs/avance-04.md`, esperando su OK.
2. Fase **0.4b**: salto y salto ágil (la navegación se adelanta a 0.4a2).
3. Fases 0.4c a 0.4e; después mapas 2 y 3 (v0.5, v0.6).
4. Historia (sesión aparte), GDD, marketing, precios de DLC; acceso anticipado al llegar a Steam.

## Siguiente paso
Con el OK de Leonardo, construir 0.4a2: mapa ramificado, estructuras, compras en estructuras, golpe crítico y navegación.

## Relacionado
- [[juego-shooter/docs/avance-04|Avance v0.4]] · [[juego-shooter/bitacora|Bitácora]] · [[_agentes/TABLERO|Tablero]] · [[_conocimiento/godot-verificar-headless-y-prueba-de-humo|Verificar Godot]]

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/_indice|juego-shooter]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

