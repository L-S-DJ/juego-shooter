---
tipo: nota
proyecto: juego-shooter
actualizado: 2026-12-14
descripcion: Plan v0.5 (sin código): arte propio con desmembramiento, enemigos y protagonista nuevos, aliados, mesa de armero y munición especial; feed de comunidad, cooperativo y mods a futuro.
---
# v0.5 · Plan de arte, aliados y mejoras de armas

**Estado:** parte B **hecha** en v0.4c (OK de Leonardo del 2026-12-14, decisiones B.6 según la recomendación); partes A y C siguen como plan. Detalle en [[juego-shooter/docs/avance-04|avance-04]].
La **parte B** (aliados y mejoras) se empieza solo con el OK de Leonardo. La **parte A** (arte) y la **parte C** (comunidad, cooperativo y mods) quedan en la hoja de ruta, sin fecha.

## Regla de inspiración (pendiente de confirmar)
Dead Space, Left 4 Dead, Minecraft y el robot Optimus de Tesla se usan **solo como referencia de sensación y mecánica**. Los diseños son propios: no se copian siluetas reconocibles, nombres, logotipos, sonidos ni colores de marca.
**Decisión pendiente:** añadir estas cuatro obras a la lista de inspiraciones no copiables de `CLAUDE.md`.

---

## Parte A · Arte (en la hoja de ruta)

### A.1 Diagnóstico
Sí: el arte actual es genérico.
- Los personajes son cápsulas, esferas y cajas armadas por código.
- No tienen texturas pintadas, esqueleto ni animaciones reales.
- El estilo «tinta» del paso de pantalla disimula, pero no da identidad.
- Falta una **guía de estilo**: paleta, siluetas, proporciones y materiales.

### A.2 Cuatro caminos

| Camino | Qué es | Ventaja | Riesgo o costo |
|---|---|---|---|
| 1. Modelos libres (CC0) | Paquetes gratuitos con esqueleto y animaciones, retocados | Gratis, rápido, legal | Se ven «de paquete»; poca identidad |
| 2. Generación con Meshy (complemento ya instalado) | Modelo 3D con textura, esqueleto y animación a partir de bocetos propios | Rápido y con identidad si el boceto es bueno | Gasta créditos (requiere su aprobación de pago). En Steam hay que declarar contenido generado con IA. Las mallas necesitan retoque |
| 3. Artista 3D por encargo | Personajes hechos a mano a partir de una guía de estilo | Mejor calidad e identidad; sin declaración de IA | Lo más caro y lento (hay que cotizar) |
| 4. **Híbrido (recomendado)** | Guía de estilo y bocetos propios → 1 enemigo de prueba con Meshy o encargo → se decide con el resultado | Se gasta poco antes de ver resultados | Paso de prueba de 1 a 2 sesiones |

**Recomendación:** camino 4. Empezar por el **enemigo común**, que es lo que más se ve en pantalla. El desmembramiento exige que el modelo venga **dividido por extremidades**: ese requisito se pide desde el boceto.

### A.3 Enemigos y protagonista (dirección de arte)

| Papel actual | Dirección nueva (diseño propio) | Mecánica nueva |
|---|---|---|
| **Hueco** (común) | Horror corporal: cuerpo humano deformado, extremidades alargadas con cuchillas óseas, piel pálida con venas que brillan | **Desmembramiento:** las balas arrancan brazos y piernas. Sin una pierna −40 % de velocidad; sin las dos, se arrastra (−70 %). Sin un brazo −50 % de daño; sin los dos, solo muerde (−80 %) |
| **Brasa** (rojo y rápido) | Bulbo hinchado sobre patas cortas, piel tensa con grietas que brillan, silueta compacta (no cúbica) | **Mecha por contacto:** si está pegado al jugador (menos de 1,6 m) durante **1,5 s**, se hincha, pita y estalla. Se puede escapar o matarlo antes |
| **Coloso** (resistente) | Bruto enorme: brazos gigantes que tocan el suelo, cabeza pequeña, espalda encorvada | **Furia:** con menos del 50 % de vida aumenta el daño un 40 % y ataca un 30 % más rápido; puede arrancar y lanzar una roca |
| **Protagonista** | Robot humanoide de líneas limpias: placas blancas y uniones negras, visor negro liso sin rostro, luces en el pecho. Sin logotipos ni la silueta exacta del robot de Tesla | Sin cambios; animaciones reales de caminar, disparar y recargar |

**Cómo se haría el desmembramiento:**
- Cada criatura tiene cuatro piezas (dos brazos y dos piernas) con vida propia.
- El punto de impacto de la bala, en coordenadas de la criatura, decide qué pieza recibe el golpe.
- Al llegar a 0, la pieza se oculta, cae una copia física al suelo, sale sangre y se aplica el efecto.
- Ya hoy los brazos son nodos aparte, así que se puede probar con los modelos actuales antes de tener arte nuevo.

---

## Parte B · Aliados y mejoras de armas (se trabaja con su OK)

### B.1 Aliado tras cada jefe
- Al matar a un jefe aparece **un aliado**. Su papel sale al azar entre los que aún no tiene:

| Papel | Habilidad (cada 20 a 30 s) |
|---|---|
| Médico | Lo cura +40 si su salud baja del 60 % |
| Intendente | Rellena el cargador y suma reserva a su arma activa |
| Guardián | Le da +50 de escudo |
| Artillero | Sin apoyo: más daño y una ráfaga en área |

