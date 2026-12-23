@tool
extends EditorPlugin
## Adds the "Story" dock and the Rpgst autoload.

const AUTOLOAD := "Rpgst"

var _dock: Control


func _dir() -> String:
	return get_script().resource_path.get_base_dir()


func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD, _dir().path_join("rpgst.gd"))


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD)


func _enter_tree() -> void:
	_dock = load(_dir().path_join("story_dock.gd")).new()
	_dock.name = "Story"
	add_control_to_dock(DOCK_SLOT_LEFT_UR, _dock)


func _exit_tree() -> void:
	if _dock:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
