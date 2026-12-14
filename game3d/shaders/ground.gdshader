shader_type spatial;
// Suelo del bosque, estilo «pintado + realista» (v0.4a4).
// `layout_tex` se genera desde la rejilla del mapa: R = tierra de sendero, G = hierba de claro,
// B = hojarasca del bosque, A = grava de carretera. Encima van ruido pintado, charcos y relieve.

uniform sampler2D noise_large : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_detail : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_detail : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_ripple : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D layout_tex : hint_default_black, filter_linear, repeat_disable;
uniform float map_half = 105.0;
uniform vec3 pond_pos = vec3(70.0, 0.0, 3.5);
uniform float pond_r = 11.4;

uniform vec3 col_grass : source_color = vec3(0.12, 0.20, 0.07);
uniform vec3 col_grass_hi : source_color = vec3(0.24, 0.30, 0.09);
uniform vec3 col_dirt : source_color = vec3(0.33, 0.22, 0.12);
uniform vec3 col_dirt_dark : source_color = vec3(0.20, 0.13, 0.07);
uniform vec3 col_litter : source_color = vec3(0.22, 0.11, 0.045);
uniform vec3 col_litter_dark : source_color = vec3(0.09, 0.06, 0.04);
uniform vec3 col_gravel : source_color = vec3(0.17, 0.16, 0.15);
uniform vec3 col_mud : source_color = vec3(0.11, 0.08, 0.05);
uniform float puddle_amount = 0.26;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = wpos.xz;
	float big = texture(noise_large, uv * 0.012).r;
	float mid = texture(noise_large, uv * 0.06 + vec2(7.3, 1.1)).r;
	float det = texture(noise_detail, uv * 0.22).r;
	float fine = texture(noise_detail, uv * 0.85 + vec2(3.1, 9.7)).r;
	// Pinceladas: ruido estirado en una dirección, como trazos de pintura.
	float stroke = texture(noise_detail, vec2(uv.x * 0.18 + uv.y * 0.05, uv.y * 0.7)).r;

	// Bordes orgánicos: se desplaza la lectura del trazado con ruido.
	vec2 warp = (vec2(mid, texture(noise_large, uv * 0.06 + vec2(2.1, 5.4)).r) - 0.5) * 2.4;
	vec4 lay = texture(layout_tex, (uv + warp + vec2(map_half)) / (2.0 * map_half));

	vec3 grass = mix(col_grass, col_grass_hi, smoothstep(0.35, 0.75, stroke) * 0.8);
	grass *= 0.8 + fine * 0.35;
	vec3 dirt = mix(col_dirt_dark, col_dirt, smoothstep(0.3, 0.7, det));
	dirt *= 0.85 + stroke * 0.3;
	vec3 litter = mix(col_litter_dark, col_litter, smoothstep(0.45, 0.75, fine));
	vec3 gravel = col_gravel * (0.7 + fine * 0.6);

	vec3 c = col_litter_dark;
	c = mix(c, litter, clamp(lay.b + 0.35, 0.0, 1.0));
	c = mix(c, grass, smoothstep(0.25, 0.65, lay.g));
	c = mix(c, dirt, smoothstep(0.3, 0.7, lay.r));
	c = mix(c, gravel, smoothstep(0.3, 0.7, lay.a));

	// Barro alrededor del estanque
	float shore = 1.0 - smoothstep(pond_r + 0.5, pond_r + 4.0 + mid * 2.0, distance(wpos.xz, pond_pos.xz));
	c = mix(c, col_mud, shore);

	// Charcos solo en tierra, barro y grava
	float wettable = clamp(smoothstep(0.3, 0.7, lay.r) + shore + lay.a, 0.0, 1.0);
	float pud = 1.0 - big;
	float wet = smoothstep(1.0 - puddle_amount, 1.0 - puddle_amount + 0.04, pud) * wettable;
	float damp = smoothstep(1.0 - puddle_amount - 0.14, 1.0 - puddle_amount, pud) * wettable;

	vec3 n_ground = texture(normal_detail, uv * 0.3).rgb;
	vec3 n_rip = mix(texture(normal_ripple, uv * 0.5 + vec2(TIME * 0.015, TIME * 0.01)).rgb,
		texture(normal_ripple, uv * 0.7 - vec2(TIME * 0.012, -TIME * 0.017)).rgb, 0.5);
	vec3 n_flat = mix(vec3(0.5, 0.5, 1.0), n_rip, 0.12);

	// v0.4a5: charcos menos negros (sin reflejos en tiempo real, en el teléfono, se veían como agujeros)
	ALBEDO = mix(c * mix(1.0, 0.7, damp), c * 0.45 + vec3(0.01, 0.014, 0.018), wet);
	ROUGHNESS = mix(mix(0.9 - det * 0.1, 0.5, damp), 0.04, wet);
	METALLIC = 0.0;
	SPECULAR = mix(0.3, 0.65, wet);
	NORMAL_MAP = mix(n_ground, n_flat, wet);
	NORMAL_MAP_DEPTH = mix(1.4, 1.0, wet);
}
