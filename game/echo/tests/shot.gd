extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	for i in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/shoot.png")
	quit()
