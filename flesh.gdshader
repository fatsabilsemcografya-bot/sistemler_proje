shader_type spatial;
// Vücut içi doku: kabarık yüzey, sıcak kenar ışığı ve tünelin ucundaki parıltıya karışan derinlik.
render_mode unshaded, skip_vertex_transform, cull_disabled;
uniform vec3 deep : source_color = vec3(0.55, 0.06, 0.16);
uniform vec3 base : source_color = vec3(0.95, 0.33, 0.36);
uniform vec3 rim : source_color = vec3(1.0, 0.62, 0.35);
uniform vec3 glow : source_color = vec3(1.0, 0.84, 0.55);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float fuzz = 0.7;
uniform vec2 bend = vec2(0.0);
uniform vec2 tiles = vec2(3.0, 2.0);
uniform float bump = 1.0;
uniform float gloss = 0.35;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float d = max(0.0, -w.z);
	w.xy += bend * d * d;
	wp = w.xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	VERTEX = (VIEW_MATRIX * w).xyz;
	NORMAL = normalize(mat3(VIEW_MATRIX) * wn);
}
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 n = normalize(wn);
	if (dot(n, v) < 0.0) n = -n;
	float far = clamp(-wp.z / 45.0, 0.0, 1.0);
	float h = texture(noise, UV * tiles).r;
	vec3 t = normalize(cross(vec3(0.02, 0.05, 1.0), n));
	vec3 b = cross(n, t);
	vec2 m = texture(grain, UV * tiles).rg + texture(grain, UV * tiles * 2.7).rg - 1.0;
	n = normalize(n + (t * m.x + b * m.y) * bump * (1.0 - far));
	float key = max(0.0, dot(n, normalize(vec3(0.35, 0.8, 0.55))) * 0.6 + 0.4);
	float back = max(0.0, dot(n, normalize(vec3(0.0, 0.15, -1.0))));
	float edge = pow(1.0 - max(0.0, dot(n, v)), 2.6);
	vec3 col = mix(deep, base * COLOR.rgb, clamp(key * 1.05 + (h - 0.5) * 0.7, 0.0, 1.0));
	col += rim * (edge * fuzz + back * 0.35);
	col += vec3(1.0, 0.95, 0.88) * gloss * pow(max(0.0, dot(reflect(-v, n), normalize(vec3(0.3, 0.75, 0.6)))), 26.0);
	ALBEDO = mix(col, glow, 1.0 - exp(-pow(max(0.0, -wp.z) / 62.0, 2.0)));
}
