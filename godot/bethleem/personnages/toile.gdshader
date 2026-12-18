shader_type spatial;
render_mode cull_disabled;

uniform sampler2D teintes : source_color, filter_nearest;
uniform sampler2D tissage : filter_linear_mipmap, repeat_enable;

void fragment() {
	float indice = floor(UV.x * 16.0);
	vec3 ton = texture(teintes, vec2((indice + 0.5) / 16.0, 0.5)).rgb;
	float matiere = texture(tissage, UV * vec2(48.0, 5.0)).r;
	if (indice == 2.0 || indice == 6.0 || indice == 11.0) {
		ton *= 0.62 + 0.60 * matiere;
	}
	if (indice == 2.0 && UV.y > 0.14 && UV.y < 0.48) {
		// Motif losangé sur le pan, interrompu par la ceinture.
		vec2 motif = abs(fract(UV * vec2(416.0, 32.0)) - 0.5);
		float dessin = abs(motif.x + motif.y - 0.33);
		float fil = 1.0 - smoothstep(0.03,0.12,dessin);
		float bande = step(abs(UV.y-0.218),0.018) + step(abs(UV.y-0.445),0.018);
		ton = mix(ton, texture(teintes, vec2(7.5/16.0, 0.5)).rgb, bande * fil * 0.85);
	}
	ALBEDO = ton;
	float metal = float(indice == 8.0);
	METALLIC = 0.56 * metal;
	ROUGHNESS = 0.91 - 0.62 * metal;
}
