---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-13
descripcion: Plan de v0.4 (solo planificación, sin código) para el modo supervivencia por rondas: niveles con zonas que se compran, más rondas y enemigos, cofre de armas, mejoras, dinero, salto y curva de velocidad de enemigos.
---
# v0.4 · Plan del modo supervivencia por rondas

**Estado: plan, sin código.** Parte de v0.3 (`game3d/`). Toma como inspiración de mecánica el modo zombis por rondas de los shooters de guerra. **No usa** nombres, textos, arte, sonidos ni marcas de esos juegos: todo nombre de este plan es propio.

## 1. Resumen de lo pedido

| Pedido | Propuesta |
|---|---|
| Diferentes niveles | 3 mapas por rondas, cada uno con 4-5 zonas que se compran. v0.4 rehace el mapa 1; los mapas 2 y 3 llegan en v0.5 y v0.6 |
| Más oleadas | Rondas sin fin con fórmula de cantidad y vida; ronda especial cada 5; jefe cada 10 |
| Enemigos diferentes | De 3 a 8 tipos más un jefe por mapa (sección 4) |
| Cajas de armas | «Relicario»: arma al azar por 950, cambia de sitio (sección 6) |
| Mejoras (buffs) | 6 «Brebajes» permanentes, máximo 4, y 5 «Reliquias» temporales que sueltan los enemigos (sección 7) |
| Sistema de dinero | «Brasas» que se ganan por impacto, baja y ronda (sección 5) |
| Desbloquear partes | Puertas y pasos que se abren con Brasas; cada zona trae spawns, armas y máquinas nuevas (sección 3) |
| Saltar obstáculos fluido | Salto con Espacio y salto ágil automático sobre obstáculos bajos (sección 8) |
| Enemigos más lentos al inicio | Curva de velocidad del 55 % en la ronda 1 al 100 % (la actual) en la ronda 6 (sección 4.1) |

## 2. Fases de construcción

Cada fase se compila, se prueba con el método de `_conocimiento` y se exporta antes de pasar a la siguiente.

| Fase | Contenido | Sesiones aprox. |
|---|---|---|
| 0.4a | Curva de velocidad, Brasas, HUD de dinero, puertas y zonas en el mapa 1, armas de pared | 1-2 |
| 0.4b | Salto y salto ágil, obstáculos saltables, navegación de enemigos | 1-2 |
| 0.4c | Relicario, 5 armas nuevas, Forja (mejora de rareza) | 1 |
| 0.4d | Brebajes, Reliquias temporales | 1 |
| 0.4e | 5 enemigos nuevos, ronda especial, jefe del mapa 1, rendimiento | 2 |
| 0.5 | Mapa 2 «Aldea anegada» | 2 |
| 0.6 | Mapa 3 «Minas de ceniza» | 2 |

## 3. Niveles y zonas

### 3.1 Mapas

| Mapa | Versión | Ambiente | Mecánica propia |
|---|---|---|---|
| 1 · Bosque tenebroso | 0.4 | El actual, ampliado con zonas | Árboles en llamas que queman a los enemigos que pasan cerca |
| 2 · Aldea anegada | 0.5 | Casas sobre pilotes, agua y lluvia | El agua frena a todos; puentes que se pueden cortar |
| 3 · Minas de ceniza | 0.6 | Túneles, vagonetas y luz escasa | Generador de luz: sin encenderlo, la Forja y 2 Brebajes no funcionan |

### 3.2 Zonas del mapa 1

| Zona | Precio | Qué trae |
|---|---|---|
| Claro inicial | gratis | Pistola, 2 armas de pared, 4 spawns |
| Sendero de troncos | 750 | Obstáculos para saltar, Brebaje «Piel de corteza», 3 spawns |
| Orilla del estanque | 1000 | Ubicación del Relicario, arma de pared rifle, 3 spawns |
| Cabaña del leñador | 1250 | Forja, Brebaje «Mano ligera», 3 spawns |
| Cementerio de raíces | 1500 | Arena del jefe, Brebaje «Segundo aliento», 2 ubicaciones del Relicario |

- **Puertas:** troncos, verjas o raíces con un aviso «E · Abrir (750)». Al pagar: animación de 1 s, ruido y se activan los spawns de la zona.
- **Spawns:** solo aparecen enemigos en zonas abiertas y a más de 15 m del jugador.
- **Barricadas (opcional):** ventanas de la cabaña que los enemigos rompen; repararlas da +10 Brasas por tabla (tope por ronda).

## 4. Rondas y enemigos

### 4.1 Curva de velocidad (pedido de Leonardo)

Multiplica la velocidad base actual de cada tipo. Desde la ronda 6 queda **igual que hoy**.

