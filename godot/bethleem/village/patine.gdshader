shader_type spatial;
render_mode vertex_lighting, specular_disabled;

// L'atlas partage ses canaux entre calcaire, bois et fibres tissées.
uniform sampler2D matieres : repeat_enable, filter_linear_mipmap;
uniform bool modele = false;
uniform bool vantail = false;
varying vec2 pan;
varying vec3 matiere;
varying vec3 teinte;

void vertex() {
	vec3 position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 axe = abs(mat3(MODEL_MATRIX) * NORMAL);
	pan = axe.y > max(axe.x, axe.z) ? position.xz : vec2(axe.z > axe.x ? position.x : position.z, position.y);
	vec3 ton = modele ? pow(COLOR.rgb, vec3(0.4545)) : COLOR.rgb;
	bool bois = vantail || (!modele && ton.r < 0.66 && ton.r > ton.g);
	bool mur = modele ? !vantail : (ton.r > 0.8 && ton.g < 0.86 && ton.g > 0.56 && ton.b > 0.32);
	if (bois) {
		matiere = vec3(0.,1.,0.);
		// Planches verticales des portes, traverses et poutres horizontales.
		pan = vantail ? VERTEX.xy * 0.45 : pan.yx * 0.58;
	} else if (mur) {
		matiere = vec3(1.,0.,0.);
		pan *= vec2(0.176,0.174);
	} else {
		matiere = vec3(0.,0.,1.);
		pan *= 0.6;
	}
	teinte = ton * mix(0.69,1.0,smoothstep(0.,0.9,position.y));
}

void fragment() {
	float grain = dot(texture(matieres,pan).rgb, matiere);
	ALBEDO = teinte * (grain + 0.20);
	ROUGHNESS = 1.0;
}
