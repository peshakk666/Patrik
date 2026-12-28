extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/ELOHIM-stezka.png")
	w.arrive(Vector2(-2,1.22))
	w.zoom=8.35
	w.follow(1.)
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/ELOHIM-svedek.png")
	w.queue_free()
	for i in 6:await process_frame
	quit()
