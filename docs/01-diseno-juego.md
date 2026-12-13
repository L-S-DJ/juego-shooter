# Diseño del juego (GDD) · borrador v0.2

## 1. Visión
Un shooter de acción 2D lateral para PC, con progresión de rol. El jugador avanza por territorios conectados en una red no lineal, enfrenta jefes, sube de nivel y construye su equipo combinando materiales, como en un MOBA de construcción de objetos. La historia completa dura **30 horas o más**. Se publica en **Steam**.

## 2. Pilares de diseño
1. **Combate legible**: el jugador siempre entiende qué le pega, con qué tipo de daño y qué efecto tiene encima.
2. **Construcción con decisiones**: el equipo se arma combinando componentes; cada elección cambia el estilo de juego.
3. **Exploración con elección**: el mapa ofrece rutas alternas, no un camino único.
4. **Progreso que se nota**: cada sesión deja una mejora visible (nivel, arma, material, territorio).

## 3. Bucle principal
1. Elegir territorio y ruta en el mapa.
2. Completar niveles (combate, objetivos, recolección de materiales).
3. Ganar experiencia y materiales.
4. Forjar o mejorar armas y armaduras.
5. Enfrentar al jefe del territorio cuando se esté listo.

## 4. Mapa y territorios (inspiración: mapa de Runeterra)

### 4.1 Estructura
- **Mapa tipo red**: siete Dominios (territorios) conectados por rutas, más el Corazón Hueco como destino final.
- **No hay camino lineal**: varias rutas llevan a los mismos Dominios; el jugador decide en qué orden explorarlos.
- **Desbloqueo**: un Dominio se abre al vencer al jefe de un Dominio vecino. Puede haber más de una vía para llegar a cada uno.

### 4.2 Farmeo y regreso entre regiones
- El jugador puede **ir y volver entre Dominios** en cualquier momento, para farmear materiales, experiencia y niveles pendientes.
- **Cada jefe aparece una sola vez por Dominio**: al derrotarlo, queda vencido y no reaparece.
- Los **niveles de misión de cada Dominio se pueden repetir** para farmear, con recompensas que dependen de la dificultad.
- Así, el farmeo tiene sentido aunque el jefe ya no esté: los materiales raros se consiguen repitiendo niveles, no esperando al jefe.

### 4.3 Dificultad
- Cada Dominio tiene un nivel recomendado. Se puede visitar uno más difícil, con más riesgo y más recompensa.
- Dificultades por Dominio: normal, difícil y pesadilla.

### 4.4 Recompensas por región
- Cada Dominio tiene materiales propios; solo se consiguen ahí o en dificultades altas.
- El jefe de cada Dominio deja un material exclusivo que no se obtiene de otra forma.

## 5. Niveles y progresión
- **Niveles de misión**: combate contra oleadas, rescate, escolta, recolección, jefe.
- **Experiencia**: el personaje sube de nivel al completar niveles y derrotar enemigos. Cada nivel desbloquea puntos de habilidad.
- **Árbol de habilidades**: ramas de ataque a distancia corta, media y larga, y de defensa.
- **Dificultad**: normal, difícil y pesadilla por Dominio.

## 6. Armas
Tres categorías de alcance, cada una con su propio ritmo de juego:

| Alcance | Ejemplos de tipo | Fortaleza | Debilidad |
|---|---|---|---|
| Corto | Espada, daga, garra | Daño alto y rápido | Hay que estar cerca |
| Medio | Hacha, lanza, escopeta | Equilibrio | Daño medio a distancia |
| Largo | Arco, rifle, varita | Ataca desde lejos | Lento o frágil |

## 7. Tipos de daño y efectos
- **Físico**: cortante, contundente, perforante. Cada uno afecta de forma distinta a armaduras.
- **Elemental**: fuego, hielo, rayo.
- **Veneno**: daño por tiempo.
- **Sangrado**: daño por tiempo que se acumula.

**Buffs (mejoras):** curación, escudo, velocidad, daño adicional, regeneración de energía.
**Debuffs (penalizaciones):** veneno, ralentización, aturdimiento, sangrado, reducción de armadura.

Los efectos tienen duración, acumulación máxima y regla de reemplazo. Esto se define en la hoja de balance antes de programar.

## 8. Calidad de equipo y construcción
- **Rarezas** (de menor a mayor): Común, Poco común, Raro, Épico, Legendario, Máxima calidad.
- **Regla confirmada:** todo objeto de **máxima calidad** tiene **al menos 1 buff y como máximo 2**. Para el resto de rarezas se define en la hoja de balance.
- **Construcción tipo League of Legends**: los objetos básicos son componentes; combinarlos forma objetos mayores. Cada objeto mayor cuesta materiales y da estadísticas o efectos únicos.
- **Materiales**: se obtienen en enemigos, cofres y Dominios. Cuanto más rara es el arma o armadura, más materiales raros necesita y más difícil es obtenerlos (menor probabilidad de drop, más materiales por forja, o materiales exclusivos de jefes).

