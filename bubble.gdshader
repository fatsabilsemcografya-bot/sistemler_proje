shader_type spatial;
// Altın baloncuk
render_mode unshaded, skip_vertex_transform, blend_mix, depth_draw_never;
uniform vec2 bend = vec2(0.0);
varying vec3 wp;
varying vec3 wn;
void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	w.y += 0.35 * sin(TIME * 1.3 + w.x * 2.0);
	float d = max(0.0, -w.z);
	w.xy += bend * d * d;
	wp = w.xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	VERTEX = (VIEW_MATRIX * w).xyz;
}
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 n = normalize(wn);
	float e = pow(1.0 - max(0.0, dot(n, v)), 2.0);
	float s = pow(max(0.0, dot(reflect(-v, n), normalize(vec3(-0.4, 0.8, 0.5)))), 30.0);
	ALBEDO = mix(vec3(1.0, 0.62, 0.12), vec3(1.0, 0.93, 0.6), e) + s;
	ALPHA = clamp(0.16 + e * 0.75 + s, 0.0, 1.0);
}
