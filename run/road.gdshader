shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 ground : source_color;
void fragment() {
	float u = abs(UV.x);
	float v = UV.y;
	float ripple = 0.036*sin(12.0*u + 1.5*sin(v*1.2)) + 0.04*cos(v*1.8);
	vec3 col = ground * (0.84 + ripple + 0.13*cos(u*2.8));
	float border = smoothstep(0.87,0.98,u);
	col = mix(col, vec3(0.017,0.052,0.12), border);
	float stripe = 1.0 - smoothstep(0.009,0.016,abs(u-0.93));
	col = mix(col, vec3(0.22,1.,0.88),stripe);
	float dash = (1.0-smoothstep(0.005,0.013,abs(u-0.83)))*smoothstep(0.23,0.26,fract(v/2.4));
	col = mix(col,vec3(1.0,0.76,0.51),dash*0.62);
	float arrow = 1.0 - smoothstep(0.06,0.09,abs(mod(v+u*3.,5.0)-1.0));
	col += vec3(0.26,0.18,0.16)*arrow*(1.0-smoothstep(0.12,0.14,u));
	ALBEDO = col;
}
