---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-15
descripcion: Guía de traspaso para seguir el modo supervivencia (game3d) desde otra sesión: estado, cómo jugar y probar, reglas vigentes y plan de las siguientes etapas.
---
# Continuar desde otra sesión

Lea primero esta nota. Después lea [[juego-shooter/ultimo-avance|último avance]] y el detalle de cada versión en [[juego-shooter/docs/avance-04|avance-04]].

## Estado (2026-12-15)
- Versión actual: **v0.5a5** en `game3d/` (Godot 4.7.2, Forward+). Escena de inicio: `scenes/menu.tscn`.
- Último arreglo: el enemigo que se arrastra ya recibe las balas en todo el cuerpo.
- **Arte por código terminado** (plan [[juego-shooter/docs/brief-06|brief-06]]):

  | Fase | Contenido |
  |---|---|
  | A1 | Desmembramiento, mecha de la Brasa, furia y roca del Coloso |
  | A2 | Guía de estilo |
  | A3 | Modelos nuevos y protagonista robot |
  | A5 | Detalle del Carbonero y de los jefes |

- Pendiente: Leonardo prueba v0.5a5.

## Reglas vigentes (decisiones de Leonardo)

| Regla | Detalle |
|---|---|
| Sin APK por ahora | Solo versión de PC. No exportar Android ni compartir por Tailscale |
| Jugar en PC | `build/jugar.cmd`: abre el código actual de `game3d/` con el Godot instalado. No exportar `.exe`, porque el Control inteligente de aplicaciones de Windows bloquea los `.exe` nuevos sin firma |
| Ahorrar tokens | No exportar ni hacer capturas de más; una captura de control por cambio visual |
| Inspiración, no copia | Lista completa en el `CLAUDE.md` del proyecto (incluye Dead Space, Left 4 Dead, Minecraft y Tesla) |
| Pagos | A4 (Meshy) solo con aprobación de pago de Leonardo |
| Código | Edición local en `game3d/` autorizada. `game/` (2D) no se toca |

## Cómo probar
- **Pruebas guardadas:** están en `build/pruebas/tmp_test/` (`smoke_*.gd`, `shots_*.gd`).
  - Antes de correrlas, cópielas a `game3d/tmp_test/`.
  - Al terminar, devuélvalas a `build/pruebas/` y borre `game3d/tmp_test` (no se sube).
- **Comando sin ventana** (ejecútelo desde `game3d/`, un comando por vez):
  `"C:/Users/lykcu/Godot/Godot_v4.7.2-stable_win64_console.exe" --headless --fixed-fps 60 --path . -s tmp_test/smoke_X.gd`
- **Resultados esperados:**

  | Prueba | Resultado |
  |---|---|
  | `smoke_crawl` | 15/15 |
  | `smoke_a1` | 26/26 |
  | `smoke_maps` | 60/60 |
  | `smoke_d` | 38/38 |
  | `smoke_c` | 31/31 |
  | `smoke_a7` | 21/21 |
  | `smoke_new` | 14/14 |
  | `smoke_aim` | 0 fallos |

- **Capturas con ventana:** el mismo comando con `Godot_v4.7.2-stable_win64.exe --path . --resolution 1600x900 -s tmp_test/shots_X.gd`. Las imágenes quedan en `tmp_test/shots/`.
- En las pruebas se puede usar el modo de prueba: `main.gd` → `static var test_mode`.

## Mapa del código (game3d/scripts)

| Archivo | Qué contiene |
|---|---|
| `main.gd` | Rondas, Brasas, tiendas, jefes, aliados, fango y roca, modo de prueba (F1) |
| `world.gd` | 3 mapas por código, zonas y puertas, compras (`buyables`), energía, cercas, micro secciones, campo de flujo |
| `enemy.gd` | Tipos (`TYPES`), siluetas (`FORM`), desmembramiento (`limb_hit` y `sever`), Brasa, Coloso, jefes, estados |
| `player.gd` | Robot, disparo (llama a `limb_hit` antes de `take_damage`), armadura, inventario |
| `items.gd` | Armas, mejoras (`MODS`), armaduras (`ARMOR`), munición especial |
| `ally.gd` | Aliados |
| `hud.gd`, `menu.gd`, `touch.gd`, `settings.gd`, `sfx.gd` | Interfaz, opciones (incluye «Sangre reducida») y sonidos |

## Plan de las siguientes etapas (orden recomendado)

| Etapa | Qué incluye | Notas |
|---|---|---|
| **0.4b · Salto** | Salto (Espacio) y salto ágil. Los troncos del Sendero se pueden saltar. Esquivar el fango, los pisotones y las rocas | Los troncos los crea `world._one_log`. Deben seguir bloqueando a los enemigos (o darles un rodeo) |
| **Jefe del mapa 1 · El Guardabosques** | Silueta «bruto» o «flaco» con detalle propio. Ataque especial: por ejemplo, raíces que salen del suelo con aviso. Ronda 10 y cada 10, como los otros jefes | Al morir da un aliado y un arma, igual que los demás jefes |
| **A4 · Meshy** (opcional) | Un Hueco generado con IA para comparar con el modelo actual | Requiere aprobación de pago. Steam pide declarar el contenido hecho con IA |
| **0.4e · Rendimiento y ronda especial** | Ronda especial (niebla o apagón) y optimización | — |
| **Parte C de brief-05** | Feed de comunidad, cooperativo y mods | Solo plan, sin código |

## Cierre de cada sesión
1. Actualice estas notas:
   - `docs/avance-04.md`: sección nueva arriba;
   - `bitacora.md`: entrada nueva arriba;
   - `ultimo-avance.md`;
   - el estado en `CLAUDE.md`;
   - la fila en `_agentes/TABLERO.md`;
   - `_agentes/diario/AAAA-MM-DD.md`.
2. Ordene el vault desde la raíz de ClaV1.1:
   - ejecute `node _sistema/ordenar-vault.mjs --write`;
   - después ejecute `--check`, que debe dar 0 enlaces rotos.
3. Guarde y suba los cambios: `git add -A`, después commit, y por último `git push`.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

