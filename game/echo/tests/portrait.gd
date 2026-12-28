extends SceneTree
func _initialize():run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	w.preset(0)
	w.apply(false)
	w.rpg.line("proof")
	for i in 6:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/Ornithus.png")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit()
