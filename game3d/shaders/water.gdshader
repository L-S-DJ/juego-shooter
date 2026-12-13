shader_type spatial;
// Estanque oscuro tipo espejo: los reflejos en tiempo real vienen de SSR + sonda de reflejo.

uniform sampler2D normal_a : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_b : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 deep_color : source_color = vec3(0.004, 0.009, 0.008);
uniform float wave_strength = 0.35;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 0.8 + wpos.x * 0.4) * 0.015 + cos(TIME * 0.6 + wpos.z * 0.5) * 0.015;
}

void fragment() {
	vec2 uv = wpos.xz;
	vec3 na = texture(normal_a, uv * 0.08 + vec2(TIME * 0.02, TIME * 0.013)).rgb;
	vec3 nb = texture(normal_b, uv * 0.13 - vec2(TIME * 0.017, -TIME * 0.022)).rgb;
	NORMAL_MAP = mix(vec3(0.5, 0.5, 1.0), normalize(na + nb - 1.0) * 0.5 + 0.5, wave_strength);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = deep_color;
	METALLIC = 0.0;
	ROUGHNESS = 0.02;
	SPECULAR = 0.5 + fres * 0.5;
}
