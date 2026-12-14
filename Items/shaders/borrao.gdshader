shader_type canvas_item;

uniform sampler2D Tela : hint_screen_texture, filter_linear_mipmap;
uniform float Intencidade : hint_range(0.5, 5.0) = 1.5;

uniform vec4 cor : source_color;
uniform float valor : hint_range(0.0, 1.0, 0.1);
uniform float alpha : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 borrao = textureLod(Tela, SCREEN_UV, Intencidade);
	vec4 texturaCor = texture(TEXTURE, UV);
	texturaCor.a *= alpha;
	vec4 corBase = vec4(borrao.rgb, texturaCor.a);
	COLOR = mix(corBase, cor, valor);
	COLOR.a = texturaCor.a;
}
