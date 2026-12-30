shader_type canvas_item;
// A creature's membrane: a see-through film drawn by the game (scripts/bubble.gd).
// UV.x runs along the membrane, from its back end (0) to its front (1).
// UV.y runs from where it sits on the back (0) to its outer surface (1).
// Colours come from the Bubble Toad's model sheet. Widths are in the rig's own
// units (model px), so the outline scales with the art like every other line.

// 0: draped over the back. 1: a full bubble. Set by bubble.gd.
uniform float inflate = 0.0;

group_uniforms film;
// #d2e6b8 at the model sheet's opacity: over the toad's back it turns the khaki the sheet shows.
uniform vec4 film_color : source_color = vec4(0.824, 0.902, 0.722, 0.72);
uniform vec4 fold_shade : source_color = vec4(0.659, 0.784, 0.588, 0.9);   // #a8c896
uniform vec4 fold_light : source_color = vec4(0.957, 0.973, 0.902, 0.95);  // #f4f8e6
group_uniforms edge;
uniform vec4 rim_color : source_color = vec4(0.957, 0.973, 0.902, 0.95);   // the pale band inside the edge
uniform vec4 outline_color : source_color = vec4(0.129, 0.102, 0.082, 1.0); // #211a15, the house outline
uniform float outline_width = 4.5;
uniform float rim_width = 10.0;
uniform vec4 skirt_color : source_color = vec4(0.957, 0.973, 0.902, 0.55); // where it gathers on the back
uniform float skirt_width = 24.0;
group_uniforms shimmer;
uniform vec4 mint : source_color = vec4(0.659, 0.929, 0.659, 1.0);  // #a8eda8
uniform vec4 lime : source_color = vec4(0.875, 0.969, 0.616, 1.0);  // #dff79d
uniform vec4 gold : source_color = vec4(0.988, 0.820, 0.510, 1.0);  // #fcd182
uniform vec4 pink : source_color = vec4(0.949, 0.753, 0.784, 1.0);  // #f2c0c8
uniform float shimmer_width = 30.0;   // how far in from the edge the colours shift
uniform float shimmer_strength = 0.45;
uniform float shimmer_speed = 0.12;
group_uniforms glints;
uniform vec4 glint_color : source_color = vec4(0.98, 0.99, 0.94, 0.95);
uniform vec4 glint_pink : source_color = vec4(0.949, 0.753, 0.784, 0.95);

varying vec2 local;   // position in the rig's units, to measure widths

void vertex() {
	local = VERTEX;
}

// 1 inside an ellipse centred at c with radii r, turned by a (radians), in UV space.
float blob(vec2 p, vec2 c, vec2 r, float a) {
	vec2 d = p - c;
	vec2 q = vec2(cos(a) * d.x + sin(a) * d.y, -sin(a) * d.x + cos(a) * d.y) / r;
	float k = dot(q, q);
	float w = max(fwidth(k), 1e-4);
	return 1.0 - smoothstep(1.0 - w, 1.0 + w, k);
}

// 1 where f lies between a and b, with edges softened by one screen pixel.
float stripe(float f, float a, float b) {
	float w = max(fwidth(f), 1e-4);
	return smoothstep(a - w, a + w, f) - smoothstep(b - w, b + w, f);
}

// 1 closer than `width` to an edge `dist` away, with a one-pixel soft edge `aa`.
float within(float dist, float width, float aa) {
	return 1.0 - smoothstep(width - aa, width + aa, dist);
}

// The shimmer's colours, cycling smoothly: mint, lime, gold, pink.
vec4 shimmer(float t) {
	float f = fract(t) * 4.0;
	vec4 a = f < 1.0 ? mint : f < 2.0 ? lime : f < 3.0 ? gold : pink;
	vec4 b = f < 1.0 ? lime : f < 2.0 ? gold : f < 3.0 ? pink : mint;
	return mix(a, b, smoothstep(0.6, 1.0, fract(f)));
}

void fragment() {
	vec2 uv = UV;
	float unit = max(length(fwidth(local)) * 0.7071, 1e-4);   // rig units per screen pixel
	float to_edge = COLOR.r * 100.0;   // rig units to the outer surface (from bubble.gd; 100 means far)
	float to_back = COLOR.g * 100.0;   // rig units to where it sits on the back
	float aa = 0.6 * unit;
	float full = smoothstep(0.15, 0.85, inflate);
	vec4 col = film_color;

	// Folds while draped: wavy stripes along the membrane that smooth out as it fills.
	float wave = uv.y * 2.6 + 0.12 * sin(uv.x * 19.0 + 0.8) + 0.06 * sin(uv.x * 47.0 + 2.0);
	float f = fract(wave);
	float folds = 1.0 - full;
	col = mix(col, fold_shade, folds * stripe(f, 0.56, 0.70));
	col = mix(col, fold_light, folds * stripe(f, 0.78, 0.88) * smoothstep(0.1, 0.2, uv.y));

	// How near either end of the membrane this is: there its underside shows too.
	float from_end = min(uv.x, 1.0 - uv.x);
	float ends = 1.0 - smoothstep(0.06, 0.12, from_end);

	// Once full, the film gathers in a pale band where it sits on the back
	// (which the haunch and head hide), but not out at its ends.
	float gathered = full * within(to_back, skirt_width, 4.0 * aa) * (1.0 - ends);
	col = mix(col, skirt_color, gathered * skirt_color.a);

	// Shifting colours near the edge, stronger on the full bubble.
	vec4 sh = shimmer(uv.x * 2.2 + uv.y * 0.6 + TIME * shimmer_speed);
	float band = 1.0 - smoothstep(shimmer_width * 0.4, shimmer_width, to_edge);
	col.rgb = mix(col.rgb, sh.rgb, band * shimmer_strength * mix(0.4, 1.0, full));

	// Glints: a white one at the upper front and a pink one at the upper back.
	float size = mix(0.55, 1.0, full);
	col = mix(col, glint_pink, blob(uv, vec2(0.22, 0.74), vec2(0.075, 0.07) * size, -0.5) * glint_pink.a);
	col = mix(col, glint_color, blob(uv, vec2(0.78, 0.78), vec2(0.085, 0.075) * size, 0.45) * glint_color.a);

	// The pale rim, then the dark outline. Near its two ends the outline wraps
	// round the underside too; elsewhere the underside sits on the back.
	float edge = min(to_edge, mix(1e6, to_back, ends));
	col = mix(col, rim_color, within(edge, rim_width, aa) * rim_color.a);
	col = mix(col, outline_color, within(edge, outline_width, aa));
	COLOR = col;
	// Lit like the toad's own flat areas, instead of taking the key light at full strength.
	NORMAL = vec3(0.0, 0.0, 1.0);
}
