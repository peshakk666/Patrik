extends SceneTree
var w
func _initialize():
	run.call_deferred()
func capture(label):
	for j in 2:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+label+".png")
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.options.glow=true
	w.apply(false)
	w.start("forest")
	await capture("les")
	w.arrive(Vector2(-1.6,1.35))
	await capture("hra")
	w.ui.dialog("again")
	await capture("mluva")
	w.ui.settings()
	await capture("volby")
	w.play()
	w.hero.hide()
	w.set_physics_process(false)
	w.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	w.camera.position=Vector3(-19,39,-112)
	w.camera.look_at(Vector3(5,14,9))
	w.camera.fov=39.
	await capture("hrad")
	w.queue_free()
	await process_frame
	quit()
