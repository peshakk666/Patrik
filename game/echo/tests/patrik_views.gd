extends SceneTree
var w
func _initialize():run.call_deferred()
func shot(place):
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+place+".png")
	print(place)
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await shot("P-menu")
	w.ui.music_panel()
	await shot("P-track")
	w.start("hearth")
	w.yaw=-.48
	w.zoom=7.
	w.elevation_angle=.34
	w.follow(1.)
	await shot("P-guardian")
	for k in [6,1,7,5,8]:
		await w.journey.go(k)
		await shot("P-site"+str(k))
	w.queue_free()
	for i in 3:await process_frame
	quit()
