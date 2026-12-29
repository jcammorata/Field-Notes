shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D lilies : source_color, repeat_enable, filter_linear_mipmap;
uniform float ripple : hint_range(0.0, 20.0) = 8.0;
varying vec2 water;

void vertex() {
	// Water's top edge is the mirror plane. The rectangle uses world units.
	water = VERTEX;
}

void fragment() {
	float d = water.y;
	// Derivatives account for viewport stretching, HiDPI and camera zoom.
	vec2 pixel = vec2(dFdx(SCREEN_UV.x) / dFdx(water.x),
		dFdy(SCREEN_UV.y) / dFdy(water.y));
	float t = TIME * 1.3;
	float u = water.x * 0.019;
	float swell = sin(0.28 * d + 1.4 * sin(u + t) - t);
	float chop = sin(0.73 * d + sin(u * 1.8 - t) + t * 1.6);
	float wave = swell + 0.5 * chop;
	vec2 drift = vec2(ripple * wave, 4.0 * swell + 2.0 * chop) * smoothstep(0.0, 40.0, d);
	vec2 uv = SCREEN_UV + (vec2(0.0, -2.0 * d) + drift) * pixel;
	vec3 mirror = texture(scene, uv).rgb;
	vec2 pads_uv = vec2((water.x + drift.x * 0.12) / 3250.0, 0.645 + min(d, 630.0) * 0.00054);
	vec3 pads = texture(lilies, pads_uv).rgb;
	float leaf = smoothstep(0.35, 0.68, pads.r);
	vec3 deep = vec3(0.012, 0.080, 0.091);
	vec3 surface = mix(deep, mirror * vec3(0.61, 0.82, 0.87),
		0.85 - 0.52 * smoothstep(30.0, 520.0, d));
	surface += pads * 0.16;
	surface += vec3(0.13, 0.20, 0.19) * smoothstep(1.22, 1.5, wave) * (0.6 + 0.4 * sin(u * 1.6 + t));
	surface += vec3(0.11, 0.20, 0.18) * (1.0 - smoothstep(0.0, 4.0, d));
	COLOR = vec4(mix(surface, pads * 0.71, leaf), 1.0);
}
