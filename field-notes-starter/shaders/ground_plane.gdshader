// The ground in front of the path, drawn as one level floor running toward the camera
// (scripts/ground_plane.gd). Each row slides at its own speed: the path's at the walking line,
// faster the lower it is on the screen, the way a floor seen from a little above moves. The
// floor's pattern grows toward the camera, blurs and sinks into the dark there, so it reads as
// one flat floor rather than steps. It's lit like the path, with pools of light flattened onto it.
//
// Things standing on the floor go in a DepthLayer whose Scroll Scale matches the row they stand
// on, so they stay put on it: a layer at scroll s stands on world row horizon + s * (walk_y - horizon)
// (with the defaults, 1.12 stands on y 731, 1.25 on y 830).
shader_type canvas_item;

// The floor's pattern seen from straight above, seamless on every side.
uniform sampler2D ground : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
// How big one copy of the pattern is on the floor at the walking line, in pixels.
uniform vec2 pattern_size = vec2(2048.0, 1024.0);
// The path's walking line, as a world y.
uniform float walk_y = 640.0;
// The screen row the floor would vanish at, above the view's top (so negative), and the column it
// vanishes toward. The row sets how fast rows speed up below the walking line: with the default,
// the bottom of a 720-tall view moves at about 1.27 while the kid is on the floor.
uniform float horizon = -120.0;
uniform float vanish_x = 640.0;
// How flattened the pattern looks at the walking line, seen from the floor (1 is not at all).
uniform float flatten = 3.0;
// The row speed where the floor has sunk into the dark: only a strip under the path stays lit,
// as in Maskborne. 1.25 is a row about 165 px under the walking line while the kid is on the floor.
uniform float dark_at = 1.25;
// Blur (in mipmap levels) and fog there; less on the way, none at the walking line.
uniform float blur = 5.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 fog_color : source_color = vec4(0.02, 0.035, 0.035, 1.0);
uniform float fog : hint_range(0.0, 1.0) = 1.0;
// Fades the floor in under the path's mossy edge: pixels below the walking line where it starts,
// and how many pixels it takes.
uniform float fade_start = 6.0;
uniform float fade_length = 12.0;
// Flattens pools of light onto the floor; 1 leaves them round.
uniform float light_squash = 2.5;
// Editor preview (the script sets these): use this view's top-left instead of the camera's.
uniform bool use_fixed_view = false;
uniform vec2 fixed_view = vec2(560.0, 160.0);

varying vec2 world;
varying vec2 view_top_left;
varying float canvas_scale;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	// The canvas puts the view's top-left at 0, in screen pixels; dividing by its scale gives
	// world pixels, so this works at any screen size or stretch.
	vec2 canvas = (CANVAS_MATRIX * vec4(world, 0.0, 1.0)).xy;
	canvas_scale = length(CANVAS_MATRIX[0].xy);
	view_top_left = use_fixed_view ? fixed_view : world - canvas / canvas_scale;
}

void fragment() {
	vec2 screen = world - view_top_left;  // from the view's top-left, in world pixels
	float walk = walk_y - view_top_left.y;  // the walking line's row on the screen
	// How fast this row slides: 1 at the walking line, growing toward the bottom.
	float s = max((screen.y - horizon) / max(walk - horizon, 1.0), 1.0);
	float near = clamp((s - 1.0) / max(dark_at - 1.0, 0.01), 0.0, 1.0);  // 0 at the walking line, 1 where it's dark
	// The spot on the floor this pixel shows. Across: magnified by s around the vanishing column,
	// so the pattern grows toward the camera. Along: rows bunch up toward the walking line.
	vec2 spot = vec2(
		(screen.x - vanish_x) / s + view_top_left.x + vanish_x,
		flatten * 600.0 * (1.0 - 1.0 / s));
	vec4 floor_color = texture(ground, spot / pattern_size, blur * near);
	vec3 col = floor_color.rgb * tint.rgb;
	col = mix(col, fog_color.rgb, fog * smoothstep(0.0, 1.0, near));
	COLOR = vec4(col, smoothstep(fade_start, fade_start + fade_length, screen.y - walk));
	// Light pools: treat rows below the walking line as farther away than they are, so a light's
	// circle lies flat on the floor.
	LIGHT_VERTEX.y += (light_squash - 1.0) * max(screen.y - walk, 0.0) * canvas_scale;
}