- **Combate:** sigue al jugador a 4-6 m y dispara solo a la criatura visible más cercana (a menos de 15 m), con un arma del juego y munición sin fin.
- **Vida, escudo e inventario:** el aliado tiene vida, escudo y 2 ranuras de objetos. Se cura solo con vendas o pociones si las tiene.
  - El jugador le da objetos con **E** estando cerca («Dar vendas»).
- **Daño:** las criaturas a menos de 6 m de un aliado lo atacan a él.
- **Caída:** con 0 de vida queda **derribado** 30 s. El jugador lo levanta con E (3 s); si nadie lo levanta, muere.
- **Interfaz:** fichas pequeñas con la vida y el escudo de cada aliado debajo de las del jugador.
- **Tope:** 5 aliados en total.

### B.2 Comprar aliados
- En las micro secciones de 7 500 Brasas o más habrá una **Baliza de refuerzo**.
- El primer aliado comprado cuesta 4 000; cada uno siguiente cuesta 1 000 más.
- Cuenta para el tope de 5 junto con los aliados de los jefes.

### B.3 Mesa de armero (en el claro inicial)
Ocupa el lugar de la «Forja» del plan v0.4. Hace mejoras sencillas al arma que lleva en la mano.

| Mejora | Efecto por nivel | Niveles | Precio |
|---|---|---|---|
| Cargador ampliado | +20 % de capacidad | 3 | 500 / 1000 / 1500 |
| Recarga rápida | −15 % de tiempo | 3 | 500 / 1000 / 1500 |
| Mira láser | Línea fina de mira y −30 % de dispersión | 1 | 1000 |
| Cadencia | +10 % de velocidad de disparo | 3 | 750 / 1500 / 2250 |
| Calibre | +10 % de daño | 3 | 750 / 1500 / 2250 |

- **Nivel del arma:** cada mejora comprada sube 1 nivel (máximo 13). El nivel se ve en la ranura.
- **Al soltarla o recogerla:** el arma conserva sus mejoras.
- **Interfaz:** un panel con botones grandes, que se puede usar en el teléfono.

### B.4 Banco de munición especial (micro secciones caras)
Está en las micro secciones de 6 000 Brasas o más. Cada arma puede llevar **un** tipo de munición especial; comprar otra reemplaza la anterior.

| Munición | Efecto | Precio |
|---|---|---|
| Incendiaria | Quema 3 s (8 % del daño por segundo); se ve el fuego en la criatura | 3000 |
| Hielo | Frena −40 % 2 s; a la 4.ª bala seguida la congela 1 s (los jefes solo se frenan) | 3500 |
| Perforante | Atraviesa 2 criaturas más y +15 % de daño contra jefes | 4000 |

### B.5 Fases de trabajo propuestas

| Fase | Contenido | Prueba |
|---|---|---|
| 0.4c1 | Mesa de armero y nivel de arma | Comprar cada mejora; que se conserve al soltar el arma |
| 0.4c2 | Munición especial (3 tipos) | Quemadura, congelación y perforación medibles |
| 0.4c3 | Aliado tras el jefe (4 papeles, inventario, derribado y levantado) | El aliado mata, cura, rellena munición, da escudo y se levanta |
| 0.4c4 | Baliza de refuerzo (tope 5), fichas en el HUD, rendimiento con 5 aliados en el teléfono | 5 aliados a 60 FPS en PC; APK |

El salto (0.4b) sigue pendiente. Se propone dejarlo **después** de 0.4c, salvo que usted prefiera otro orden.

### B.6 Decisiones para su OK (con recomendación)
1. **Papel del aliado del jefe:** al azar entre los que aún no tiene (recomendado) o fijo por mapa.
2. **Muerte del aliado:** derribado y se puede levantar (recomendado) o muerte directa.
3. **Aliados entre partidas:** no se conservan (recomendado, es modo supervivencia).
4. **Precios** de las tablas B.2 a B.4 (se ajustan tras probar).

---

## Parte C · Comunidad, cooperativo y mods (en la hoja de ruta)

| Tema | Propuesta | Cuándo |
|---|---|---|
| **Feed de comunidad en el menú** | Panel de solo lectura con noticias del juego (anuncios de Steam) y lo más popular de Steam Workshop. Sin chat libre dentro del juego, para no tener que moderarlo. El jugador abre el hilo en Steam para comentar | Con la página de Steam (antes de 1.0). Mientras tanto, un archivo de noticias propio |
| **Cooperativo** | 2 a 4 jugadores por la red de Steam; el anfitrión manda sobre la partida. El modo supervivencia es el mejor candidato para el primer cooperativo: un solo mapa, rondas y Brasas por jugador. El código de los aliados (parte B) sirve de base para los compañeros | Prototipo antes de 1.1 (el GDD ya lo fija en 1.1 y 1.3) |
| **Mods de la comunidad** | Mods como **datos**: armas, enemigos, mapas de supervivencia, pieles y textos, por Steam Workshop. Sin scripts libres. Se prototipa la carga con Godot 4 y GodotSteam antes de fijar la fecha | 1.3 (GDD) |

---

## Relacionado
- [[juego-shooter/docs/brief-04|Plan v0.4 (supervivencia)]] · [[juego-shooter/docs/avance-04|Avance v0.4]] · [[juego-shooter/docs/01-diseno-juego|GDD]]

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

