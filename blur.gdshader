shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
void fragment(){
 COLOR = vec4(textureLod(screen, SCREEN_UV, 2.0).rgb * 0.72, 1.);
}
