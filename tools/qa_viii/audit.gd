extends SceneTree
# Sanity check the exported, imported assets rather than the editor's .godot directory.
func _initialize():
	var errors=[]
	if OS.get_environment("VI_ISOLATED")!="yes":
		quit(2)
		return
	for path in ["echo/map/dmr.bin","generated/height.f32","generated/buildings.json","echo/map/world.json","byti/project.json","rpg/lines.json","rpg/content.json","wild/stories.json"]:
		var file=FileAccess.open("res://"+path,FileAccess.READ)
		if not file or file.get_length()==0:
			errors.append(path)
			continue
		if path.ends_with(".json"):
			var data=JSON.parse_string(file.get_as_text())
			if not data:errors.append(path)
			elif path=="wild/stories.json" and data.size()!=52:errors.append("field count")
			elif path=="rpg/lines.json":
				if data.keys().filter(func(k):return k.begins_with("kraj.")).size()!=13:errors.append("dialogue count")
	for path in ["echo/elohim.tscn","echo/art/title.ttf","echo/map/atlas.png","echo/map/soil.png","Hudba/Patrik.mp3","wild/call.wav","echo/ground.gdshader","echo/foliage.gdshader","labyrinth/cliff.gdshader","labyrinth/panorama.gdshader"]:
		if not ResourceLoader.load("res://"+path):errors.append(path)
	print("PACK ",ProjectSettings.get_setting("application/config/version")," missing: ",errors)
	quit(errors.size())
