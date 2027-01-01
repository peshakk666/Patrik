extends Node
var app
var ch
var paths=preload("res://rpg/paths.gd").new()
var echoes=preload("res://rpg/echoes.gd").new()
var workshop=preload("res://rpg/workshop.gd").new()
var cave
var data={}
var items={}
var atlas
func setup(world):
	app=world
	bag.r=self
	ch=app.chapter
	atlas=JSON.parse_string(FileAccess.get_file_as_string("res://rpg/atlas.json"))
	setup_content()
	echoes.setup(self)
	paths.setup(self)
	add_child(workshop)
	workshop.init(self)
func inside():
	return is_instance_valid(cave)

const ENTRY=28
var defs={}
var chosen="spring"
var markers={}
var finale=0.
var hen
var spark=[]
var mark_timer=0.
var bag=preload("res://byti/bag.gd").new()
var inventory_open=false
var input_mode=Input.MOUSE_MODE_VISIBLE
func setup_content():
	var content=JSON.parse_string(FileAccess.get_file_as_string("res://rpg/content.json"))
	defs=content.quests
	for key in content.items:
		var v=content.items[key]
		items[key]={"name":v[0],"type":v[1],"symbol":v[2],"description":v[3]}
	reset({})

func reset(memory):
	paths.reset()
	leave_cave()
	clear_hen()
	data=memory.get("rpg",{})
	if not data is Dictionary:data={}
	for k in ["bag","log","choices"]:
		if not data.get(k) is Dictionary:data[k]={}
	# VII used phase 1 for any water and phase 2 for a finished tree.
	if int(data.get("version",1))<2:
		if phase("spring")==2:
			data.log.spring=3
			data.choices.spring="roots"
		elif phase("spring")==1 and count_item("water")>0 and memory.get("wilderness",{}).get("found",{}).get("2",false):
			gain("fox_drop",1)
			data.log.spring=2
	data.version=2
	if phase("spring")==2 and not count_item("fox_drop"):data.log.spring=1
	chosen=data.get("chosen","spring")
	if chosen not in defs:chosen="spring"
	gain("whistle",1)
	for key in defs:
		var n=phase(key)
		if n>defs[key].steps.size() or n< -1:data.log.erase(key)
	paths.visits.restore()
	finale=0.
	inventory_open=false

func sync():
	bag.reconcile()
	data.chosen=chosen
	data.underground=inside()
	if inside():data.cave=cave.snapshot()
	app.memory.rpg=data

func phase(key="coop"):
	return int(data.log.get(key,0))

func count_item(key):
	return int(data.bag.get(key,0))

const STORY=["scope","sticks","pip","letter","feather0","feather1","feather2","feather3"]
func gain(key,n):
	if n<=0 or key not in items or key in STORY:return false
	data.bag[key]=mini(1 if items[key].type in ["unikát","klíč","listina"] else 9999,count_item(key)+n)
	return true

func take(key,n,quest=false):
	if n<=0 or count_item(key)<n or key not in items or key in STORY:return false
	if not quest and items[key].type!="běžný":return false
	data.bag[key]=count_item(key)-n
	if data.bag[key]==0:data.bag.erase(key)
	return true

func eligible(key):
	if key=="lastbeat" and phase(key)==0:return echoes.can_offer()
	var d=defs[key]
	return (not d.has("after") or phase(d.after)==defs[d.after].steps.size()) and (not d.has("requires") or count_item(d.requires)>0)

func status(key):
	var n=phase(key)
	if n<0:return "Neúspěšný"
	if n==defs[key].steps.size():return "Dokončený"
	if n==0:return "Dostupný" if eligible(key) else "Nedostupný"
	if n==defs[key].steps.size()-1:return "K odevzdání"
	return "Přijatý" if n==1 else "Probíhá"

