shader_type spatial;
// Corteza con relieve; "burn" carboniza y abre grietas de brasa que laten.

uniform sampler2D bark_noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D bark_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 col_dark : source_color = vec3(0.045, 0.035, 0.028);
uniform vec3 col_light : source_color = vec3(0.16, 0.12, 0.085);
uniform vec3 ember_color : source_color = vec3(1.0, 0.35, 0.06);
instance uniform float burn = 0.0;
instance uniform float seed = 0.0;

// v0.4a2: lo que queda entre la cámara y el jugador se vuelve transparente (tramado),
// para que los árboles no tapen la acción. player_pos es un uniform global (project.godot).
global uniform vec3 player_pos;
varying vec3 wpos_fade;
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
	wpos_fade = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	occlusion_fade(CAMERA_POSITION_WORLD, FRAGCOORD.xy);
	vec2 uv = UV * vec2(3.0, 1.2) + vec2(seed, seed * 0.37);
	float n = texture(bark_noise, uv).r;
	float cracks = texture(bark_noise, uv * vec2(1.0, 0.25) + vec2(0.5)).r;
	vec3 c = mix(col_dark, col_light, n);
	vec3 charred = vec3(0.02, 0.018, 0.016) * (0.6 + n);
	ALBEDO = mix(c, charred, burn);
	ROUGHNESS = mix(0.95, 0.75, burn);
	NORMAL_MAP = texture(bark_normal, uv).rgb;
	NORMAL_MAP_DEPTH = 2.2;
	float glow = smoothstep(0.62, 0.78, cracks) * burn;
	float pulse = 0.55 + 0.45 * sin(TIME * 5.0 + cracks * 30.0 + seed * 3.0);
	EMISSION = ember_color * glow * pulse * 6.0;
}
