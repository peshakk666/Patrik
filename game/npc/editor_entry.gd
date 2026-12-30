extends CanvasLayer
## Session-local entrance to development mode. F8 can be reserved by the host editor.
const Editor = preload("res://npc/editor.gd")
var village
var launch := Button.new()

func setup(sim):
	village = sim
	layer = 9
	add_child(launch)
	launch.visible=not sim.world.pilgrimage
	launch.text = "Editor obyvatel  ·  F8"
	launch.tooltip_text = "Otevřít editor obyvatel  ·  F8 nebo Ctrl+Shift+I"
	launch.focus_mode = Control.FOCUS_NONE
	launch.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	launch.offset_left = 16
	launch.offset_top = -76
	launch.offset_bottom = -43
	launch.pressed.connect(toggle)
	if OS.get_cmdline_user_args().has("--npc-editor"):
		create_editor()

func create_editor():
	if village.editor == null:
		village.editor = Editor.new()
		village.add_child(village.editor)
		village.editor.setup(village)
		village.editor.panel.visibility_changed.connect(update_button)

func update_button():
	launch.visible = not village.world.pilgrimage and not village.editor.panel.visible

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var f8:bool = event.keycode == KEY_F8 or event.physical_keycode == KEY_F8
	var alternate:bool = event.ctrl_pressed and event.shift_pressed and (event.keycode == KEY_I or event.physical_keycode == KEY_I)
	if f8 or alternate:
		get_viewport().set_input_as_handled()
		var app=village.world.get_parent()
		if village.world.pilgrimage and app.has_method("in_village") and app.wild.riding():
			app.ui.note("Před úpravou obyvatel sesedni klávesou "+app.keys.key("fox")+".")
			return
		toggle()

func toggle():
	create_editor()
	var editor = village.editor
	if is_instance_valid(editor.picker):
		editor.picker.finish("")
		return
	if editor.panel.visible:
		editor.request_close()
		return
	if village.menu.panel.visible:
		village.finish()
	if village.world.map_ui.expanded:
		village.world.toggle_map()
	village.world.target.hide()
	get_viewport().gui_release_focus()
	editor.open()
