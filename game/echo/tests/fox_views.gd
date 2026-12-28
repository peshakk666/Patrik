extends SceneTree
func _initialize():run.call_deferred()
func shot(key):
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+key+".png")
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await w.start("patrik")
	await shot("Jablon")
	var v=w.village
	w.wild.summon(2.61)
	v.zoom=7.6
	v.yaw=.84
	v.iso_pitch=.42
	v.move_camera(1.)
	await shot("Rezka")
	w.wild.dismiss()
	for i in [3,25,28]:
		w.wild.selected=i
		await w.wild.go_to_pin()
		w.wild.stream()
		await shot("Haj"+str(i))
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit()