func event(key,action):
	if not defs.has(key):return false
	if key in ["spring","lastbeat","returnflow"] and not echoes.permits(key,action):return false
	var d=defs[key]
	var n=phase(key)
	if n<0 or n>=d.steps.size() or (n==0 and not eligible(key)):return false
	var step=d.steps[n]
	if action!=step[0]:return false
	if key.begins_with("own-") and not app.wild.within(int(step[2])):return false
	if key in paths.ids and not paths.permits(key,action):return false
	if step.size()>3:
		for item in step[3]:
			var amount=step[3][item]
			if item not in items or item in STORY or typeof(amount) not in [TYPE_INT,TYPE_FLOAT]:return false
			if not is_finite(amount) or amount<1 or amount!=floorf(amount) or count_item(item)<amount:return false
		for item in step[3]:take(item,int(step[3][item]),true)
	data.log[key]=n+1
	if n+1==d.steps.size():
		for item in d.reward:gain(item,int(d.reward[item]))
		if chosen==key and app.tracker.focus=="quest":app.tracker.select_goal("")
		app.ui.note("Dokončeno   ·   "+d.name)
	app.tracker.clock=0.
	mark_timer=0.
	return true

func goal(key):
	var d=defs[key]
	var k=clampi(phase(key),0,d.steps.size()-1)
	var step=d.steps[k]
	if key=="returnflow":
		var pos=[app.wild.PLACES[32][3],echoes.destination(),app.byti.point(app.byti.CAMP)][k]
		return [d.name,echoes.instruction(k),false,pos,"E",-6]
	if key=="lastbeat" and k==0:return [d.name,step[1],false,ch.MARTIN,"E",-2]
	var place=app.wild.PLACES[int(step[2])]
	if key in paths.ids:
		if k==1:return [d.name,paths.instruction(d),place[2],paths.destination(key),"",-6]
		return [d.name,place[0]+"   ·   "+step[1],place[2],place[3],app.keys.key("use"),-6]
	return [d.name,step[1],place[2],place[3],"Enter",-6]

func travel():
	if not OS.get_cmdline_args().has("--script"):return
	if inside():return
	var d=defs[chosen]
	app.wild.selected=int(d.steps[clampi(phase(chosen),0,d.steps.size()-1)][2])
	await app.wild.go_to_pin()
	app.wild.stream()

func focus(key,mode):
	if mode==2:
		app.book.map_goal(goal(key))
		return
	chosen=key
	app.tracker.track("quest")


func journal(key):
	var d=defs[key]
	var n=phase(key)
	var lines=[d.category+"     /     "+status(key),d.story,""]
	if n>=0 and n<d.steps.size() and d.steps[n].size()>3:
		for id in d.steps[n][3]:lines.append("Potřebuješ   ·   "+items[id].name+" × "+str(int(d.steps[n][3][id])))
	for i in d.steps.size():
		if i<=n:lines.append(("✓   " if i<n else "›   ")+(echoes.instruction(i) if key=="returnflow" else d.steps[i][1]))
	if key in paths.ids:
		if n==1:lines.append(paths.instruction(d))
		elif n==2:lines.append(d.finding)
		elif n==3:lines.append(d.endings[data.choices.get(key,"a")][1])
	for item in d.reward:lines.append("Odměna    ·    "+items[item].name+" × "+str(int(d.reward[item])))
	ch.say(d.name,"\n".join(lines),"book")
	if n>=0 and n<d.steps.size() and not inside() and eligible(key):
		if chosen==key and app.tracker.focus=="quest":ch.option("Přestat sledovat",app.tracker.track.bind(""))
		else:ch.option("Sledovat úkol",focus.bind(key,0))
		ch.option("Na mapě",focus.bind(key,2))
	ch.option("Zpět",app.tracker.journal if not inside() else ch.close)

func inventory():
	if inventory_open:
		inventory_open=false
		ch.close()
		Input.mouse_mode=input_mode
		return
	input_mode=Input.mouse_mode
	inventory_open=true
	bag.category=0
	show_bag()

func show_bag():
	bag.moving=-1
	bag.draw()

func inspect_item(key):
	if count_item(key)>0 and key in items:bag.selected=key
	show_bag()
func donate(key):
	if take(key,1):app.memory.awareness+=1
	show_bag()

func spring():
	echoes.water("roots")

