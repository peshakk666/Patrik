extends SceneTree
# Loaded by the Linux runner against the actual, unmodified Windows PCK.
func _initialize():
	verify.call_deferred()
func verify():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	for i in 4:await process_frame
	if not w.in_village() or not w.village.residents.editor.panel.visible:
		printerr("No editor");quit(2);return
	print("Editor visible, ",w.village.residents.people.size()," definitions, ",w.village.layers.Budovy.get_child_count()," village nodes")
	w.village.residents.editor.close()
	for i in 4:await physics_frame
	if w.in_village() or not w.title:quit(3);return
	w.start("forest")
	w.ui.atlas()
	w.play()
	w.arrive(Vector2(-2,1.))
	w.ui.dialog("first")
	w.ui.dialog("again")
	print("After return: ",w.ui.section,", routes ",w.geo.route.size()," terrain ",w.geo.tiles.size()," tiles")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(0)
