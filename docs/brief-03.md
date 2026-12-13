---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-13
descripcion: Brief y ficha técnica de v0.3, primer mapa 3D "Bosque tenebroso" con niebla volumétrica, fuego, reflejos, HUD e inventario de 5 ranuras.
---
# v0.3 · Mapa 1 «Bosque tenebroso» (3D)

Proyecto nuevo en `game3d/` (Godot 4.7.2, renderizador **Forward+**). `game/` (v0.1 y v0.2) no se modificó.

## Decisión de tecnología
| Opción | Veredicto | Motivo |
|---|---|---|
| Godot 4 Forward+ | **Elegida** | Ya aprobada para Steam; trae de serie niebla volumétrica, SSR, SSAO/SSIL, partículas GPU y shaders propios |
| Three.js | Descartada | Web; para Steam habría que empaquetarlo con Electron. Además, esta sesión no tenía red |
| Unreal + fal + Blender | Descartada por ahora | Hay que volver a probar la viabilidad, el motor pesa mucho y los recursos generados con IA cuestan dinero (requiere aprobación) |

Vista: 3D con cámara cenital inclinada (respeta la vista cenital confirmada).

## Qué incluye
| Pedido | Implementación |
|---|---|
| Niebla volumétrica | `Environment.volumetric_fog` + 25 `FogVolume` con ruido 3D que derivan lentamente; la luna, el fuego y la linterna dejan haces en la niebla |
| Árboles en llamas | 14 árboles con partículas GPU (llamas, humo, brasas), luz parpadeante con sombras y corteza que se carboniza y deja ver grietas de brasa (shader) |
| Reflejos en tiempo real | SSR + `ReflectionProbe`; estanque tipo espejo y charcos mojados en el suelo |
| Texturas realistas y shaders | PBR procedural (albedo, normal y rugosidad generados con ruido): suelo con barro, musgo, hojarasca y charcos; corteza; follaje con viento; roca; agua |
| HUD | Oleada y enemigos restantes, siguiente horda (cuenta atrás), salud y escudo, munición del cargador y de reserva, mira, barra de recarga o de uso, avisos, viñeta de daño, FPS |
| Inventario de 5 ranuras con rarezas | Armas y consumibles por ranura, colores por rareza (común a legendario), cambio con 1-5 o rueda, Tab para ver el detalle, G para soltar, E para recoger (con el inventario lleno, el objeto se cambia por el de la ranura activa) |
| Curación y munición en el mapa | 26 puntos de botín que se rellenan entre hordas; los enemigos también sueltan objetos. La munición se recoge al pasar por encima |
| Audio nativo | Todo se sintetiza en el motor (sin archivos): 3 disparos, recarga, pasos, gruñidos, muerte, impactos, curación, fuego 3D en bucle, viento, drone ambiental, cuernos de oleada. Bus SFX con reverberación de bosque |

## Contenido
- **Armas:** Subfusil (munición ligera), Rifle de asalto (media), Escopeta (cartuchos, 9 perdigones). Rareza = multiplicador de daño ×1.00 a ×1.35.
- **Consumibles:** Vendas (+15, hasta 75), Botiquín (hasta 100), Poción pequeña (+25 de escudo, hasta 50), Poción de escudo (+50, hasta 100).
- **Enemigos:** Hueco (básico), Brasa (rápido, desde la oleada 2), Coloso (tanque, desde la oleada 3). La vida escala +12 % por oleada.
- **Oleadas:** 6 + 4×n enemigos, máximo 28 vivos a la vez, 12 s de descanso con botín nuevo.

## Controles
WASD mover · Shift correr · ratón apuntar · clic disparar o usar · R recargar · 1-5 o rueda para elegir ranura · E recoger · G soltar · Tab inventario · Esc pausa (Q salir) · Enter reintentar.

## Estructura
`scenes/main.tscn` (solo raíz) → `scripts/main.gd` arma todo por código: `world.gd` (mapa), `player.gd`, `enemy.gd`, `pickup.gd`, `hud.gd`, `items.gd` (datos), `materials.gd` (texturas, materiales y partículas), `sfx.gd` (autoload de audio). Shaders en `shaders/`.

## Verificación
- **Pendiente:** en la sesión de construcción no se pudo ejecutar Godot (no había permiso para ejecutarlo ni red). El código se revisó a mano, pero **no se ha compilado**.
- Para verificar y exportar: ejecutar `game3d/verificar-y-exportar.cmd` (importa, corre 10 s sin ventana y exporta `build/v0.3.exe`), o abrir `game3d/project.godot` en el editor y pulsar F5.
- Requiere una GPU compatible con Vulkan o D3D12 (Forward+).

## Riesgos y siguientes pasos
- El rendimiento con niebla volumétrica, unas 16 luces de fuego y SSR no se ha medido. Si va lento, bajar `volume_size` y la densidad, y quitar sombras a las luces de fuego.
- Recursos de mayor fidelidad (modelos y texturas escaneadas CC0 de Poly Haven/ambientCG, o modelos de Meshy/Blender) se pueden incorporar en v0.4 con aprobación.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