func make_hen(parent):
	var v=preload("res://pilgrimage/bird.gd").new()
	v.holy=true
	parent.add_child(v)
	v.scale=Vector3.ONE*1.33
	v.rotation.y=PI
	v.tail.scale=Vector3.ONE*.37
	var f=app.forge
	var ivory=f.mat("e5d6b7",.19)
	var gold=f.mat("edb252",.59)
	var cloth=f.mat("682951")
	var robe=CylinderMesh.new()
	robe.top_radius=.265
	robe.bottom_radius=.51
	robe.height=.61
	f.show_mesh(v.breast,robe,Vector3(0,-.106,0),Vector3.ONE,ivory)
	f.ring(v.breast,Vector3(0,-.38,0),.508,.029,gold)
	var sash=f.ring(v.breast,Vector3.ZERO,.432,.066,cloth)
	sash.rotation.z=-.49
	f.ball(v.breast,Vector3(.19,.084,-.438),Vector3(.123,.14,.064),gold)
	for side in [-1,1]:
		for i in 7:
			var p=Vector3(sin(i*.34)*side*.273,.14,-cos(i*.34)*.317)
			f.ball(v.head,p,Vector3(.046,.16,.069),gold).rotation.z=side*.49
	return v

func tag(node,text):
	var l=Label3D.new()
	l.text=text
	node.add_child(l)
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y=1.38
	l.modulate=Color("f5cd79")
	l.font_size=64
	l.outline_size=10
	l.pixel_size=.006
	return l

func enter(restore=false):
	if inside() or app.in_village():return
	if not app.byti.s.has("gate"):return
	if not restore and not app.byti.near("coop.latch"):return
	if not restore:app.wild.latch()
	app.wild.leave_map()
	app.remove_child(app.realm)
	ch.hide()
	app.play()
	cave=preload("res://rpg/cave.gd").new()
	app.add_child(cave)
	var snap=data.get("cave",{}).duplicate()
	if not restore:
		snap.x=0.
		snap.depth=1.72
		snap.yaw=0.
	cave.build(self,snap)
	app.ui.note("Platónův kurník    /    Síň prvních příčin")
	if not restore:app.save_path("pout")

func leave_cave():
	if not inside():return
	data.cave=cave.snapshot()
	app.remove_child(cave)
	cave.queue_free()
	cave=null
	app.add_child(app.realm)
	app.camera.current=true
	app.sound.ear.make_current()
	for a in app.sound.voices.values():
		if not a.playing and DisplayServer.get_name()!="headless":a.play()
func exit_cave():
	leave_cave()
	app.byti.sites.invalidate()
	app.arrive(app.wild.PLACES[ENTRY][3]+Vector2(0,3.8))
	app.wild.stream()
	app.save_path("pout")

func clear_hen():
	if is_instance_valid(hen):hen.free()
	hen=null
	for k in spark:
		if is_instance_valid(k[0]):k[0].free()
	spark.clear()

func _process(dt):
	if app==null or app.loading or app.title or inside() or app.editing:return
	paths.sample(dt)
	mark_timer-=dt
	if mark_timer>0:return
	mark_timer=.22
	paths.markers()
	if not inside():
		for key in ["spring","lastbeat","returnflow"]:
			var n=phase(key)
			var previous=markers.get(key)
			if is_instance_valid(previous):previous.hide()
			var site=0 if key=="spring" and n!=1 else 2 if key=="spring" else 31
			var actor=ch.active_nodes.get("martin") if key=="lastbeat" and n==0 else app.wild.active.get(site)
			if key=="returnflow":
				actor=app.wild.active.get(32) if n==0 else app.ruins.witness if n==2 and not app.in_village() else null
			if not is_instance_valid(actor):continue
			var tag_name="Ozvena_"+key
			var label=actor.get_node_or_null(tag_name)
			if n>=defs[key].steps.size() or not eligible(key) or n<0:
				if label:label.hide()
				continue
			if not label:
				label=tag(actor,"?")
				label.name=tag_name
				label.position.y=2.37 if actor==ch.active_nodes.get("martin") else 2.67
			markers[key]=label
			label.text=["?","◆","!"][n]
			label.visible=not app.byti.hidden and app.ui.section=="play" and app.wild.at().distance_to(app.flat(actor.position))<26.
			label.pixel_size=.0035
			label.modulate=Color("78c6ff" if app.tracker.focus=="quest" and chosen==key else "f4c985")
	if app.in_village():
		resident_tags()
		if app.tracker.focus=="resident" and not resident_goal(data.get("resident","")):app.tracker.focus=""
	if not app.in_village():
		for row in [["feathers",app.journey.guide,app.journey.phase==0 and app.journey.feathers.size()<4]]:
			var target=row[1]
			if not is_instance_valid(target):continue
			var key=row[0]
			if not is_instance_valid(markers.get(key)):
				markers[key]=tag(target,"?")
				markers[key].position.y=1.36
			var m=markers[key]
			var d=target.global_position.distance_to(app.hero.position)
			m.visible=row[2] and d<41 and app.ui.section=="play" and not app.byti.hidden
			m.pixel_size=.0028*clampf(1.05-d*.014,.52,1.)
			m.modulate=Color("f6c361" if key==app.tracker.focus else "90efdd")

