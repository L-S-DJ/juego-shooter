# Brief v0.2 — Combate mínimo (juego-shooter)

> Generado por Gea. Evoluciona el proyecto EXISTENTE en game/ (v0.1 ya funciona y está verificado).
> No rompas lo que hay: añade sobre ello y mantén las oleadas y el feedback funcionando.

## Objetivo
Tres alcances de arma + sistema de tipos de daño con resistencias, para probar que cambiar de arma según el enemigo es necesario (no opcional).

## Armas (3) — cambio con teclas 1/2/3
El jugador tiene las 3 armas; solo el arma activa dispara. El cañón/cursor sigue el ratón.
1. Corto — Escopeta (ya existe): daño PERFORANTE, 5 perdigones, cono ±10°, caída por distancia, cooldown 0.45 s.
2. Medio — Hacha arrojadiza: daño CONTUNDENTE, 1 proyectil giratorio, velocidad ~600 px/s, alcance ~600 px, cooldown 0.8 s, daño 40.
3. Largo — Rifle ígneo: daño FUEGO, 1 proyectil rápido ~1100 px/s, alcance ~1200 px, cooldown 0.7 s, daño 25 + quemadura (daño por tiempo: 5/s durante 2 s).

## Sistema de daño (nuevo: scripts/damage.gd)
- Enum DamageType: CORTANTE, CONTUNDENTE, PERFORANTE, FUEGO, HIELO (definir todos aunque no todos se usen aún).
- Cada arma declara su tipo de daño; cada enemigo declara multiplicadores de resistencia por tipo.
- Daño final = daño base × multiplicador de resistencia del enemigo.
- Números de daño flotantes con color por tipo: perforante blanco, contundente amarillo, fuego naranja, hielo cian, cortante rojo.

## Enemigos (2 variantes, mismo comportamiento de persecución que 0.1)
1. Caparazón (gris): fuerte vs PERFORANTE (×0.5), débil vs CONTUNDENTE (×1.5). Vida 40.
2. Bruma (azul): fuerte vs CONTUNDENTE (×0.5), débil vs FUEGO (×1.5). Vida 40.
- El spawner mezcla ambas variantes en las oleadas (aprox. mitad y mitad).
- Barra de vida del enemigo con el color de su resistencia.

## Datos dirigidos por recursos (no hardcodeado)
- resources/weapon_data.gd (Resource) y resources/enemy_data.gd (Resource).
- Cada arma y cada variante de enemigo en un archivo .tres separado dentro de resources/.
- docs/balance-02.md con la tabla de daño, resistencias, HP y cooldowns.

## HUD (añadir a lo existente)
- Nombre del arma equipada y su tecla (1/2/3).
- Tipo de daño activo con su color.

## Reglas duras (igual que 0.1)
- Solo GDScript + .tscn + .tres. Sin assets externos, sin audio, sin addons.
- Todo el arte con _draw() o nodos simples.
- No tocar ningún archivo fuera de game/.
- Comentarios en español, cortos.

## Criterio de aceptación (lo verifico yo, no tú)
1. El proyecto importa sin errores.
2. La escena principal corre 10 s en headless sin errores de script ni de escena.
3. Las 3 armas y las 2 variantes de enemigo se instancian sin error.
4. El daño aplica multiplicadores de resistencia (lo reviso en el código).

Construye todo. Al terminar, lista los archivos creados y los modificados.

<!-- orden-vault:inicio -->
## Navegación
- ⬆️ [[juego-shooter/docs/_indice|docs]]
- 🏠 [[Inicio]]
<!-- orden-vault:fin -->

