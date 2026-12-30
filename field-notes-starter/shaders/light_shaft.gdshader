shader_type canvas_item;
render_mode blend_add, unshaded;

// A shaft of light falling through the canopy: soft beams of uneven width
// that widen as they fall, fade in at the top and out toward the ground, and
// shimmer slowly as if leaves high above were moving. Drawn additively, so it
// glows; unshaded, so the room's darker ambient doesn't dim it. Rotate the
// node to slant it.

uniform vec4 color : source_color = vec4(1.0, 0.7, 0.36, 1.0);
// How bright the beams are.
uniform float strength : hint_range(0.0, 2.0) = 0.6;
// Roughly how many beams across the shaft.
uniform float beams : hint_range(1.0, 12.0) = 4.0;
// How wide the top is, as a part of the bottom's width.
uniform float top_width : hint_range(0.1, 1.0) = 0.6;
// How soft the shaft's sides are.
uniform float softness : hint_range(0.01, 0.5) = 0.3;
// Where it fades in from the top, and where it starts fading out toward the bottom.
uniform float fade_in : hint_range(0.0, 0.5) = 0.08;
uniform float fade_out : hint_range(0.3, 1.0) = 0.55;
// How fast the beams shimmer. Keep it slow.
uniform float shimmer_speed : hint_range(0.0, 0.3) = 0.04;
// Changes the beams' pattern, so two shafts don't match.
uniform float pattern = 1.0;

float hash(float n) {
	return fract(sin(n * 127.1 + pattern * 311.7) * 43758.5453);
}

float noise(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

void fragment() {
	// Widen toward the bottom: squeeze x around the middle near the top.
	float width = mix(top_width, 1.0, UV.y);
	float x = (UV.x - 0.5) / width + 0.5;
	float inside = step(0.0, x) * step(x, 1.0);
	// Uneven beams that drift a little over time.
	float t = TIME * shimmer_speed;
	float b = noise(x * beams + t * 3.0) * 0.65 + noise(x * beams * 2.3 - t * 2.0 + 7.0) * 0.35;
	b = smoothstep(0.3, 0.85, b);
	float sides = smoothstep(0.0, softness, x) * smoothstep(0.0, softness, 1.0 - x);
	float along = smoothstep(0.0, fade_in, UV.y) * (1.0 - smoothstep(fade_out, 1.0, UV.y));
	// Brighter near the top, where the light comes in.
	float source = mix(1.0, 0.55, UV.y);
	float a = b * sides * along * source * strength * inside;
	COLOR = vec4(color.rgb, a);
}