# Read the existing settlement simulation. Do not copy its wallet, actors or jobs.
func resident_offer(sim,id):
	var p=sim.people[id]
	var q=sim.quests.get(id,{})
	if q:
		if q.stage!="done":return q
		if not p.get("tasks",[]):return {}
	for task in p.get("tasks",[]):
		var done=p.get("completed_tasks",[])
		if task.key in done or task.min_affinity>p.affinity:continue
		if task.requires!="" and task.requires not in done:continue
		if task.reward>p.money or (task.action=="delivery" and p.inventory.get(task.item,0)<1):continue
		return task
	if not p.get("tasks",[]) and (p.traits["ochota"]>.15 or p.affinity>=2):
		return sim.menu.dialog.tasks[posmod(hash(id),sim.menu.dialog.tasks.size())]
	return {}

func resident_goal(id):
	if not app.in_village():return ["Vzkazy v obci","Vrať se k obcím",true,Vector2(70,-727),"J",-7]
	var sim=app.village.residents
	if id not in sim.people:return []
	var task=resident_offer(sim,id)
	if not task:return []
	var person=sim.people[id]
	if task.get("stage")=="active" and task.target in sim.people:person=sim.people[task.target]
	var pt=person.xy
	var title=sim.full(person)
	if task.get("stage")=="active" and task.action=="visit":
		pt=sim.points[sim.target_node(task.get("location",person.home))]
		title="Navštívit místo"
	return [task.name,title,true,pt,"Pravé tlačítko",-7]

func resident_tags():
	var sim=app.village.residents
	for id in sim.actors:
		var actor=sim.actors[id]
		var task=resident_offer(sim,id)
		var pin=actor.get_node_or_null("Nabidka")
		if not task:
			if pin:pin.hide()
			continue
		var distance=actor.position.distance_to(app.village.player.position)
		if not pin:
			pin=tag(actor,"?")
			pin.name="Nabidka"
		pin.visible=not app.byti.hidden and distance<24. and app.ui.section=="play" and not sim.menu.panel.visible
		pin.text={"active":"◆","return":"!"}.get(task.get("stage",""),"?")
		pin.pixel_size=.007*clampf(1.-distance*.026,.43,1.)
		pin.modulate=Color("f9ba66" if app.tracker.focus=="resident" and data.get("resident","")==id else "88dacf")

func errands():
	var sim=app.village.residents
	ch.say("Zápisky z obcí","Úkol přijmeš u jeho zadavatele. Poloha obyvatel se v průběhu dne mění.","book")
	for id in sim.quests:
		if id not in sim.people:continue
		var task=sim.quests[id]
		if task.get("stage")=="done":
			app.ui.body_text(ch.ui,"✓    "+task.name+"    /    "+sim.full(sim.people[id]))
			continue
		if task.get("stage") not in ["active","return"]:continue
		var state={"active":"na cestě","return":"k odevzdání"}.get(task.get("stage",""),"")
		ch.option(task.name+"    /    "+sim.full(sim.people[id])+"    ·    "+state,resident_detail.bind(id))
	ch.option("Deník",app.tracker.journal)
func resident_detail(id):
	var sim=app.village.residents
	var q=resident_offer(sim,id)
	if not q:errands();return
	var who=sim.people.get(q.get("target",sim.people[id].friend),sim.people[id])
	ch.say(q.name,q.request.format({"friend":sim.full(who)})+"\n\n"+resident_goal(id)[1]+"     /     "+str(int(q.reward))+" Kč","book")
	ch.option("Sledovat",follow_resident.bind(id))
	ch.option("Zpět",errands)
func follow_resident(id):
	data.resident=id
	app.tracker.track("resident")