## 9. Jefes
- Un jefe por Dominio (siete) y un jefe final en el Corazón Hueco.
- Cada jefe aparece una sola vez (ver sección 4.2).
- Cada jefe tiene fases, patrones de ataque, debilidades de daño y una recompensa de material exclusivo.
- Los jefes aplican debuffs; el jugador debe responder con buffs o con cambio de equipo.
- Nombres, conceptos y temas de cada jefe: ver `00-historia.md`.

## 10. Dirección de arte (inspiración)
- **Minigore 2**: estilo cartoon, violencia exagerada pero simpática, física divertida.
- **Overlord**: fantasía oscura, castillos, villanos con estilo y paletas sobrias.
- **Solo Leveling**: interfaz tipo sistema, rangos (como los rangos de cazadores), efectos de luz al subir de nivel.
- Todo el arte debe ser original. Ningún personaje, logo o diseño de estas obras se copia.

## 11. Controles en PC
- Teclado y ratón como control principal (movimiento con WASD, apuntado con el ratón).
- Soporte de control (gamepad) desde la versión 0.5.
- Menús y textos pensados para pantallas de escritorio; compatibilidad con Steam Deck como objetivo posterior, a verificar.

## 12. Multijugador y mods (fases posteriores)
### 12.1 Multijugador
- **Cooperativo en línea**, de 2 a 4 jugadores, sobre la red de Steam.
- Entrada en la versión **1.1** (2 jugadores) y ampliación a **4 jugadores en 1.3**.
- Sincronización de física y combate: decisión técnica pendiente; se prototipa en 1.1.
- Dificultad escalada según el número de jugadores.

### 12.2 Mods
- **Soporte de mods desde la versión 1.3**, con distribución a través de **Steam Workshop**.
- Recomendación técnica: los mods son **datos** (objetos, armas, mapas, skins, enemigos, textos), no código ejecutable libre. Así se evitan problemas de seguridad y de compatibilidad.
- Si se quiere permitir scripts en el futuro, requiere un sistema de permisos y revisión; no se incluye en la versión 1.3.
- **Riesgo técnico**: las fuentes consultadas no documentan cómo cargar mods en tiempo de ejecución con Godot 4 y GodotSteam; se prototipa antes de comprometer la fecha.

## 13. Alcance por versión (14 versiones)

| Versión | Contenido | Propósito |
|---|---|---|
| **0.1** | Movimiento, disparo, 1 arma corta, 1 enemigo, física básica | Comprobar que la diversión funciona |
| **0.2** | Tres alcances de arma (corto, medio, largo) y tipos de daño básicos | Combate completo mínimo |
| **0.3** | Varios enemigos, física tipo ragdoll | Carácter del combate |
| **0.4** | Experiencia, niveles y árbol de habilidades básico | Progresión |
| **0.5** | Forja básica con rarezas hasta Raro; soporte de gamepad | Primera prueba con amigos |
| **0.6** | Dominio 1 completo (Cenizal de Harrow), prólogo y Acto I | Historia inicial |
| **0.7** | Jefe del Dominio 1 (Corvan Ardhe), buffs y debuffs (curación, veneno) | Primer jefe y efectos |
| **0.8** | Mapa en red: rutas, farmeo entre Dominios, desbloqueo por jefe | Estructura no lineal |
| **0.9** | Dominio 2 (Marismas de Sal) y jefe; construcción de equipo tipo componentes | Segundo territorio y construcción |
| **1.0** | Primera versión completa: Actos I y II (Dominios 1 a 3, jefes 1 a 3) | Primera versión pública (el acceso anticipado se decide al subir a Steam) |
| **1.1** | Cooperativo en línea (2 jugadores) | Multijugador |
| **1.2** | Dominios 4 y 5 (Actos III), armas Épicas y Legendarias | Ampliación de contenido |
| **1.3** | Soporte de mods con Steam Workshop; cooperativo de 4 jugadores | Mods y cooperativo ampliado |
| **1.4** | Actos IV y V (Dominios 6 y 7, Corazón Hueco), jefe final, 3 finales, equipo de Máxima calidad | Juego completo (30+ horas) |

**Nota:** el alcance de la versión 1.4 cubre toda la historia, pero los contenidos de 1.0 a 1.3 se prueban con jugadores antes de comprometer las fechas siguientes.

## 14. Duración objetivo y disponibilidad
- **Historia principal**: 30 horas (ver `00-historia.md`, aún no aprobada).
- **Con farmeo y desafíos**: más de 30 horas.
- Cada versión de la tabla de la sección 13 se mide contra esta meta.
- **Disponibilidad del equipo**: 1 hora al día o más (7 horas o más por semana). Con este ritmo, el alcance de la versión 1.4 abarca varios años; el calendario real se fija al cerrar las bases.

## 15. Decisiones tomadas y pendientes
**Decidido:**
- Monetización: compra única más contenido cosmético (ver `03-monetizacion.md`).
- Plataforma: PC en Steam. Móvil y Google Play descartados.

**Pendiente:**
1. Confirmación de Godot 4 tras una prueba de viabilidad técnica (GodotSteam, Steam Workshop y mods) antes de la versión 0.1.
2. Mods solo como datos, o también scripts (recomendado: solo datos).
3. Acceso anticipado en Steam: se decide cuando se llegue a la fase de subida a Steam.
4. Historia: se trabaja en una sesión aparte a partir de `00-historia.md`.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

