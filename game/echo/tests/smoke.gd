extends SceneTree
var w
var failed=0
var checks=0
func check(condition,label):
	checks+=1
	if not condition:
		failed+=1
		printerr("FAIL ",label)
func _initialize():
	verify.call_deferred()
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	Input.parse_input_event(e)
	await process_frame
	await process_frame

func verify():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	await physics_frame
	check(w.ui.section=="menu","menu")
	w.ui.settings()
	for quality in 4:w.preset(quality)
	w.preset(0)
	w.apply()
	w.ui.paths()
	w.start("forest")
	check(w.geo.tiles.size()>=4,"sectors")
	await physics_frame
	w.arrive(Vector2(.2,2.64))
	await physics_frame
	await key(KEY_E)
	check(w.ui.section=="chapter","E")
	w.byti.show_scene()
	check(w.ui.card.get_child_count()>1 and w.byti.s.node=="ohen.intro","choices")
	w.chapter.close()
	await key(KEY_R)
	check(w.ui.section=="rest","sit")
	w.reflect()
	w.at_fire()
	w.play()
	check(w.memory.awareness==1,"memory")
	w.arrive(Vector2(-2,0))
	await physics_frame
	for j in 35:w.move_to(Vector2(.1,0))
	print("Kontakt ohniště ",w.hero.position)
	check(w.hero.position.x< -1.3,"fire collision")
	w.load_path("ohen")
	check(w.hero.position.z>2.6 and w.memory.awareness==1,"load")
	w.play()
	w.arrive(Vector2(-19.,0.))
	for j in 82:w.move_to(Vector2(0,.1))
	check(absf(w.hero.position.y-2.28)<.04,"stairs")
	w.arrive(Vector2(-11.,-12.))
	for j in 50:w.move_to(Vector2(0,.1))
	check(w.hero.position.z> -8.,"arch")
	await key(KEY_F8)
	for i in 3:await physics_frame
	check(w.in_village() and w.village.residents.editor.panel.visible,"open editor")
	check(w.village.residents.people.size()>=8,"population")
	await key(KEY_F8)
	for i in 4:await physics_frame
	check(not w.in_village() and w.ui.section=="play","return")
	w.start("village")
	await physics_frame
	check(w.in_village() and w.village.loaded,"V11 loaded")
	w.village.teleport_local(Vector2(1969,-2567)-w.ORIGIN)
	for i in 5:await physics_frame
	check(not w.in_village() and w.hero.position.z> -2580,"boundary")
	w.home()
	w.ui.slots()
	check(w.has_save(),"continue")
	print("ELOHIM ",checks," checks, ",failed," failures")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(1 if failed else 0)
