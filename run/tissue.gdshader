shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 shadow_color : source_color;
uniform vec3 lit_color : source_color;
uniform float folds = 1.3;
uniform float drift = 0.0;

void fragment() {
	float theta = UV.x;
	float d = UV.y;
	float wave = d * folds + theta * 3.0 - TIME * drift + 1.2 * sin(theta*5.0 + d*0.52);
	float roll = 0.5 + 0.5*cos(wave);
	float top = 0.5 + 0.5*sin(theta);
	float streak = sin(17.0*theta+sin(3.0*theta+d*0.68)+d*0.45);
	float light = 0.22 + 0.50*top + 0.19*roll + 0.045*streak;
	vec3 tissue = mix(shadow_color,lit_color,light);
	float vein = abs(sin(31.0*theta+sin(7.0*theta-d*0.61)*1.5+d*0.3));
	tissue += lit_color*(0.13*pow(roll,8.0)+0.032*pow(vein,10.0));
	ALBEDO = tissue;
}