| Ronda | 1 | 2 | 3 | 4 | 5 | 6+ |
|---|---|---|---|---|---|---|
| Velocidad | 55 % | 65 % | 75 % | 85 % | 93 % | 100 % |
| Hueco (hoy 3,8) | 2,1 | 2,5 | 2,9 | 3,2 | 3,5 | 3,8 |

Referencia: el jugador camina a 6,5 y corre a 9,5. Además, cada enemigo «despierta»: los primeros 2 s tras aparecer camina al 70 %.

### 4.2 Cantidad y vida por ronda

| Concepto | Hoy (v0.3) | v0.4 |
|---|---|---|
| Enemigos por ronda | 6 + 4×n | 6 + 3×n hasta la ronda 10; después + 5 por ronda; tope 120 |
| Vivos a la vez | 28 | 24 (por rendimiento) |
| Vida | +12 % por ronda | +12 % por ronda hasta la 9; desde la 10, ×1,08 por ronda (sube rápido, como en el género) |
| Descanso | 12 s | 10 s; tecla para saltar el descanso |

### 4.3 Tipos de enemigo

| Enemigo | Desde | Rasgo | Estado |
|---|---|---|---|
| Hueco | 1 | Básico | existe |
| Brasa | 3 (hoy 2) | Rápido | existe |
| Coloso | 6 (hoy 3) | Tanque | existe |
| Rastrero | 4 | Huecos que pierden las piernas por daño: lentos, bajos y difíciles de ver en la niebla | nuevo |
| Hinchado | 7 | Explota al morir o al llegar cerca: daño en área y nube que frena | nuevo |
| Escupidor | 9 | Ataca a distancia con un proyectil que se esquiva | nuevo |
| Acechador | 12 | Casi invisible dentro de la niebla; se ve al recibir luz de la linterna o del fuego | nuevo |
| Lobos de ceniza | ronda especial | Jauría rápida; ronda de solo lobos cada 5 rondas (5, 10, 15…); al final suelta «Munición total» | nuevo |
| **Jefe: El Guardabosques** | ronda 10 y cada 10 | Jefe del mapa 1: carga, invoca raíces, prende fuego al suelo | nuevo |

Los jefes de los mapas 2 y 3 se diseñan en v0.5 y v0.6.

## 5. Dinero: «Brasas»

| Acción | Brasas |
|---|---|
| Impacto que no mata | +10 |
| Baja normal | +60 |
| Baja cuerpo a cuerpo (tecla V, golpe con culata) | +130 |
| Baja de jefe | +500 |
| Ronda superada | +50 × ronda |
| Reparar tabla de barricada | +10 (tope de 200 por ronda) |

- Empieza con 500. Es la puntuación de la partida, pero se gasta.
- HUD: contador arriba a la derecha con un «+60» que sube y desaparece.
- Estimación: unas 800 Brasas en la ronda 1, lo que permite abrir la primera zona entre la ronda 1 y la 2.

### Precios

| Compra | Precio |
|---|---|
| Zonas | 750 / 1000 / 1250 / 1500 |
| Armas de pared (dibujo en la pared o tronco) | 500 a 1500; munición: la mitad |
| Relicario | 950 |
| Brebajes | 1500 a 3000 |
| Forja (sube 1 nivel de rareza) | 5000 la primera vez, 2500 las siguientes para la misma arma |

## 6. Cajas de armas: «Relicario»

- Cofre de raíces con ojos brillantes. «E · Abrir (950)»: gira 4 s mostrando armas y deja una que se recoge con E en 10 s (si no, se pierde).
- **Probabilidades de rareza:** común 35 %, poco común 30 %, raro 20 %, épico 12 %, legendario 3 %.
- **Cambio de sitio:** tras 6-12 usos, puede salir un «búho de ceniza» en lugar de un arma: devuelve las Brasas y el Relicario se va a otra ubicación (marcada con un haz de luz).
- Nunca da un arma que el jugador ya tiene en sus ranuras.

### Armas nuevas (solo en el Relicario salvo la pistola)

| Arma | Rol |
|---|---|
| Pistola | Arma inicial, munición infinita en la reserva |
| Ametralladora ligera | Cargador de 100, recarga lenta |
| Rifle de precisión | Atraviesa hasta 3 enemigos |
| Ballesta de brasas | Virote que explota en área |
| Lanzallamas | Corto alcance, quema en el tiempo |
| «Corazón del bosque» | Arma especial (1 %): rayo que salta entre enemigos |

### Forja (mejora)
En la Cabaña. Sube la rareza del arma de la mano un nivel (multiplicador de daño, cargador +25 %), cambia su color y el sonido del disparo. Tarda 5 s; el jugador debe recogerla.

## 7. Mejoras

### 7.1 «Brebajes» (permanentes, máximo 4)
Se compran en altares de piedra repartidos por las zonas. Se pierden todos al caer; «Segundo aliento» evita esa caída una vez.

