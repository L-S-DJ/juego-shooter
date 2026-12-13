shader_type spatial;
// Corteza con relieve; "burn" carboniza y abre grietas de brasa que laten.

uniform sampler2D bark_noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D bark_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 col_dark : source_color = vec3(0.045, 0.035, 0.028);
uniform vec3 col_light : source_color = vec3(0.16, 0.12, 0.085);
uniform vec3 ember_color : source_color = vec3(1.0, 0.35, 0.06);
instance uniform float burn = 0.0;
instance uniform float seed = 0.0;

void fragment() {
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
