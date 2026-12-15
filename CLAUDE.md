# Juego de acción con progresión de rol · proyecto de Leonardo

## Resumen
- Shooter de acción 2D lateral para **PC, distribuido en Steam**.
- Motor propuesto: **Godot 4** (pendiente de confirmación tras la prueba de viabilidad; ver `01-diseno-juego.md`).
- Modo historia de mínimo 30 horas, con territorios no lineales, jefes por territorio, jefe final, niveles, experiencia, armas, armaduras, materiales y construcción de equipo estilo League of Legends.
- Multijugador en línea y soporte de mods (en versiones posteriores).
- Estética inspirada en Minigore 2, Overlord y Solo Leveling. Las referencias son de inspiración visual y de mecánicas, no de copia.
- Modo supervivencia inspirado en el modo zombis por rondas de Call of Duty y en Minigore 2 (decisión de Leonardo, 2026-12-13): son inspiración de mecánicas, no se añaden a la lista de marcas prohibidas.
- Nombre del juego: **por definir**.
- Plataforma de venta: solo PC (Steam). Móvil y Google Play **no son plataforma de venta**. Existe un **APK de prueba privado** para que Leonardo pruebe en su teléfono (decisión de Leonardo, 2026-12-13): controles táctiles y preajuste Android en `game3d/`. No se publica ni se menciona en tienda ni marketing.

## Documentos
- `docs/00-historia.md` · biblia narrativa, **borrador no aprobado**. Se trabaja en una sesión aparte.
- `docs/01-diseno-juego.md` · diseño del juego (GDD): mapa, combate, equipo, multijugador, mods, versiones 0.1 a 1.4.
- `docs/02-marketing.md` · plan de marketing y lanzamiento en Steam.
- `docs/03-monetizacion.md` · plan de monetización para Steam: compra única más contenido cosmético.

## Estado
- Fase actual: **prototipos 0.1 y 0.2 construidos** (Godot 4.7.2). Código en `game/`, builds en `build/`. Vista **cenital 2D** (confirmada por Leonardo).
- v0.1 (movimiento, escopeta, 1 enemigo, oleadas, feedback) y v0.2 (3 alcances + tipos de daño con resistencias) verificados headless y exportados a Windows.
- Aprobados: monetización (compra única a USD 14.99, solo cosméticos como DLC) y prueba de viabilidad de Godot + Steam (ver `01-diseno-juego.md`, sección 15).
- Pendientes: historia (`00`, sesión aparte), GDD (`01`), marketing (`02`), precios de DLC, y acceso anticipado en Steam (se decide cuando se llegue a la fase de subida a Steam).
- v0.3 (3D, Godot Forward+) en `game3d/`: mapa 1 «Bosque tenebroso» (ver `docs/brief-03.md`). Compilada sin errores y exportada a `build/v0.3.exe` (2026-12-13).
- **Modo supervivencia** (aprobado): plan `docs/brief-04.md`, avance por fases en `docs/avance-04.md` (leer antes de tocar `game3d/`). v0.4a, v0.4a2 (mapa ramificado, estructuras con compras, crítico, navegación) v0.4a3 (atascos, mapa ×3, Brasas −12 %, optimización) v0.4a4 (estilo pintado + realista, táctil), v0.4a5 (ayuda de puntería táctil, menú nuevo, mapas 2 «Aldea anegada» y 3 «Minas de ceniza»), v0.4a6 (enemigos propios, jefes y puentes de los mapas 2 y 3), v0.4a7 (armas nuevas, micro secciones, dificultad, brillo, botín que caduca) v0.4c (aliados, mesa de armero, munición especial; plan `docs/brief-05.md`) v0.4d (energía, cercas eléctricas, Cofre del núcleo, mesa de armaduras, modo de prueba) y v0.5a1 (arte nuevo fase A1: desmembramiento, mecha de la Brasa, furia y roca del Coloso; plan `docs/brief-06.md`) v0.5a3 (guía de estilo, modelos nuevos y protagonista robot) y v0.5a5 (detalle del Carbonero y los jefes) hechas; se juega con `build/jugar.cmd` (abre `game3d/` con Godot; APK en pausa) (escena de inicio: `scenes/menu.tscn`).
- Repositorio privado en GitHub: `L-S-DJ/juego-shooter` (rama `main`), con cremita222 como colaborador. Antes de editar: `git pull`; al cerrar: commit y `git push`. No se suben `build/`, `.godot/` ni `.claude/`.
- Pendiente: prueba de Leonardo de v0.5a5; luego 0.4b (salto) o jefe del mapa 1; A4 (Meshy) solo con pago aprobado.
- **Para continuar desde otra sesión:** leer `docs/continuar.md` (estado, reglas vigentes, pruebas y plan).
- Disponibilidad de Leonardo: **1 hora al día o más**.

## Reglas
- Nada se publica, se paga, se sube a Steam ni se envía a terceros sin aprobación explícita de Leonardo.
- No guardar llaves, contraseñas, tokens, cuentas de Steam ni datos de pago en ningún archivo de esta carpeta.
- Antes de cambiar código, explicar el plan y esperar el OK de Leonardo.
- Documentos en español. Textos visibles en la tienda y en anuncios: tono formal "usted" por defecto, salvo que Leonardo decida otro tono.
- No usar nombres, personajes, arte, música ni marcas de Minigore 2, Overlord, Solo Leveling, League of Legends, Runeterra, Riot, Dead Space, Left 4 Dead, Minecraft ni Tesla (robot Optimus) en el juego, en la ficha de tienda ni en la publicidad. Solo se usan como inspiración de diseño (las cuatro últimas, añadidas por decisión de Leonardo el 2026-12-14).
- Verificar políticas de Steam, tarifas y requisitos de Steamworks antes de tomar decisiones de lanzamiento.

## Enlaces
- [[juego-shooter/docs/00-historia|Biblia de historia]]

