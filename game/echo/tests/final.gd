extends SceneTree
var w
func _initialize():
	run.call_deferred()
func capture(label):
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+label+".png")
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await capture("ELOHIM-menu")
	w.start("forest")
	w.ui.atlas()
	await capture("ELOHIM-mapa")
	w.play()
	w.arrive(Vector2(-2,1.7))
	w.zoom=8.6
	w.follow(1.)
	await capture("ELOHIM-svedek")
	w.ui.dialog("again")
	await capture("ELOHIM-dialog")
	w.queue_free()
	for i in 6:await process_frame
	quit()
