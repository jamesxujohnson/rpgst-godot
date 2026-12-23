@tool
extends VBoxContainer
## The "Story" dock: every table and condition RPG Story Toolkit wrote into this
## project, with their records. Double-click one to open it in the Inspector.

const Index := preload("rpgst_index.gd")
const GUIDE := "https://rpgstorytoolkit.com/godot?utm_source=godot&utm_medium=addon"

var _tree: Tree
var _empty: Control
var _queued := false


func _ready() -> void:
	var bar := HBoxContainer.new()
	add_child(bar)
	var title := Label.new()
	title.text = "RPG Story Toolkit"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var refresh := Button.new()
	refresh.text = "Refresh"
	refresh.flat = true
	refresh.tooltip_text = "Look for story files again"
	refresh.pressed.connect(refresh_list)
	bar.add_child(refresh)
	var help := Button.new()
	help.text = "Guide"
	help.flat = true
	help.tooltip_text = "How to use RPG Story Toolkit with Godot"
	help.pressed.connect(func(): OS.shell_open(GUIDE))
	bar.add_child(help)

	_tree = Tree.new()
	_tree.hide_root = true
	_tree.columns = 2
	_tree.set_column_expand(1, false)
	_tree.set_column_custom_minimum_width(1, 90)
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.item_activated.connect(_on_activated)
	add_child(_tree)

	var box := VBoxContainer.new()
	var msg := Label.new()
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.text = ("No story files in this project yet.\n\nIn RPG Story Toolkit, open File → Engine files and tick Godot. "
		+ "Your tables and dialogue show up here as soon as you save.")
	box.add_child(msg)
	var get_app := Button.new()
	get_app.text = "Get RPG Story Toolkit (free)"
	get_app.pressed.connect(func(): OS.shell_open(GUIDE))
	box.add_child(get_app)
	_empty = box
	add_child(_empty)

	if Engine.is_editor_hint():
		EditorInterface.get_resource_filesystem().filesystem_changed.connect(_queue_refresh)
	refresh_list()


func _queue_refresh() -> void:
	if _queued:
		return
	_queued = true
	(func():
		_queued = false
		refresh_list()).call_deferred()


func refresh_list() -> void:
	_tree.clear()
	var root := _tree.create_item()
	var found := Index.scan()
	var list: Array = found["list"]
	_empty.visible = list.is_empty()
	_tree.visible = not list.is_empty()
	var heads := {}
	for kind in ["tables", "conditions"]:
		var any := list.filter(func(e): return e["kind"] == kind)
		if any.is_empty():
			continue
		var head := _tree.create_item(root)
		head.set_text(0, "Tables" if kind == "tables" else "Conditions")
		head.set_selectable(0, false)
		head.set_selectable(1, false)
		heads[kind] = head
	for e in list:
		var res: Resource = load(e["path"])
		if res == null:
			continue
		var item := _tree.create_item(heads[e["kind"]])
		item.set_text(0, e["name"])
		item.set_tooltip_text(0, e["path"])
		item.set_metadata(0, e["path"])
		item.collapsed = true
		if e["kind"] == "tables":
			var ids: PackedStringArray = res.get("ids")
			var records: Array = res.get("records")
			item.set_text(1, "%d records" % ids.size())
			for i in ids.size():
				var row := _tree.create_item(item)
				row.set_text(0, ids[i])
				var rec: Dictionary = records[i] if i < records.size() else {}
				row.set_text(1, str(rec.get("Name", "")))
				row.set_metadata(0, e["path"])
		else:
			var entries: Array = res.get("entries")
			item.set_text(1, "%d entries" % entries.size())
	for head in heads.values():
		head.collapsed = false


func get_item_count() -> int:
	var n := 0
	var it := _tree.get_root().get_first_child() if _tree.get_root() else null
	while it:
		n += it.get_child_count()
		it = it.get_next()
	return n


func _on_activated() -> void:
	var item := _tree.get_selected()
	if item == null or item.get_metadata(0) == null or not Engine.is_editor_hint():
		return
	EditorInterface.edit_resource(load(item.get_metadata(0)))
