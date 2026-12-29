extends Node3D
# State and dialogue branches are adapted from the supplied Elohim II chapter.
const State=preload("res://flames/Cesta.gd")
const SPOTS=[Vector2(82,-754),Vector2(-72,-98),Vector2(98,-725),Vector2(-165,186),Vector2(-5.,0)]
const PLACES=["Žernov","Kruh ticha","Žernov","Sýkořice","Trosky"]
const HEARTH=Vector2(1.06,1.54)
const MARTIN=Vector2(-72,-94.5)
var s=State.new()
var fire=preload("res://flames/ohniste.gd").new()
var trial=preload("res://flames/zkousky.gd").new()
var app
var ui
var f
var active_nodes={}
var voices=[]
var wander=[]
var banner
var near_id=""
var last_scene=-1
var enabled=false

func setup(owner_node):
	app=owner_node
	fire.setup(self)
	trial.setup(self)
	f=app.forge
	banner=app.ui.floating(Vector2(0,0),Vector2(24,94),Vector2(500,52),16,app.ui.gold)
	banner.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	banner.hide()

func reset(data):
	s=State.new()
	fire.reset(data)
	trial.m=fire.m.field
	enabled=data.get("chapter",false)==true
	if data.get("flames") is Dictionary:s.restore(data.flames)
	last_scene=-1
	hide()
	banner.hide()

func sync():
	app.memory.chapter=enabled
	app.memory.erase("flames")

func ground(p):
	return app.village.residents.position_at(p) if app.in_village() else Vector3(p.x,app.ruins.surface(p),p.y)

func place_actor(id,pos,tint):
	if id=="martin":
		var musician=preload("res://echo/witness.gd").new()
		add_child(musician)
		musician.position=ground(pos)
		musician.setup(f,true)
		musician.rotation.y=-1.41
		f.solid(musician,Vector3.UP*.94,Vector3(.68,1.88,.68),0,true)
		voices.append(musician)
		active_nodes[id]=musician
		return musician
	var n=preload("res://echo/spirit.gd").new()
	n.profile={"id":id,"outfit":tint}
	add_child(n)
	n.position=ground(pos)+Vector3.UP*.97
	voices.append(n)
	active_nodes[id]=n
	return n

func build():
	for node in get_children():node.free()
	active_nodes.clear()
	voices.clear()
	wander.clear()
	last_scene=int(app.in_village())
	if not app.in_village():
		active_nodes["svedek"]=app.ruins.witness
		place_actor("martin",MARTIN,"634457")
	for i in 5:
		if app.in_village()!=(i in [0,2,3]):continue
		var t=s.book.trials[i]
		var p=SPOTS[i]
		if i in [0,2,3]:
			# A fixed setting separate from the rotating collectible.
			preload("res://pilgrimage/parables.gd").build(f,self,ground(p),i)
		for j in 2:
			var v=t.voices[j]
			var n=place_actor(v.id,voice_at(2*i+j),"443558" if j else "294859")
			wander.append([n,n.position,v])

func voice_at(k):
	var i=k>>1
	var off=[Vector2(2.94,1.28),Vector2(2.68,.3),Vector2(.76,3.54),Vector2(.76,3.54),Vector2(.34,3.58)][i]
	return SPOTS[i]+off*(1 if k%2 else -1)

func goal():
	if not s.active or s.chosen>=0:return "svedek"
	if s.history.size()==1 and s.martin_path<0:return "martin"
	return s.current().item.id

func title_for(id):
	if id=="svedek":return "Jan · Svědek"
	if id=="martin":return "Martin"
	for t in s.book.trials:
		if id==t.item.id:return t.item.name
		for v in t.voices:
			if id==v.id:return v.name
	return ""

func nearby():
	near_id=""
	var best=2.6
	for key in active_nodes:
		var n=active_nodes[key]
		if not n.visible:continue
		var d=app.flat(n.position).distance_to(local_point())
		if d<best:near_id=key;best=d
	if goal()=="svedek" and app.approach() and not app.in_village():near_id="svedek"
	return near_id

func local_point():
	return app.flat(app.village.player.position if app.in_village() else app.hero.position)

func _process(dt):
	if app==null:return
	if app.rpg.inside():
		banner.hide()
		return
	fire.advance(dt)
	banner.hide()
	if app.title or app.wild.riding() or app.editing or not enabled:
		hide()
		return
	if last_scene!=int(app.in_village()):build()
	show()
	for entry in wander:
		var actor=entry[0]
		var calm=app.veil.memory.souls.get(entry[2].id)=="quiet"
		var pos=entry[1]
		if calm:pos+=Vector3(.26,.0,.12)
		actor.position=actor.position.move_toward(pos,dt*.26)
	for n in voices:
		var d=local_point()-app.flat(n.position)
		n.pose(Vector3(d.x,0,d.y),0.,"TALKING" if near_id!="" and active_nodes.get(near_id)==n and app.ui.section=="chapter" else "IDLE",dt*app.veil.scale_time())
	if app.ui.section!="play":return
	if app.in_village():
		var v=app.village
		if v.map_ui.expanded or v.residents.menu.panel.visible or (v.residents.editor and v.residents.editor.panel.visible):return
func look_at_martin():
	app.yaw=2.57
	app.elevation_angle=.83
	app.sight_clock=0.
	app.zoom=7.6
	app.follow(1.)

func travel(voice=-1):
	var id=goal()
	var i=s.history.size()
	var village_target=id!="svedek" and i in [0,2,3]
	var point=Vector2(-.83,2.1) if id=="svedek" else SPOTS[i]+Vector2(-1.26,.39)
	if id=="martin":point=MARTIN+Vector2(1.,-.66)
	if voice>=0:
		i=voice>>1
		village_target=i in [0,2,3]
		point=voice_at(voice)+Vector2(1.09,0) if i!=1 else voice_at(voice)+Vector2(0,-1.03)
	if village_target:
		if app.in_village():app.village.teleport_local(point)
		else:
			app.loading=true
			app.ui.panel("loading","Pět plamenů",680,148)
			app.ui.label(app.ui.card,"Ve světle plamene se objevuje obec…",18,app.ui.silver)
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				await get_tree().process_frame
			app.loading=false
			app.old_world(point+app.ORIGIN)
		var v=app.village
		v.player.position.y=v.terrain.elevation(v.player.position)+.928
		v.zoom=9.6
		v.yaw=.19
		v.iso_pitch=.76
		v.move_camera(1.)
	else:
		app.arrive(point)
		if i==1 and id!="svedek":look_at_martin()
	if last_scene!=int(app.in_village()):build()

func close():
	sync()
	app.play()
	app.save_path("pout")

func say(title,body,who=""):
	if app.in_village():app.village.process_mode=Node.PROCESS_MODE_DISABLED
	app.travel=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if title.begins_with("Jan"):who="jan"
	if title.begins_with("Martin"):who="martin"
	if title.contains("Strážce"):who="rooster"
	if title.begins_with("Patrik") and who=="":who="patrik"
	app.ruins.witness.speaking=who=="jan"
	app.ui.folio("chapter",title,who)
	ui=app.ui.card
	if body!="":app.ui.body_text(ui,app.voice.subtitle(body))

func option(label,fn):
	var b=app.ui.btn(ui,app.voice.reply(label),fn)
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
func interact():
	app.byti.interact()
