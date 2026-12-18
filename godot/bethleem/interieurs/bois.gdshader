shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D palette : source_color, filter_nearest;
varying vec2 fibres;
void vertex() {
	fibres = vec2(VERTEX.x + VERTEX.y, VERTEX.z + VERTEX.y) * vec2(1.75,0.28);
}
void fragment() {
	float nuance = texture(grain, fibres).r;
	ALBEDO = texture(palette, UV).rgb * (0.71 + 0.45 * nuance);
	ROUGHNESS = 0.87;
}
