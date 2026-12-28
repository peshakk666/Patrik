extends SceneTree
var w
func _initialize():run.call_deferred()
func shot(place):
	for j in 2:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+place+".png")
	print(place)
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await shot("CESTA")
	w.ui.music_panel()
	await shot("Pisen")
	w.start("hearth")
	await shot("Ohen")
	var c=w.chapter
	var t=w.tracker
	t.leaf(0)
	await shot("List")
	t.journal()
	await shot("Denik")
	c.near_id="svedek"
	c.interact()
	await shot("Jan")
	t.track("echo")
	await t.travel()
	await shot("V_kruhu")
	c.nearby()
	c.interact()
	await shot("Martin")
	t.martin()
	await shot("Ladicka")
	t.begin()
	await t.travel()
	await shot("Olivin")
	for i in [6,7,8,5]:
		t.focus="site"
		t.selected=i
		await w.journey.go(i)
		await shot("Obrad"+str(i))
	w.chapter.s.offer("svedek","trosky_ohen")
	t.focus="flames"
	await t.travel()
	for a in 20:await physics_frame
	await shot("Hleditko")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit()
