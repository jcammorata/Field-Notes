// A depth layer's look (scripts/depth_layer.gd): its pictures, tinted, then mixed toward its fog,
// and for layers of plants, a slow sway. The layer's DepthLayer script sets these; its pictures
// share them through Use Parent Material.

uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 fog_color : source_color = vec4(0.31, 0.5, 0.44, 1.0);
uniform float fog_amount : hint_range(0.0, 1.0) = 0.0;
// How the room's ambient light has changed since the layer was tuned (1 = unchanged). Only far
// layers use it; layers next to the path take the room's light directly, like the path.
uniform vec4 ambient : source_color = vec4(1.0);

// Sway: each picture leans back and forth from where it's held (its bottom, or its top for
// hanging plants), by up to `sway` world pixels at its far end, a little out of step with its
// neighbors. 0 keeps the layer still.
uniform float sway = 0.0;
uniform float sway_speed = 0.25;  // swings per second
uniform bool sway_from_top = false;

void vertex() {
	if (sway > 0.0) {
		float reach = sway_from_top ? UV.y : 1.0 - UV.y;  // 0 where it's held, 1 at its far end
		vec2 at = MODEL_MATRIX[3].xy;  // where the picture is, so neighbors move out of step
		float phase = TIME * sway_speed * 6.2832 + at.x * 0.011 + at.y * 0.007;
		float lean = (sin(phase) + 0.35 * sin(phase * 2.3 + at.x * 0.031)) / 1.35;
		float scale = max(length(MODEL_MATRIX[0].xy), 0.001);  // so sway is in world pixels at any size
		VERTEX.x += lean * sway * reach / scale;
	}
}

void fragment() {
	// COLOR arrives as the picture's color; only its color changes, never its see-through parts.
	COLOR.rgb = mix(COLOR.rgb * tint.rgb, fog_color.rgb, fog_amount) * ambient.rgb;
}
