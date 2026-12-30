extends SceneTree
var w
var out=OS.get_environment("DEST")
var a
var b
var err=0
func _initialize():
	if not DirAccess.dir_exists_absolute(out) or OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()
func shot(id):
	for j in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/"+id+".png")
	print("VIEW ",id," ",root.size)
func pin(i):
	w.play()
	a.selected=i
	await a.go_to_pin()
	await process_frame
	a.stream()
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	b=w.byti
	a=w.wild
	w.start("chapter")
	await process_frame
	w.tracker.select_goal("")
	var pos=a.PLACES[0][3]+w.ORIGIN
	w.book.open(1,pos)
	await process_frame
	var map=w.ui.card.get_child(-1).get_child(0)
	var row=map.features.filter(func(it):return it.get("quest")=="spring")[0]
	map.choose(row)
	await shot("atlas")
	print("HITS ",map.hits.size()," ",map.details.get_child_count()," ",map.info.text)
	map.browse()
	await shot("seznam")
	w.book.close()
	w.arrive(w.chapter.MARTIN+Vector2.RIGHT)
	await process_frame
	b.record.cadence=true
	w.rpg.echoes.invite()
	await shot("nabidka")
	w.rpg.echoes.accept_lute()
	await pin(31)
	w.zoom=8.2
	w.follow(1.)
	await shot("loutna")
	w.veil.crow_now()
	w.rpg.echoes.demo()
	await shot("puls")
	w.rpg.echoes.finish()
	await shot("rytmus")
	await pin(0)
	a.interact(0)
	w.rpg.echoes.accept_spring()
	w.play()
	w.book.open(0)
	w.book.choose("r.spring")
	await shot("vyprava")
	w.book.close()
	await pin(2)
	w.village.zoom=6.9
	w.village.move_camera(1.)
	await shot("kapka")
	a.resolve(2,0)
	await pin(0)
	w.village.zoom=7.8
	w.village.move_camera(1.)
	w.save_path("fork")
	w.rpg.echoes.dig()
	w.rpg.echoes.water("stream")
	w.play()
	await shot("potok")
	w.load_path("fork")
	await process_frame
	a.stream()
	w.rpg.echoes.water("roots")
	w.play()
	await shot("jablon")
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(err)
