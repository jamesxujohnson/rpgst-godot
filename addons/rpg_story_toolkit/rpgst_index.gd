@tool
extends RefCounted
## Finds the files RPG Story Toolkit writes: every .tres under a godot/tables or
## godot/conditions folder, wherever your story folder sits in the project.
## Exported games keep working: binary .remap copies are found too.

const SKIP := ["addons", "android", "ios"]


## "Side Quests", "side_quests" and "side-quests" all match.
static func norm(s: String) -> String:
	return s.to_lower().replace(" ", "").replace("_", "").replace("-", "")


## Returns {"tables": {key: path}, "conditions": {key: path}, "list": [{kind, name, path}]}.
static func scan(root: String = "res://") -> Dictionary:
	var found := {"tables": {}, "conditions": {}, "list": []}
	_walk(root, found, "", "")
	return found


static func _walk(dir_path: String, found: Dictionary, kind: String, rel: String) -> void:
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	if kind != "":
		for f in d.get_files():
			var file: String = f.trim_suffix(".remap")
			if not (file.ends_with(".tres") or file.ends_with(".res")):
				continue
			var name := rel + file.get_basename()
			var path := dir_path.path_join(file)
			var bucket: Dictionary = found[kind]
			if bucket.values().has(path):
				continue
			for key in [norm(name), norm(file.get_basename())]:
				if not bucket.has(key):
					bucket[key] = path
			found["list"].append({"kind": kind, "name": name, "path": path})
	for sub in d.get_directories():
		if sub.begins_with(".") or (kind == "" and sub in SKIP):
			continue
		if kind == "" and (sub == "tables" or sub == "conditions") and dir_path.get_file() == "godot":
			_walk(dir_path.path_join(sub), found, sub, "")
		elif kind != "":
			_walk(dir_path.path_join(sub), found, kind, rel + sub + "/")
		else:
			_walk(dir_path.path_join(sub), found, "", "")
