shader_type spatial;
// Işık oyunlu sıvı: turkuaz akarsu, mide öz suyu veya kan plazması
render_mode unshaded, skip_vertex_transform;
uniform vec3 base : source_color = vec3(0.03, 0.72, 0.72);
uniform vec3 light : source_color = vec3(0.65, 1.0, 0.95);
uniform vec3 glow : source_color = vec3(1.0, 0.84, 0.55);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec2 bend = vec2(0.0);
uniform float flow = 0.0;
varying vec3 wp;
void vertex() {
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float d = max(0.0, -w.z);
	w.xy += bend * d * d;
	wp = w.xyz;
	VERTEX = (VIEW_MATRIX * w).xyz;
}
void fragment() {
	vec2 p = vec2(UV.x, UV.y + flow) * vec2(1.6, 1.0);
	float a = texture(noise, p * 0.55 + vec2(TIME * 0.02, TIME * 0.03)).r;
	float b = texture(noise, p * 0.7 - vec2(TIME * 0.025, -TIME * 0.02)).r;
	float web = pow(clamp(1.0 - abs(a - b) * 5.0, 0.0, 1.0), 5.0);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float edge = pow(1.0 - clamp(v.y, 0.0, 1.0), 3.0);
	vec3 col = mix(base * (0.55 + 0.6 * a), light, web * 0.75) + glow * edge * 0.22;
	ALBEDO = mix(col, glow, 1.0 - exp(-pow(max(0.0, -wp.z) / 58.0, 2.0)));
}
