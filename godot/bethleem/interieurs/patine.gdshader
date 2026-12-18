shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;

// UV2.x distingue le tissage du grain minéral. Le dégradé au pied des
// parois simule l'ombre des angles sans carte d'ombres supplémentaire.
void fragment() {
	float t = texture(grain, UV).r;
	float relief = clamp(0.81 + 0.26 * t, 0.78, 1.05);
	if (UV2.x > 0.5) {
		vec2 motif = UV * 105.0;
		vec2 masque = 1.0 - smoothstep(vec2(0.12), vec2(0.6), fwidth(motif));
		relief += dot(cos(motif * 6.283), masque) * 0.05;
	}
	ALBEDO = COLOR.rgb * relief * UV2.y;
	ROUGHNESS = 0.92;
}
