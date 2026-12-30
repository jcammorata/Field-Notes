extends SceneTree
## Draws SVG files to PNG with Godot's own SVG renderer, the one the importer
## uses, so the result matches the imported pictures. Run by
## make_lighting_maps.py; it doesn't need to live inside a Godot project.
## Args after "--": the output folder, then pairs of SVG path and scale.


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0]
	for i in range(1, args.size(), 2):
		var svg_path: String = args[i]
		var img := Image.new()
		var err := img.load_svg_from_string(FileAccess.get_file_as_string(svg_path), args[i + 1].to_float())
		if err != OK:
			push_error("Couldn't draw %s (error %d)" % [svg_path, err])
			continue
		img.save_png(out_dir.path_join(svg_path.get_file().get_basename() + ".png"))
	quit()
