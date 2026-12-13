shader_type spatial;
// Suelo del bosque: barro, musgo, hojarasca y charcos que reflejan (SSR).

uniform sampler2D noise_large : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_detail : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_detail : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_ripple : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 col_mud : source_color = vec3(0.10, 0.075, 0.05);
uniform vec3 col_moss : source_color = vec3(0.07, 0.10, 0.045);
uniform vec3 col_leaves : source_color = vec3(0.18, 0.09, 0.035);
uniform vec3 col_ash : source_color = vec3(0.05, 0.05, 0.05);
uniform float puddle_amount = 0.30;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = wpos.xz;
	float big = texture(noise_large, uv * 0.012).r;
	float mid = texture(noise_large, uv * 0.06 + vec2(7.3, 1.1)).r;
	float det = texture(noise_detail, uv * 0.22).r;
	float leaf = texture(noise_detail, uv * 0.85 + vec2(3.1, 9.7)).r;

	vec3 c = mix(col_mud, col_moss, smoothstep(0.38, 0.62, mid));
	c = mix(c, col_leaves, smoothstep(0.52, 0.72, leaf) * 0.75);
	c = mix(c, col_ash, smoothstep(0.72, 0.85, big) * 0.6);
	c *= 0.7 + det * 0.6;

	float wet = smoothstep(1.0 - puddle_amount, 1.0 - puddle_amount + 0.04, 1.0 - big);
	float damp = smoothstep(1.0 - puddle_amount - 0.12, 1.0 - puddle_amount, 1.0 - big);

	vec3 n_ground = texture(normal_detail, uv * 0.3).rgb;
	vec3 n_rip = mix(texture(normal_ripple, uv * 0.5 + vec2(TIME * 0.015, TIME * 0.01)).rgb,
		texture(normal_ripple, uv * 0.7 - vec2(TIME * 0.012, -TIME * 0.017)).rgb, 0.5);
	vec3 n_flat = mix(vec3(0.5, 0.5, 1.0), n_rip, 0.12);

	ALBEDO = mix(c * mix(1.0, 0.55, damp), c * 0.18, wet);
	ROUGHNESS = mix(mix(0.92 - det * 0.1, 0.5, damp), 0.03, wet);
	METALLIC = 0.0;
	SPECULAR = mix(0.35, 0.65, wet);
	NORMAL_MAP = mix(n_ground, n_flat, wet);
	NORMAL_MAP_DEPTH = mix(1.6, 1.0, wet);
}
