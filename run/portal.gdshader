shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
void fragment() {
	vec2 p = UV*2.0-1.0;
	float r = length(p);
	if (r > 1.0) discard;
	float phase = atan(p.y,p.x)*6.0 + 10.0*r - TIME*2.3;
	float rings = 0.5+0.5*cos(r*32.0 - 5.0*TIME + 0.8*sin(phase));
	vec3 mint = mix(vec3(0.0,0.27,0.47),vec3(0.035,1.0,0.67),r);
	ALBEDO = mix(mint,vec3(1.0,1.0,0.87),pow(1.0-r,2.6)) + rings*vec3(0.15,0.13,0.11);
}
