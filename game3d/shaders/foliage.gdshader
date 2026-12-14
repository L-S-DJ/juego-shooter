shader_type spatial;
// Copa de árbol: balanceo por viento, translucidez y versión en llamas.

uniform sampler2D leaf_noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D leaf_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 leaf_dark : source_color = vec3(0.012, 0.03, 0.018);
uniform vec3 leaf_light : source_color = vec3(0.05, 0.085, 0.04);
uniform vec3 ember_color : source_color = vec3(1.0, 0.3, 0.04);
uniform float sway = 0.35;
instance uniform float burn = 0.0;
instance uniform float seed = 0.0;

// v0.4a2: lo que queda entre la cámara y el jugador se vuelve transparente (tramado),
// para que los árboles no tapen la acción. player_pos es un uniform global (project.godot).
global uniform vec3 player_pos;
varying vec3 wpos_fade;
varying float tree_var;                // 0..1 por árbol (sale de su posición): varía el tono de la copa
uniform vec3 tone_a : source_color = vec3(0.03, 0.075, 0.045);   // verde azulado
uniform vec3 tone_b : source_color = vec3(0.085, 0.12, 0.035);   // verde musgo
uniform vec3 tone_c : source_color = vec3(0.13, 0.075, 0.025);   // ocre seco
const float BAYER[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void occlusion_fade(vec3 cam, vec2 frag) {
	vec3 tgt = player_pos + vec3(0.0, 1.0, 0.0);
	vec3 seg = tgt - cam;
	float t = clamp(dot(wpos_fade - cam, seg) / dot(seg, seg), 0.0, 1.0);
	float d = length(wpos_fade - (cam + seg * t));
	float fade = (1.0 - smoothstep(2.5, 5.0, d)) * step(t, 0.97) * smoothstep(1.2, 2.2, wpos_fade.y);
	// Corte hacia la cámara (la cámara está al +Z del jugador): las copas entre el jugador y el
	// borde inferior de la pantalla se aclaran para que no tapen la acción; los troncos bajos quedan.
	vec2 rel = wpos_fade.xz - player_pos.xz;
	float cut = smoothstep(2.0, 6.0, rel.y) * (1.0 - smoothstep(12.0, 17.0, abs(rel.x))) * smoothstep(2.0, 3.5, wpos_fade.y);
	fade = max(fade, cut * 0.8);
	int ix = int(mod(frag.x, 4.0));
	int iy = int(mod(frag.y, 4.0));
	if (fade * 0.9 > (BAYER[ix + iy * 4] + 0.5) / 16.0) {
		discard;
	}
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y + 1.0, 0.0, 3.0);
	float s = sin(TIME * 1.1 + w.x * 0.21 + w.z * 0.17 + seed) * sway * h * 0.12;
	s += sin(TIME * 2.7 + w.x * 0.9) * 0.02 * h;
	VERTEX.x += s;
	VERTEX.z += s * 0.6;
	wpos_fade = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 o = MODEL_MATRIX[3].xz;
	tree_var = fract(sin(dot(floor(o * 2.0), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	occlusion_fade(CAMERA_POSITION_WORLD, FRAGCOORD.xy);
	vec2 uv = UV * vec2(5.0, 3.0) + vec2(seed);
	float n = texture(leaf_noise, uv).r;
	float n2 = texture(leaf_noise, uv * 2.3 + vec2(0.3)).r;
	// Tono por árbol (pintado) × detalle de hojas (realista); las puntas reciben más luz.
	vec3 tone = tree_var < 0.6 ? mix(tone_a, tone_b, tree_var / 0.6) : mix(tone_b, tone_c, (tree_var - 0.6) / 0.4);
	vec3 c = mix(leaf_dark, tone, 0.35 + n * n2 * 1.3);
	c *= 0.85 + 0.35 * smoothstep(0.2, 0.9, UV.y);
	vec3 charred = vec3(0.015, 0.012, 0.01);
	ALBEDO = mix(c, charred, burn);
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	NORMAL_MAP = texture(leaf_normal, uv).rgb;
	NORMAL_MAP_DEPTH = 2.0;
	BACKLIGHT = mix(leaf_light * 0.6, vec3(0.0), burn);
	float flick = 0.5 + 0.5 * sin(TIME * 9.0 + n2 * 40.0 + seed);
	EMISSION = ember_color * smoothstep(0.55, 0.8, n2) * burn * flick * 5.0;
}
