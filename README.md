# RPG Story Toolkit for Godot

![RPG Story Toolkit: Story dock + Rpgst autoload](screenshots/cover.png)

A free Godot 4 plugin for [RPG Story Toolkit](https://rpgstorytoolkit.com/godot), the app where you write your game's lore, stats and dialogue. The app saves your tables and dialogue into your project as `.tres` resources on every save. This plugin makes them easy to use:

- **Story dock**: every table and condition in your project, with its records. Double-click one to open it in the Inspector. It refreshes when the app saves.
- **`Rpgst` autoload**: read any table or dialogue by name, from anywhere in your game.

```gdscript
var vesk := Rpgst.record("Characters", "CHR_VESK")   # {"ID": "CHR_VESK", "Name": "Vesk", "HP": 240, ...}
$Name.text = vesk["Name"]

for line in Rpgst.lines("Dialogue", ["CHR_ARIA", 1, 2]):   # speaker's ID, then your own fields
    $Say.text = line.value

for id in Rpgst.ids("Items"):
    print(Rpgst.record("Items", id)["Name"])
```

Names ignore case, spaces, `-` and `_`, and tables in folders can be named by path (`"world/locations"`). Also: `Rpgst.table(name)`, `Rpgst.condition(name)`, `Rpgst.records(name)`, `Rpgst.table_names()`, `Rpgst.condition_names()`.

## Set up

1. Install the plugin from the Asset Library (or copy `addons/rpg_story_toolkit` into your project) and turn it on in Project Settings → Plugins. That adds the Story dock and the `Rpgst` autoload.
2. In RPG Story Toolkit, keep your story project inside your Godot project, open File → Engine files and tick Godot.
3. Save. Your tables and dialogue appear in the Story dock and in `Rpgst`.

The plugin finds every `godot/tables` and `godot/conditions` folder the app writes, wherever your story folder is, and keeps working in exported games.

## Get the app

RPG Story Toolkit is free on Mac and Windows: [rpgstorytoolkit.com/godot](https://rpgstorytoolkit.com/godot). It also writes Unity, Unreal, RPG Maker, Ink and Yarn Spinner files.

## Licence

This plugin is MIT licensed (see LICENSE). The RPG Story Toolkit app has its own licence.

## Screenshots

Turn on Godot in the app's Engine files window. It finds your Godot project and writes `.tres` files the plugin reads:

![The Engine files window with Godot picked](screenshots/engine-files.png)

Your tables in the app, the same records the `Rpgst` autoload returns:

![A Characters table with HP, Level and Boss columns](screenshots/tables.png)
