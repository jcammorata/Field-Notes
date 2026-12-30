shader_type canvas_item;

void fragment() {
	COLOR.rgb *= vec3(1.14, 1.09, 1.06);
}

// Keep the ink legible where several moths and the flower overlap. Only
// compress the explorer's highlights. The scene lights retain their falloff.
void light() {
	float lambert = max(dot(NORMAL, LIGHT_DIRECTION), 0.0);
	vec3 incident = LIGHT_COLOR.rgb * LIGHT_ENERGY * lambert;
	if (!LIGHT_IS_DIRECTIONAL) {
		incident = incident / (1.0 + 1.2 * incident);
	}
	LIGHT = vec4(COLOR.rgb * incident, LIGHT_COLOR.a);
}
