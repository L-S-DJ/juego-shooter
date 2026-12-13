# Balance v0.2 — Combate mínimo

> Tabla de referencia de los datos de `game/resources/*.tres`. Si cambia un valor, cambiar aquí también.

## Armas (teclas 1 / 2 / 3)

| Arma | Tecla | Tipo de daño | Daño (corta / larga) | Proyectiles | Cono | Cooldown | Velocidad | Alcance | Quemadura |
|---|---|---|---|---|---|---|---|---|---|
| Escopeta | 1 | Perforante | 8 / 2 (caída entre 150 y 300 px) | 5 | 20° | 0.45 s | 1000 px/s | 600 px | — |
| Hacha arrojadiza | 2 | Contundente | 40 / 40 | 1 (giratorio) | — | 0.8 s | 600 px/s | 600 px | — |
| Rifle ígneo | 3 | Fuego | 25 / 25 | 1 | — | 0.7 s | 1100 px/s | 1200 px | 5/s durante 2 s |

## Enemigos

| Variante | Color | Vida | Velocidad | Resistencias (multiplicador) | Punto débil (color de la barra) |
|---|---|---|---|---|---|
| Caparazón | Gris | 40 | 120 | Perforante ×0.5 · Contundente ×1.5 | Contundente (amarillo) |
| Bruma | Azul | 40 | 120 | Contundente ×0.5 · Fuego ×1.5 | Fuego (naranja) |

El spawner alterna las dos variantes: en cada oleada queda aproximadamente la mitad de cada una.

## Reglas de cálculo

- **Daño de golpe** = daño base (con caída por distancia en la escopeta) × multiplicador de resistencia del tipo, redondeado al entero.
- **Quemadura** = 5 de daño por segundo × multiplicador de fuego del enemigo, acumulado y aplicado en enteros. Con Bruma (×1.5) el total es 15; con Caparazón (×1.0) es 10.
- Un proyectil se destruye al primer impacto (igual que el perdigón de v0.1).
- **Vida por oleada:** cada oleada los enemigos aguantan un 10% más de vida que la anterior (oleada 1 ×1.0, oleada 2 ×1.1, oleada 3 ×1.2).

## Tipos de daño y colores

| Tipo | Color |
|---|---|
| Cortante | Rojo |
| Contundente | Amarillo |
| Perforante | Blanco |
| Fuego | Naranja |
| Hielo | Cian (definido, sin uso en v0.2) |

## Jugador (sin cambios respecto a v0.1)

- Vida: 100 · Velocidad: 300 · Invulnerabilidad tras golpe: 0.8 s.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

