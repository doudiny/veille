shader_type canvas_item;
render_mode unshaded;

// Dilatation du masque des acteurs choisis. Conserver une ligne franche
// près du contour et un léger halo diffus à l’extérieur.
void fragment() {
	vec3 edge = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float angle = float(i) * 0.523598776;
		vec2 direction = vec2(cos(angle), sin(angle)) * TEXTURE_PIXEL_SIZE;
		edge = max(edge, vec3(
			texture(TEXTURE, UV + direction * 2.0).a,
			texture(TEXTURE, UV + direction * 3.5).a,
			texture(TEXTURE, UV + direction * 5.5).a
		));
	}
	vec3 coverage = smoothstep(vec3(0.25), vec3(0.80), edge);
	float opacity = dot(coverage, vec3(0.72, 0.19, 0.09));
	COLOR = vec4(1.0, 1.0, 1.0, (1.0 - COLOR.a) * opacity);
}
