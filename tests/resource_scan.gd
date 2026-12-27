extends SceneTree
## Check the files in the saved project without running editor build tools.
var counts := {}
var failures := []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for folder in ["scripts", "tools", "shaders", "assets", "resources", "tests", "scenes"]:
		scan("res://" + folder)
	var file := FileAccess.open("res://reports/resource_scan.json", FileAccess.WRITE)
	var report := {"loaded": counts, "failures": failures}
	print(report)
	file.store_string(JSON.stringify(report, "  "))
	file.close()
	quit(0 if failures.is_empty() else 1)

func scan(path: String) -> void:
	for folder in DirAccess.get_directories_at(path):
		scan(path.path_join(folder))
	for name in DirAccess.get_files_at(path):
		var ext := name.get_extension()
		if ext not in ["gd", "gdshader", "tscn", "tres", "res", "glb", "gltf", "wav", "ogg", "ttf", "hdr", "png", "jpg"]:
			continue
		var item := path.path_join(name)
		var resource = load(item)
		if resource == null or (resource is GDScript and not resource.can_instantiate()):
			failures.append(item)
			continue
		if resource is PackedScene:
			var node = resource.instantiate()
			if not node:
				failures.append(item)
				continue
			if ext == "tscn":
				root.add_child(node)
				if node.has_method("shutdown"):
					node.sound.shutdown()
			node.free()
		counts[ext] = counts.get(ext, 0) + 1
