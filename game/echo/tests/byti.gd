extends SceneTree
var w
var b
var failures=0
var checks=0
var variant=OS.get_environment("BRANCH").to_int()
var photos=OS.get_environment("PHOTOS")=="yes"
var stopped=false
func _initialize():run.call_deferred()
func expect(ok,msg):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",msg)
func snap(id):
	if not photos:return
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/V-"+id+".png")
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	w._input(e)
func btn(txt):
	for x in w.ui.card.get_children():
		if x is Button and x.text.ends_with(txt):
			x.pressed.emit()
			return true
	return false
func reload_game():
	var state=b.s.snapshot()
	var loc=b.zone()
	var pt=b.here()
	expect(w.save_path("pout"),"save")
	w.load_path("pout")
	await physics_frame
	expect(b.s.snapshot()==state,"reload history")
	expect(b.zone()==loc,"reload zone")
	expect(pt.distance_to(b.here())<.65,"reload position")
func reach():
	if b.near(b.target()):return
	var id=b.target()
	if w.rpg.inside() and b.s.db.objects[id].zone!="cave":
		w.rpg.exit_cave()
	if not w.rpg.inside():
		await b.travel()
		if b.s.db.objects[id].zone=="cave":b.underground()
	if w.rpg.inside():
		var cav=w.rpg.cave
		var goal=b.point(id)
		for j in 1210:
			if b.here().distance_to(goal)<.36:break
			var diff=goal-b.here()
			diff.x=goal.x+cav.mid(goal.y)-cav.pt.x
			cav.move(Vector3(diff.x,0,-diff.y).normalized(),1./60.,true)
		cav.refresh(.01)
		if id=="coop.exit" and not b.hen_present():
			var rev=b.s.revision
			b.use_target()
			expect(b.s.revision==rev and w.ui.section=="play","wait for Ornithus")
			for j in 128:
				if b.hen_present():break
				cav.refresh(.1)
			expect(b.hen_present(),"escort arrived")
	for x in 3:await physics_frame
	expect(b.near(id),["reach",id,b.here(),b.zone()])
func choose():
	var ids=b.s.choices().map(func(e):return e.id)
	ids.erase("hint")
	match b.s.node:
		"martin.volba":
			for id in ["matter","silence","free","secret","after","crack"]:
				if id in ids:return id
		"martin.ticho":
			if not stopped:stopped=true;return "stop"
			return ids[variant%2]
		"coop.stin":
			if variant==4 and "gear" in ids:return "gear"
			if variant==5:return "beat"
			if variant==6:return "mirror"
			if variant==7 and "wing" in ids:return "wing"
			if "dark" in ids:return "dark"
			return ids.back()
		"coop.prah":return ["leave","guide","wait"][variant%3]
		"byti.volba","sad.volba","voda.hlubina","martin.navrat","byti.ticho":return ids[variant%ids.size()]
	return ids[0]
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	b=w.byti
	w.start("chapter")
	w.preset(0);w.apply(false)
	for i in 3:await physics_frame
	key(KEY_J)
	expect(w.ui.section=="codex" and w.book.active==0 and paused,"J")
	await snap("Denik")
	key(KEY_J)
	key(KEY_E)
	expect(w.ui.section=="chapter","E directly addresses Jan")
	expect(btn("Přisednout k ohni"),"E prologue")
	key(KEY_ESCAPE)
	expect(w.ui.section=="play","close")
	w.byti.travel("npc.martin")
	expect(not b.advance("who",b.s.revision),"wrong location")
	await b.travel()
	for i in 128:
		if b.s.has("witness"):break
		if w.ui.section!="play":w.chapter.close()
		await reach()
		var node=b.s.node
		var r=w.rpg
		if b.s.has("sticks"):expect(r.count_item("sticks")==(1 if b.s.has("gate") and not b.s.has("service") else 2),"sticks "+node)
		if node=="voda.breh":expect(r.count_item("scope")==1,"scope")
		if node=="voda.hlubina":expect(r.count_item("scope")==0,"released")
		if node=="sad.mapa":expect(r.count_item("letter")==int(b.s.has("stay")),"message")
		if node=="byti.volba":expect(r.count_item("pip")==1 and not r.take("pip",1,true),"protected")
		if node=="elohim.misto":expect(r.count_item("pip")==int(not (b.s.has("gift") or b.s.has("plant") or b.s.has("send"))),"seed outcome")
		if r.inside():
			w.tracker.clock=0.
			w.tracker._process(.11)
			expect(w.tracker.visible and is_finite(w.tracker.bearing),"cave compass")
		if photos and node=="byti.volba":
			key(KEY_I)
			r.inspect_item("pip")
			await snap("Jaderko")
			key(KEY_I)
		print("TEST ",node," ",b.pending," ",b.zone()," ",b.here())
		if failures>1:break
		if b.pending!="":
			if b.pending in ["take","send","gift","plant"]:await reload_game()
			if b.pending in ["gift","send","plant"]:expect(b.near(b.target()),"seed destination")
			b.use_target()
			continue
		if node in ["voda.binah","coop.tma","martin.ticho","sad.desti","elohim.svedek"]:await reload_game()
		if node=="voda.binah":
			await b.travel("npc.jan");b.advise()
			expect(b.s.visiting,"hint")
			await reload_game()
			b.show_scene()
			expect(btn("Pokračovat v rozdělaném úkolu"),"resume")
			await reach()
		if node=="coop.doma":
			await reload_game()
			expect(r.inside() and b.hen_present(),"48 in underground")
		if node=="byti.vzpominka":expect(b.target()=="fire.embers" and b.s.has("stay"),"80 memory")
		if node=="coop.tma":
			w.rpg.exit_cave()
			await reach()
			expect(b.s.node==node,"early exit")
		if node in ["martin.volba","sad.desti","elohim.svedek","coop.meet","voda.breh","ohen.ask"]:await snap(node)
		if node=="sad.desti":
			w.memory.rain=false
			expect(not b.advance("ration",b.s.revision,b.target(),"rain"),"dry")
			w.memory.rain=true
		if node in ["voda.breh","coop.dvere","byti.volba"]:
			key(KEY_I)
			var use={"voda.breh":"scope","coop.dvere":"sticks","byti.volba":"pip"}[node]
			r.inspect_item(use)
			r.bag.use_here(use,b.s.revision)
			expect(not r.inventory_open and w.ui.section=="chapter","bag use "+node)
		else:b.use_target()
		if node in ["martin.intro","coop.prah","voda.navrat","ohen.ask","martin.ticho","elohim.epilog"]:await snap(node+"-dialog")
		if node=="martin.ticho" and stopped:
			expect(btn("Přeskočit poslech a přejít k otázce"),"skip audio")
		var rev=b.s.revision
		var id=choose()
		var edge=b.s.choices().filter(func(e):return e.id==id)[0]
		expect(btn(edge.label),[node,edge.label])
		if b.pending=="":expect(b.s.revision==rev+1,"step "+node+" "+id)
		if failures:break
	expect(b.s.has("witness") and b.s.count()==5,"ending")
	if b.s.has("witness"):
		await snap("konec")
		w.chapter.close()
		await reload_game()
		expect(b.s.has("checked") and b.record.ended,"world after ending")
		expect(b.s.has("stay")==(variant%3==0),"Ornithus")
		expect(not b.advance("welcome",b.s.revision),"single ending")
		await b.travel("npc.jan")
		b.advise()
		expect(w.ui.section=="chapter","postgame")
		w.chapter.close()
	print("BYTI ",variant," ",checks," checks, ",failures," failures")
	w.home()
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	quit(1 if failures else 0)
