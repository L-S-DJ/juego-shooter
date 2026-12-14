shader_type spatial;
// Pase de pantalla «dibujado» (v0.4a4): contorno de tinta por profundidad, sombreado en bandas
// suaves mezclado con la imagen realista, y tinte de color por zona.
// Va en un QuadMesh hijo de la cámara con render_priority muy baja, así el fuego, las partículas
// y los carteles se dibujan después y no pierden su brillo.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 ink : source_color = vec3(0.025, 0.018, 0.02);
uniform float thickness = 1.4;
uniform float ink_strength = 0.85;
uniform float bands = 4.0;
uniform float band_mix = 0.32;
uniform float saturation = 1.18;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float tint_amount = 0.12;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float lin_depth(vec2 uv, mat4 ipm) {
	float d = texture(depth_tex, uv).r;
	vec4 v = ipm * vec4(uv * 2.0 - 1.0, d, 1.0);
	return -v.z / v.w;
}

void fragment() {
	vec2 px = thickness / VIEWPORT_SIZE;
	float c = lin_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	float l = lin_depth(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float r = lin_depth(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float u = lin_depth(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float d = lin_depth(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	// Laplaciano relativo: cero en superficies planas (el suelo en pendiente no se marca),
	// alto en siluetas y pliegues.
	float lap = abs(l + r + u + d - 4.0 * c) / max(c, 0.001);
	float edge = smoothstep(0.035, 0.11, lap);
	// Las líneas se afinan a lo lejos (cielo y bosque profundo no se ensucian).
	edge *= 1.0 - smoothstep(60.0, 90.0, c);

	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	// Bandas de luz: se cuantiza la luminancia y se mezcla con el original.
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	float q = (floor(pow(lum, 0.5) * bands + 0.5) / bands);
	q = q * q;
	vec3 banded = col * (q / max(lum, 0.0005));
	col = mix(col, banded, band_mix * smoothstep(0.004, 0.03, lum));
	// Color más vivo y tinte de la zona.
	float l2 = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l2), col, saturation);
	col = mix(col, col * tint * 1.25, tint_amount);

	ALBEDO = mix(col, ink, edge * ink_strength);
}