| Brebaje | Efecto | Precio |
|---|---|---|
| Piel de corteza | Vida máxima de 100 a 200 | 2500 |
| Mano ligera | Recarga y uso de consumibles un 50 % más rápidos | 3000 |
| Segundo aliento | Al morir se levanta con 50 % de vida (una vez; luego hay que volver a comprarlo, 3 usos máximo por partida) | 1500 |
| Pulso de caza | Cadencia +30 % | 2000 |
| Zancada | Correr +15 %, salto ágil más rápido, sin pérdida de velocidad al saltar | 2000 |
| Sangre de ceniza | Al recibir un golpe cuerpo a cuerpo, quema al atacante | 2000 |

### 7.2 «Reliquias» (temporales, las sueltan los enemigos)
Probabilidad de soltar: 2 % por baja, máximo 4 por ronda. Duran 30 s en el mapa y 30 s de efecto.

| Reliquia | Efecto |
|---|---|
| Munición total | Llena la reserva de todas las armas |
| Golpe mortal | Cualquier impacto mata (excepto jefes) |
| Doble brasa | Brasas ×2 |
| Estallido | Mata a todos los enemigos visibles; +400 Brasas |
| Carpintero | Repara todas las barricadas; +200 Brasas |

## 8. Salto fluido

| Elemento | Diseño |
|---|---|
| Salto | Espacio. Altura 1,1 m, 0,35 s hasta el punto más alto; se puede disparar en el aire |
| Margen para saltar | Permite saltar hasta 0,1 s después de salir de un borde y guarda la pulsación de Espacio 0,12 s antes de tocar el suelo |
| Salto ágil | Si al saltar o correr hay un obstáculo bajo delante (0,4 a 1,3 m de alto y menos de 1,5 m de fondo), el personaje pasa por encima en 0,35 s siguiendo una curva, sin frenarse (conserva el 90 % de la velocidad) |
| Obstáculos | Troncos caídos, rocas bajas, vallas rotas, tumbas. Los de más de 1,3 m no se pueden saltar |
| Lectura con la cámara cenital | Sombra redonda bajo el personaje, escala ligera en el aire, polvo y sonido al aterrizar |
| Enemigos | Rodean el obstáculo o trepan lento (1,2 s). Saltar sirve para escapar |

**Requisito técnico:** los enemigos hoy van en línea recta hacia el jugador. Con zonas y obstáculos necesitan navegación: malla de navegación generada al construir el mapa y un agente de navegación por enemigo. Es el cambio de arquitectura más grande de v0.4.

## 9. HUD y controles nuevos

- HUD: Brasas, ronda en grande (números estilo marcas talladas), iconos de Brebajes, Reliquia activa con su tiempo, avisos de compra «E · Comprar Rifle (1200)».
- Teclas nuevas: Espacio saltar, V golpe cuerpo a cuerpo, F (o E) comprar, Retroceso o Enter saltar descanso.

## 10. Riesgos

| Riesgo | Mitigación |
|---|---|
| Rendimiento con hasta 24 enemigos con navegación | Navegación con límite de recálculos por cuadro; la separación entre enemigos hoy compara todos contra todos en cada cuadro (`enemy.gd`): cambiarla por una rejilla o por la evasión del agente |
| Partículas y luces (de v0.3) | Reutilizar efectos de impacto, árboles con MultiMesh, menos luces con sombra |
| Parecido excesivo con la referencia | Nombres, arte, sonidos y textos propios. Decisión de Leonardo (2026-12-13): Call of Duty y Minigore 2 quedan como inspiración; no se añaden a las marcas prohibidas |
| Encaje con el GDD | El GDD plantea historia de 30 h; este modo encaja como **modo supervivencia** aparte (sección 11) |
| Balance | Valores iniciales; se ajustan tras la prueba de juego de Leonardo |

## 11. Decisiones para Leonardo

| # | Decisión | Recomendación |
|---|---|---|
| 1 | ¿Este modo es el principal o un modo «Supervivencia» aparte de la historia? | Modo aparte, que reutiliza las armas y los enemigos de la historia |
| 2 | Orden de fases | 0.4a → 0.4e como en la sección 2 |
| 3 | Nombres «Brasas», «Relicario», «Brebajes», «Reliquias», «Forja» | Aceptarlos como provisionales |
| 4 | Golpe cuerpo a cuerpo (V) y barricadas | Incluir el golpe; barricadas solo en la Cabaña |
| 5 | Añadir Call of Duty / Black Ops a las marcas prohibidas del `CLAUDE.md` | **Decidido: no.** Call of Duty y Minigore 2 son inspiración |

## Relacionado
- [[juego-shooter/docs/brief-03|Brief v0.3]] · [[juego-shooter/docs/01-diseno-juego|GDD]] · [[juego-shooter/ultimo-avance|Estado]]

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

