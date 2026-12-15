---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-14
descripcion: Plan detallado de la parte A (arte nuevo) de v0.5 por fases, con decisiones pendientes de Leonardo; sin código todavía.
---
# v0.5 · Plan de arte nuevo (parte A, detallado)

Este plan amplía la parte A de [[juego-shooter/docs/brief-05|brief-05]]. **Estado:** OK de Leonardo con las recomendaciones (2026-12-14). **A1 hecha** en v0.5a1; **A2 y A3 hechas** en v0.5a3; **A5 hecha** en v0.5a5; solo queda A4 (opcional, con pago).

## Objetivo
Que el juego deje de verse genérico. Para eso, cada criatura necesita:
- una silueta que se reconozca de lejos;
- una mecánica propia que se vea en pantalla;
- un protagonista con identidad.

Todos los diseños son propios. Las referencias (horror corporal, «bulbo que estalla», bruto de brazos enormes, robot humanoide) solo sirven de inspiración. No se copian nombres, formas exactas, arte ni logotipos.

## Fases

| Fase | Qué se hace | Costo | Sesiones |
|---|---|---|---|
| **A1 · Mecánicas con los modelos actuales** | Desmembramiento del Hueco y del Ahogado, mecha por contacto de la Brasa, furia y roca del Coloso | Gratis | 1 |
| **A2 · Guía de estilo** | Paleta por mapa, siluetas, proporciones y materiales, con hojas de referencia hechas en Godot (capturas de siluetas) | Gratis | Media |
| **A3 · Modelos nuevos por código** | Criaturas rehechas con más piezas, piel con venas que laten, animación procedural (caminar, cojear, arrastrarse) y el protagonista robot | Gratis | 2 |
| **A4 · Prueba de modelo externo** (opcional) | Un Hueco generado con Meshy y dividido por extremidades, para compararlo con el de A3 y decidir | Créditos de Meshy: **requiere su aprobación de pago** | 1 |
| **A5 · Resto de criaturas y jefes** | Carbonero, La Madre del pantano y El Capataz de ceniza con el estilo elegido | Según el camino | 1-2 |

### A1 · Mecánicas (se ven de inmediato, sin arte nuevo)

| Criatura | Mecánica | Valores propuestos |
|---|---|---|
| Hueco y Ahogado | **Desmembramiento:** cada brazo y cada pierna tiene vida propia. El punto donde pega la bala decide qué pieza recibe el daño. La pieza cae al suelo y sale sangre oscura. | Pieza = 35 % de la vida. Sin una pierna −40 % de velocidad; sin las dos se arrastra (−70 %). Sin un brazo −50 % de daño; sin los dos solo muerde (−80 %). Si pierde una pieza se ganan +10 Brasas. |
| Brasa | **Mecha por contacto:** si se queda pegada a usted, se hincha, parpadea, pita y estalla. | A menos de 1,6 m durante 1,5 s: estalla con 25 de daño en 3 m. Si se aleja, la mecha se reinicia. Matarla antes no tiene costo. |
| Coloso | **Furia** cuando le queda poca vida, y **lanzamiento de roca** a distancia. | Con menos del 50 % de vida: +40 % de daño, ataca un 30 % más rápido y se pone rojo. Roca cada 8 s si usted está entre 6 y 15 m (20 de daño, con aviso en el suelo). |

Los brazos ya son nodos aparte, así que A1 funciona con los modelos actuales. Se agrega una prueba automática nueva y se mantienen todas las anteriores.

### A2 · Guía de estilo
- **Paleta por mapa:**
  - Bosque: azul noche con verde pálido.
  - Aldea: gris verdoso con barro.
  - Minas: negro y naranja brasa.
  - Las criaturas brillan en un color propio por tipo, para leerlas de un vistazo:

    | Criatura | Color de brillo |
    |---|---|
    | Hueco | Verde |
    | Brasa | Naranja |
    | Coloso | Rojo oscuro |
    | Ahogado | Azul |
    | Carbonero | Amarillo |

- **Siluetas (vistas desde arriba, que es como se juega):**

  | Criatura | Forma |
  |---|---|
  | Hueco | Alto y flaco, brazos largos con cuchillas de hueso |
  | Brasa | Redonda y baja |
  | Coloso | Ancho, con brazos que tocan el suelo |
  | Protagonista | Hombros marcados y visor que brilla |

- **Materiales:** piel mate con venas brillantes que laten, hueso claro, metal oscuro en las armas y placas blancas en el robot.

### A3 · Modelos por código
- Cada criatura se arma con más piezas (torso, cuello, cabeza, brazos y piernas de 2 segmentos). Las piezas se pueden separar, para el desmembramiento.
- Un shader de piel común con venas que laten. Su intensidad sube con la furia o la mecha.
- Animación procedural, sin esqueleto:
  - piernas que alternan al caminar;
  - brazos que se balancean;
  - cojera si falta una pierna y arrastre si faltan las dos;
  - el cuerpo de la Brasa se hincha.
- **Protagonista robot:**
  - placas blancas, uniones negras y visor negro liso sin rostro, con luces en el pecho;
  - animaciones de caminar, apuntar y recargar;
  - sin logotipos ni la silueta exacta de ningún robot real.
- Se cuida el rendimiento del teléfono: mismas mallas compartidas y sin luces nuevas por criatura.

### A4 · Prueba de modelo externo (solo si usted lo aprueba)
- Con la guía de A2 se genera un Hueco en Meshy, con esqueleto y dividido por extremidades.
- Se compara en el juego contra el de A3: calidad, FPS en el teléfono y tiempo de retoque.
- Antes de gastar se le informa el costo en créditos.
- Si se usa en la versión final, Steam pide **declarar contenido generado con IA** en la ficha.

## Decisiones para su OK (con recomendación)

| # | Decisión | Recomendación |
|---|---|---|
| 1 | Por dónde empezar | **A1 → A2 → A3** sin costo. A4 solo si A3 no le convence |
| 2 | Nivel de sangre | **Sangre oscura moderada**, con la opción «Sangre: normal / reducida» en Opciones. El nivel de violencia cambia la clasificación de contenido en Steam |
| 3 | Valores de A1 (mecha 1,5 s, furia 50 %, piezas 35 %) | Los de la tabla; se ajustan después de su prueba |
| 4 | Agregar Dead Space, Left 4 Dead, Minecraft y Tesla Optimus a la lista de «solo inspiración» en `CLAUDE.md` | **Sí**, para que quede por escrito igual que las demás |

## Entregas por fase
- Cada fase termina con:
  - pruebas automáticas en verde;
  - capturas en PC y en modo teléfono;
  - `build/v0.5aX.exe` y `.apk`;
  - APK por Tailscale (solo red privada).
- Se anota en [[juego-shooter/docs/avance-04|avance-04]] (o en un `avance-05` nuevo si usted lo prefiere).

## Relacionado
- [[juego-shooter/docs/brief-05|Plan v0.5]] · [[juego-shooter/ultimo-avance|Último avance]]

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

