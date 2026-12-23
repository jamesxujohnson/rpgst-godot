extends Node
## Autoload "Rpgst": reads the tables and conditions RPG Story Toolkit writes into
## your project, by name. Added for you when the plugin is enabled.
##
##   var vesk := Rpgst.record("Characters", "CHR_VESK")   # {"ID": "CHR_VESK", "Name": "Vesk", ...}
##   for line in Rpgst.lines("Dialogue", ["CHR_ARIA", 1, 2]):   # speaker ID, then your fields
##       print(line.value)
##
## Names match the table or file name, ignoring case, spaces, - and _.
## Nested tables can also be named by folder: "world/locations".

const Index := preload("rpgst_index.gd")

var _tables := {}
var _conditions := {}
var _list: Array = []


func _ready() -> void:
	reload()


## Scans the project again (only needed if files appear while the game runs).
func reload() -> void:
	var found := Index.scan()
	_tables = found["tables"]
	_conditions = found["conditions"]
	_list = found["list"]


## The table resource (RpgstTable), or null.
func table(name: String) -> Resource:
	return _load(_tables, name, "table")


## The condition resource (RpgstCondition, Dialogue is one), or null.
func condition(name: String) -> Resource:
	return _load(_conditions, name, "condition")


## One record as a Dictionary keyed by column label, or {} when there is none.
func record(table_name: String, id: String) -> Dictionary:
	var t := table(table_name)
	if t == null:
		return {}
	var ids: PackedStringArray = t.get("ids")
	var i := ids.find(id)
	return t.get("records")[i] if i >= 0 else {}


## Every record of a table, in the table's order.
func records(table_name: String) -> Array:
	var t := table(table_name)
	return t.get("records") if t else []


## The record IDs of a table, in order.
func ids(table_name: String) -> PackedStringArray:
	var t := table(table_name)
	return t.get("ids") if t else PackedStringArray()


## The results (lines, values, record changes) of a condition at these keys:
## the speaker's record ID first when lines have a speaker, then each field's value.
func lines(condition_name: String, keys: Array) -> Array:
	var c := condition(condition_name)
	return c.call("lookup", keys) if c else []


## Names of every table and condition found, as "world/locations".
func table_names() -> PackedStringArray:
	return _names("tables")


func condition_names() -> PackedStringArray:
	return _names("conditions")


func _names(kind: String) -> PackedStringArray:
	var out := PackedStringArray()
	for e in _list:
		if e["kind"] == kind:
			out.append(e["name"])
	return out


func _load(map: Dictionary, name: String, what: String) -> Resource:
	var path: String = map.get(Index.norm(name), "")
	if path == "":
		push_warning("Rpgst: no %s called \"%s\". Found: %s" % [what, name, ", ".join(_names(what + "s"))])
		return null
	return load(path)
