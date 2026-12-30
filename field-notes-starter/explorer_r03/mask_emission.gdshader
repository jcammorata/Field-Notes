shader_type canvas_item;
render_mode unshaded, blend_add;

// The carved ochre material emits even in full shadow. Preserve the dark
// eye holes, the indigo inlay and the original value changes in the carving.
uniform sampler2D poses : filter_linear_mipmap, repeat_disable;
uniform vec2 mask_center;
uniform vec2 cell_origin;
uniform float strength = 1.0;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(144.0, 152.0);
	vec2 uv = (cell_origin + clamp(mask_center + p, vec2(0.5), vec2(211.5, 239.5)))
			/ vec2(textureSize(poses, 0));
	vec4 pigment = texture(poses, uv);
	float ochre = smoothstep(0.34, 0.80, pigment.r) * smoothstep(0.02, 0.15, pigment.g - pigment.b);
	vec2 q = p / vec2(26.0, 32.0);
	float carved = ochre * pigment.a * (1.0 - smoothstep(0.76, 1.13, length(q)));
	// Two continuous penumbras spread onto both the hood and the air.
	float r2 = dot(q, q);
	float bloom = 0.15 * exp(-1.1 * r2) + 0.15 * exp(-0.45 * r2);
	vec3 surface = vec3(0.26, 0.18, 0.09) * carved * (0.60 + 0.4 * pigment.g);
	vec3 scatter = vec3(1.0, 0.76, 0.38) * bloom;
	COLOR = vec4((surface + scatter) * strength, COLOR.a);
}
