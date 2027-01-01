extends Node
const State=preload("res://byti/state.gd")
const NAMES=["U věčného ohně","Oko, které vidí samo sebe","Martin a rytmus před prvním úderem","Posvátná slepice a jeskyně stínů","Zahrada stvoření","Poslední myšlenka","Elohim"]
const GIFTS=["Pozorování","Naslouchání","Porozumění","Tvoření","Přítomnost"]
const KEY="patrik.fiveFlames"
const CAMP="npc.jan"
var s=State.new()
var a
var c
var r
var pulse=preload("res://byti/pulse.gd").new()
var ways=preload("res://byti/ways.gd").new()
var sites=preload("res://byti/sites.gd").new()
var record={}
var token=0
var mark
var navigation=0
var hidden:bool:
	get:return navigation!=0
var journal_open=false
var last_point=Vector2.ZERO
var pace=0.
var pending=""
var drawer=false
var age=0.
var ready_to_play=false
func setup(app):
	a=app
	c=a.chapter
	r=a.rpg
	add_child(pulse)
	add_child(sites)
	sites.init(self)
	ways.setup(self)
	process_priority=85
func reset(memory):
	ready_to_play=false
	s=State.new()
	if memory.has(KEY) and not s.restore(memory[KEY]):return false
	record=memory.get("observatory",{})
	if not record is Dictionary:record={}
	record.erase("side")
	record.erase("finished")
	pending=record.get("pending","")
	if not valid_pending(pending):pending=""
	navigation=clampi(int(record.get("navigation",1 if record.get("hidden",false)==true else 0)),0,2)
	c.enabled=true
	token+=1
	journal_open=false
	pulse.stop()
	sites.invalidate()
	project()
	a.veil.reset()
	ready_to_play=true
	return true
func sync():
	if not ready_to_play:return
	record.pending=pending
	record.hidden=hidden
	record.navigation=navigation
	a.memory[KEY]=s.snapshot()
	a.memory.observatory=record
func project():
	# Older journal readers need a count, never an independent quest state.
	for k in ["scope","sticks","letter","pip"]:
		var owned=(s.has(k) if k!="pip" else s.has("seed") and not (s.has("gift") or s.has("plant") or s.has("send")))
		if k=="scope" and s.node not in ["voda.breh","voda.ted","voda.kure","voda.svetlo"]:owned=false
		if owned:r.data.bag[k]=(1 if s.has("gate") and not s.has("service") else 2) if k=="sticks" else 1
		else:r.data.bag.erase(k)
	for i in 4:
		var id="feather"+str(i)
		if a.journey.feathers.size()>i:r.data.bag[id]=1
		else:r.data.bag.erase(id)
	r.bag.reconcile()
	if s.has("checked"):c.fire.m.field.repair=1
	sync()
func object():
	return CAMP if s.visiting else s.scene().object
func valid_pending(id):
	if s.visiting or not id is String or id in ["","hint","resume"]:return false
	return s.choices().any(func(e):return e.id==id) and s.event(id).target!=object()
func target():
	return s.event(pending).target if pending!="" else object()
func contact(id,physical,kind,rev):
	if not near(physical) or a.wild.riding() or a.loading or not ready_to_play:return false
	if physical=="fire.hen" and not s.has("outside"):return false
	if physical=="fire.courier" and not s.has("stay"):return false
	if physical in ["coop.threshold","npc.ornithus","coop.exit"] and not hen_present():return false
	if kind=="rain" and not a.memory.rain:return false
	return s.apply_event({"id":id,"revision":rev,"target":physical,"place":s.db.objects[physical].place,"type":kind})
func hen_present():
	if not r.inside() or not is_instance_valid(r.cave.hen) or not r.cave.hen.visible:return false
	return here().distance_to(Vector2(.68,r.cave.escort))<3.8
func zone():
	return "cave" if r.inside() else "obec" if a.in_village() else "hrad"
func point(key):
	var t=s.db.objects[key]
	return Vector2(t.x,t.z)
func here():
	if r.inside():return Vector2(r.cave.pt.x-r.cave.mid(r.cave.pt.y),r.cave.pt.y)
	return c.local_point()
func near(key):
	if key not in s.db.objects or zone()!=s.db.objects[key].zone:return false
	return here().distance_to(point(key))< (5.6 if key=="coop.latch" else 2.85 if key in [CAMP,"fire.embers","fire.seat","fire.echo"] else 2.25)
func title():
	return s.db.main[int(s.scene().chapter.substr(1))].title
func compass():
	var id=target()
	# The atlas always projects surface coordinates. The tracker computes
	# its own cave-local heading once underground.
	if s.db.objects[id].zone=="cave":id="coop.latch"
	return [title(),s.db.objects[id].label,s.db.objects[id].zone=="obec",point(id),"E",-8]
# Used only by the automated path suite, never bound to an input.
func travel(id=""):
	if not OS.get_cmdline_args().has("--script"):return
	if a.wild.riding() or r.inside():return
	if id=="":id=target()
	if s.db.objects[id].zone=="cave":id="coop.latch"
	var p=point(id)+Vector2(0,1.05)
	if id in [CAMP,"fire.seat","fire.echo"]:p=a.START
	if id=="coop.latch":p=point(id)+Vector2(0,3.8)
	if id=="fire.embers":p=Vector2(-2.04,.55)
	if id=="npc.martin":p=point(id)+Vector2(1.42,-.45)
	if id=="garden.drain":p=point(id)+Vector2(-1.,0.)
	if id=="pond.willow":p=point(id)+Vector2(1.,0.)
	if s.db.objects[id].zone=="obec":
		if not a.in_village():
			a.loading=true
			a.ui.panel("loading","Cesta do obcí",640,180)
			a.ui.body_text(a.ui.card,"Připravuji krajinu Žernova a Sýkořic…")
			if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
			a.old_world(p+a.ORIGIN)
			a.loading=false
		a.village.teleport_local(p)
		var v=a.village
		v.player.position.y=v.terrain.elevation(v.player.position)+.928
		v.zoom=9.6
		v.yaw=.19
		v.iso_pitch=.76
		v.move_camera(1.)
		a.play()
	else:
		a.arrive(p)
		if id.begins_with("rock.") or id=="npc.martin":c.look_at_martin()
	if c.last_scene!=int(a.in_village()):c.build()
	sites.refresh()
func advise():
	if not near(CAMP):return
	if s.has("witness"):
		c.say("Jan","Dnes sis přinesl jiné ticho.","jan")
		c.option("Zůstat u ohně",c.fire.hub)
		c.option("Na cestu",c.close)
		return
	if s.place()!=State.FIRE:
		if not contact(s.node+"/hint",CAMP,"hint",s.revision):return
		record.spoken=""
		token+=1
		record.bookmark=pending
		pending=""
		sync()
	if pending!="" and not s.visiting:
		a.ui.note(s.db.objects[target()].label)
		c.close()
	elif near(object()):show_scene()
	else:
		a.tracker.suggest("flames")
		c.close()
		a.ui.note(s.db.objects[target()].label)
func add_button(label,fn,sign=""):
	var b=a.ui.btn(c.ui,(sign+"    " if sign else "")+label,fn)
	if sign:b.add_theme_color_override("font_color",Color("fac479" if sign in ["?","!"] else "98dccf"))
	return b
func listen_first(stamp,read_line,play_voice):
	c.say("Šest dob","","martin")
	var line="martin.ticho.0"
	if read_line:
		a.ui.body_text(c.ui,a.voice.show_text(line),a.ui.cream,22)
		if play_voice:a.voice.enqueue(line)
	a.ui.body_text(c.ui,"ELOHIM    /    s. 17",a.ui.gold,15)
	var strip=a.ui.label(c.ui,"",17,a.ui.gold)
	pulse.start("gap",strip,a.options.effects,a.voice)
	a.ui.body_text(c.ui,"Sleduj šest míst. Zkus si předpovědět poslední úder. Můžeš také zavřít oči.",a.ui.silver,18)
	add_button("Přeskočit poslech a přejít k otázce",end_listen.bind(stamp))
	add_button("Ukončit meditaci a vrátit se k výběru",choose.bind("stop",stamp,s.revision,object(),"choice"))
	add_button("Pokračovat později",c.close)
	pulse.strip.set_meta("stamp",stamp)
func end_listen(stamp):
	if stamp!=token or not is_instance_valid(pulse.strip) or not pulse.strip.is_inside_tree() or s.node!="martin.ticho" or s.visiting:return
	pulse.stop()
	record.listened=true
	show_scene(true)
func show_scene(after_listening=false):
	if not near(object()) or (s.has("witness") and record.get("ended",false)):return
	if object() in ["coop.exit","coop.threshold","npc.ornithus"] and not hen_present():
		a.ui.note("Ornithus jde za tebou. Počkej na ni u prahu.")
		return
	token+=1
	journal_open=false
	var key=s.node
	var rows=s.lines()
	if key=="martin.ticho" and not s.visiting and record.get("listened",false):after_listening=true
	var speech="hint" if s.visiting else key+(".after" if after_listening else "")
	var play_voice=record.get("spoken","")!=speech
	if play_voice:
		a.voice.stop()
		record.spoken=speech
	if key=="martin.ticho" and not s.visiting:
		if not after_listening:
			listen_first(token,not rows.is_empty(),play_voice)
			return
		rows=rows.slice(mini(rows.size(),2))
	if key=="elohim.svedek":a.avatar.rest=1.
	var who="book"
	for line in rows:
		if line.speaker in ["Režie","Deník"]:continue
		who={"Jan":"jan","Patrik":"patrik","Martin":"martin","Ornithus":"hen"}.get(line.speaker,"spirit")
		break
	c.say("Janova rada" if s.visiting else title(),"",who)
	if not rows:a.ui.body_text(c.ui,s.scene().goal,a.ui.silver,18)
	var stamp=token
	a.ui.body_text(c.ui,"PĚT PLAMENŮ BYTÍ     /     "+s.db.objects[object()].label,a.ui.gold,15)
	for line in rows:
		if line.speaker=="Režie":continue
		if line.speaker=="Deník":
			a.ui.body_text(c.ui,line.text,a.ui.silver,17)
			continue
		if play_voice:a.voice.enqueue(line.id)
		var txt=a.voice.show_text(line.id)
		a.ui.body_text(c.ui,line.speaker+"   ·   "+txt,a.ui.cream if line.speaker!="Patrik" else Color("abe4dd"),20)
		if line.has("page"):a.ui.body_text(c.ui,"ELOHIM    /    s. "+str(int(line.page)),a.ui.gold,14)
	if not s.visiting:
		var pattern={"martin.ticho":"gap","martin.hra":"two","martin.duet":"steps","martin.hora":"steps","martin.hmota":"two","coop.dvere":"latch","coop.prah":"latch","byti.ticho":"gap","byti.tri":"three","byti.dva":"two","martin.puklina":"latch","voda.hear":"latch","coop.hra":"three"}.get(key,"")
		if pattern:
			var strip=a.ui.label(c.ui,"",17,a.ui.gold)
			if not after_listening:pulse.start(pattern,strip,a.options.effects,a.voice)
			else:strip.text="1    2    3    4    5    ○    /    ticho"
			add_button("Zopakovat rytmus",pulse.start.bind(pattern,strip,a.options.effects))
		if key=="martin.hra":
			add_button("Poslechnout druhé členění",rehearse)
		if key=="martin.ticho":a.ui.body_text(c.ui,"Po dvou kolech zůstane šesté místo prázdné. Můžeš odpovědět i beze zvuku.",a.ui.silver,16)
		if key=="world.free":
			record.ended=true
			sync()
			a.save_path("pout")
			add_button("Vrátit se do krajiny",finish)
			return
	for e in s.choices():
		if e.id=="hint":continue
		var sign="?" if e.id.begins_with("accept") else "!" if ("add" in e and e.add.any(func(k):return k in ["f1","f2","f3","f4","f5"])) else "›"
		add_button(e.label,choose.bind(e.id,stamp,s.revision,object(),s.event(e.id).type),sign)
	if key=="elohim.svedek":
		a.ui.body_text(c.ui,"Podél zdi se blíží malý kohout s mošnou. Z místa, kde sedával Jan, teď vidíš sám sebe.",a.ui.silver,18)
	if near(CAMP):add_button("Jiné otázky u ohně",c.fire.hub)
	add_button("Pokračovat později",c.close)
func rehearse():
	if is_instance_valid(pulse.strip):pulse.start("three",pulse.strip,a.options.effects)
func finish():
	if a.tracker.focus=="flames":a.tracker.focus=""
	c.close()
func choose(id,stamp,rev,physical,kind):
	if stamp!=token or rev!=s.revision or a.ui.section!="chapter" or not near(object()):return
	if valid_pending(id):
		pending=id
		a.tracker.suggest("flames")
		a.tracker.clock=0.
		token+=1
		c.close()
		a.ui.note("Prozkoumej místo    ·    "+s.db.objects[target()].label)
		return
	advance(id,rev,physical,kind)
func advance(id,rev,physical="",kind=""):
	if not near(target()):return false
	if pending!="" and pending!=id:return false
	if valid_pending(id) and pending=="":return false
	# Desired actions are also checked against the objects the hero is carrying.
	if s.node=="coop.dvere" and id!="shortcut" and r.count_item("sticks")<2:return false
	if s.node=="coop.hra" and not r.count_item("sticks"):return false
	if s.node=="voda.breh" and not r.count_item("scope"):return false
	if s.node=="byti.volba" and not r.count_item("pip"):return false
	if s.node=="sad.mapa" and s.has("stay") and not r.count_item("letter"):return false
	var old=s.count()
	var from=s.node
	if physical!=target() or not contact(from+"/"+id,physical,kind,rev):return false
	record.spoken=""
	record.listened=false
	token+=1
	pending=""
	if id=="resume" and valid_pending(record.get("bookmark","")):pending=record.bookmark
	if id.begins_with("accept") or id=="resume" or a.tracker.focus in ["","pin","stone"]:a.tracker.suggest("flames")
	if id=="plant":record.planted_at=a.memory.time
	if id=="sit" and from=="elohim.misto":
		a.hero.position=sites.pos("fire.seat")+Vector3(.34,.16,.23)
		a.avatar.rotation.y=PI
	if id=="welcome":
		if a.tracker.focus=="flames":a.tracker.focus=""
		a.hero.position=Vector3(-.83,0,2.1)
		a.follow(1.)
	if id=="stop":pulse.stop()
	if id=="fill":a.wild.note(1)
	if s.node=="sad.desti":a.memory.rain=true
	if s.has("rain"):a.memory.rain=false
	if from=="coop.dvere":r.data.erase("cave")
	a.tracker.goal_cache=[]
	a.tracker.clock=0.
	project()
	sites.refresh()
	a.play()
	# The cave owns the save after a transition. A second write here would
	# replace the previous backup with a half-finished change of location.
	if from not in ["coop.dvere","coop.spolu","coop.sama"]:a.save_path("pout")
	if from=="coop.dvere":
		r.enter()
	elif from in ["coop.spolu","coop.sama"]:
		r.exit_cave()
		show_scene()
	elif near(object()) and id!="resume" and not s.has("witness"):
		show_scene()
	elif s.has("witness"):
		show_scene()
	else:a.ui.note("◆   "+s.db.objects[target()].label+"     ·     "+s.scene().goal)
	if s.count()>old:a.ui.note("✦    "+GIFTS[s.count()-1]+"     /     "+a.veil.TITLES[s.count()-1])
	return true
func journal():
	a.book.open(0)
func reduce_motion():
	record.reduced=not record.get("reduced",false)
	a.book.open(4)
func chapter_page():
	c.say(title(),s.scene().goal,"book")
	if not s.has("witness"):
		var label=s.db.objects[target()].label
		a.ui.body_text(c.ui,"◆    "+label,a.ui.gold,20)
		if not r.inside():
			add_button("Přestat sledovat" if a.tracker.focus=="flames" else "Sledovat plameny",toggle)
			add_button("Ukázat na mapě",map_goal)
			if s.place()!=State.FIRE:add_button("Sledovat Jana na kompasu",pin.bind(CAMP))
		else:a.ui.body_text(c.ui,"Východ je na jihu jeskyně. Můžeš odejít i před koncem výpravy.")
		if pending!="":add_button("Zvolit jinou cestu",cancel_action)
	for i in s.count():a.ui.body_text(c.ui,"✓    "+NAMES[i+1]+"    /    "+GIFTS[i],a.ui.gold,17)
	for scene_id in s.db.scenes:
		var sc=s.db.scenes[scene_id]
		for edge in sc.choices:
			if edge.add and s.has(edge.add[0]) and edge.add[0] in ["touch","watch","hear","dance","stay","outside","ration","open","garden","council","plant","gift","keep","send","sit","witness"]:
				a.ui.body_text(c.ui,"◇    "+edge.label,a.ui.silver,17)
	add_button("Zpět do deníku",journal)
func map_goal():
	var g=compass()
	a.ui.atlas(g[3]+(a.ORIGIN if g[2] else Vector2.ZERO))
func toggle():
	a.tracker.select_goal("" if a.tracker.focus=="flames" else "flames")
	a.tracker.clock=0.
	a.tracker.goal_cache=[]
	c.close()
func cancel_action():
	pending=""
	a.tracker.clock=0.
	c.close()
func pin(id):
	record.pin=id
	a.tracker.track("pin")
func side_state(q):
	return s.side_stage(q)
func side_key(q):
	var n=side_state(q)
	return q.giver if n<0 or n>=q.steps.size() else q.steps[n].target
func side_page(q):
	var n=side_state(q)
	if n< -1:return
	var dest=side_key(q)
	var done=n>q.steps.size()
	c.say(q.name,"Dokončeno" if done else q.steps[maxi(n,0)].text if n<q.steps.size() else "Vrať se k zadavateli.","book")
	if not done:
		a.ui.body_text(c.ui,s.db.objects[dest].label,a.ui.gold,18)
		if near(dest):add_button("Přijmout úkol" if n<0 else "Odevzdat" if n==q.steps.size() else "Provést krok",side_step.bind(q,n,token,s.revision,dest))
		elif not r.inside():add_button("Sledovat na kompasu",pin.bind(q.id))
	add_button("Zavřít",c.close)
func side_step(q,n,stamp,rev,dest):
	if token!=stamp or rev!=s.revision or a.ui.section!="chapter" or n!=side_state(q):return
	if not contact(q.id+"/"+str(n),dest,"side",rev):return
	token+=1
	if q.id in s.completed:
		a.memory.fragments[q.id]=q.name
		if record.get("pin")==q.id:record.erase("pin")
	a.tracker.goal_cache=[]
	a.tracker.clock=0.
	c.close()
	a.ui.note(q.name+"    ·    "+("Dokončeno" if n==q.steps.size() else "Deník aktualizován"))
func use_target(stamp=-1,key=""):
	if stamp!=-1 and (stamp!=token or key!=target()):return
	if not near(target()):return
	if target()=="coop.latch":a.wild.latch()
	if not target().begins_with("npc."):a.veil.peck()
	if pending!="":
		var physical=key if key!="" else target()
		advance(pending,s.revision,physical,s.event(pending).type)
	else:show_scene()
func handle_fire():
	if s.has("witness") or s.place()!=State.FIRE:advise()
	else:c.fire.hub()
func underground():
	if not near("coop.latch"):return
	a.wild.latch()
	if s.has("gate"):r.enter()
	else:
		pulse.start("latch",a.ui.prompt,a.options.effects)
		a.ui.note("Uvnitř něco klaplo. Po šesti dobách se zvuk opakuje.")
func actions():
	var opts=[]
	if not s.has("witness") and near(target()):opts.append(["◆    "+s.db.objects[target()].label,use_target.bind(token,target()),point(target()),-.66])
	var i_stone=ways.current()
	if i_stone>=0:
		var stone=ways.stones[i_stone]
		opts.append(["Cestovní kámen    ·    "+stone.name,ways.menu,stone.p+stone.offset-(a.ORIGIN if a.in_village() else Vector2.ZERO)])
	if near(CAMP):
		if s.has("witness") or s.place()!=State.FIRE:opts.append(["Jan    ·    "+("U ohně" if s.has("witness") else "Požádat o radu"),advise,point(CAMP),-.24])
		opts.append(["Rozhovory u ohně",c.fire.greet if s.count()>0 else c.fire.hub,point(CAMP)])
	if zone()=="hrad" and a.meditation_close():opts.append(["Usednout k ohni",a.meditate,Vector2.ZERO])
	if r.phase("returnflow")==1 and r.echoes.on_site():
		opts.append(["Naroubovat jabloň" if r.echoes.roots() else "Vytáhnout botu z bláta",r.echoes.find,r.echoes.destination(),-.5])
	if near(CAMP) and r.phase("returnflow")==2:
		opts.append(["Jan    ·    Cestou zpátky",r.echoes.tell,point(CAMP),-.5])
	if near(CAMP) and r.phase("spring")==3:opts.append(["Jan    ·    Voda v sadu",r.echoes.jan,point(CAMP)])
	if near("npc.martin") and not r.echoes.away() and (target()!="npc.martin" or r.echoes.can_offer()):opts.append(["Martin    ·    Pozdravit",salute,point("npc.martin")])
	if not r.inside() and c.last_scene==int(a.in_village()):
		for i in 10:
			if a.in_village()!=((i>>1) in [0,2,3]):continue
			if here().distance_to(c.voice_at(i))<2.2:
				var v=c.s.book.trials[i>>1].voices[i%2]
				if i in [0,1,6,7] and s.place() in ["zernov.pond","sykorice.sad"]:continue
				opts.append([v.name+"   ·   Zastavit se",meet.bind(i,v),c.voice_at(i)])
	if near("coop.latch") and (target()!="coop.latch" or s.has("gate")):opts.append(["Sejít do kurníku" if s.has("gate") else "Naslouchat západce",underground,point("coop.latch")])
	if r.inside() and r.cave.pt.y<=3.35:opts.append(["Odejít z jeskyně",r.exit_cave,Vector2(0,1)])
	for q in s.db.side:
		if q.enabled and side_state(q) in range(-1,q.steps.size()+1) and near(side_key(q)):opts.append([q.name,side_page.bind(q),point(side_key(q))])
	if not r.inside():
		var j=a.journey.nearby()
		if j!=-2:opts.append([a.journey.route.guide if j==-1 else a.journey.SITES[j][0],a.journey.interact,a.journey.HEARTH if j==-1 else a.journey.SITES[j][3]])
		var w=a.wild.near
		if w>=0 and w!=r.ENTRY and a.wild.within(w):opts.append([r.echoes.prompt(w),a.wild.interact.bind(w),a.wild.PLACES[w][3]])
		if a.in_village():
			var sim=a.village.residents
			if sim.neighbor_near()!="" or sim.entrance_near()!="":opts.append(["Obyvatelé a dveře",sim.menu.interact])
	a.veil.layers.actions(opts)
	a.ruins.maze.actions(opts)
	a.ruins.castle.actions(opts)
	if opts.size()>1:
		var cam=a.get_viewport().get_camera_3d()
		var look=-a.flat(cam.global_basis.z).normalized() if cam else Vector2.UP
		var p=here()
		for o in opts:
			var delta=o[2]-p if o.size()>2 else Vector2.ZERO
			o.append(delta.length()-.6*delta.normalized().dot(look)+(o[3] if o.size()>3 else 0.))
		opts.sort_custom(func(x,y):return x[-1]<y[-1])
		if picked:
			var match_index=opts.find_custom(func(o):return o[0]==picked)
			if match_index<0:picked=""
			elif match_index>0:opts=opts.slice(match_index)+opts.slice(0,match_index)
	return opts
func meet(i,v):
	var memories=["U vrby bývá nejlepší světlo po dešti.","Včera jsem tu počítal kruhy na vodě. Zkus to, než se zvedne vítr.","Když skončí bubnování, projdu branou mezi skalami.","Jednou jsem tady slyšel, jak se pod sněhem probouzí potok.","Po sestře mi zůstal tenhle dopis. Chtěla bych si ho ještě jednou přečíst sama.","Pohlídám jí místo. Můžeš si zatím odpočinout vedle mě.","Nejstarší jabloň tu vysadil táta. Pamatuju, jak mi ukázal první pupen.","Vezmu polévku domů spodní pěšinou. Odtud ji sotva vidíš.","Hodiny už jsem dneska nenatáhl. Zajímalo mě, co se stane.","Když přijdeš za svítání, uvidíš z téhle strany obě věže."]
	c.say(v.name,memories[i],"spirit")
	if s.has("f3"):
		if a.veil.memory.souls.get(v.id)=="quiet":a.ui.body_text(c.ui,"Zvedne k tobě oči. Už nemusíte nic říkat.",a.ui.gold,17)
		c.option("Chceš mi ukázat, co si pamatuješ?",a.veil.layers.share.bind(i,v))
	c.option("Chvíli počkat spolu",func():c.say(v.name,"Chvíli vedle sebe stojíte beze slov.","spirit");c.option("Odejít",c.close))
	c.option("Rozloučit se",c.close)
func salute():
	if not near("npc.martin") or r.echoes.away():return
	c.say("Martin","Pojď blíž. Když budeš stát tamhle, uslyšíš jen činel. A ten už si o sobě myslí dost.","martin")
	if r.phase("lastbeat")==0 and r.echoes.can_offer():c.option("Martin a poslední doba",r.echoes.invite)
	elif r.phase("lastbeat") in [1,2]:c.option("Kde se sejdeme?",r.echoes.directions)
	if s.has("f2"):
		c.option("Co slyšíš v křemeni?",martin_echo)
	c.option("Odejít",c.close)
func martin_echo():
	var heard=a.veil.memory.seen.has("quint")
	c.say("Martin","Kvinta, přesně. Brácha ji vždycky trochu podladil. Když to zazní čistě, chybí mi ta jeho chyba." if heard else "Zkus zakokrhat u krystalu a hned se zaposlouchej. Já bych to zkusil sám, ale nechci tě připravit o práci.","martin")
	c.option("Až to uslyším, budu myslet i na něj.",c.close)
var picked=""
func cycle_target():
	var opts=actions()
	if opts.is_empty():return
	picked=opts[1%opts.size()][0]
	age=0.
func interact(alternatives=false):
	var opts=actions()
	if not opts:return
	if not alternatives or opts.size()==1:picked="";opts[0][1].call();return
	c.say("Na dosah","","book")
	for item in opts:add_button(item[0],pick.bind(item[1],token,s.revision))
	add_button("Odejít",c.close)
func pick(fn,stamp,rev):
	if token!=stamp or rev!=s.revision:return
	a.play()
	fn.call()
func blocked():
	if not a.in_village():return false
	var sim=a.village.residents
	return a.village.target.visible or a.village.map_ui.expanded or sim.menu.panel.visible or (sim.editor and (sim.editor.panel.visible or is_instance_valid(sim.editor.picker)))
func confirm_visible(choice):
	# A long speech and its options share the same scrolling folio. A blind
	# confirmation must never commit a decision below (or above) the viewport.
	var panel=a.ui.card.get_parent()
	if panel is ScrollContainer:
		var y=choice.global_position.y-panel.global_position.y
		var bottom=y+choice.size.y
		if choice.size.y<=0.:return
		if y< -1. or bottom>panel.size.y+1.:
			if y>=0. and choice.size.y>panel.size.y and y<1.:
				choice.pressed.emit()
				return
			var step=maxi(1,int(panel.size.y)-60)
			if y< -1.:panel.scroll_vertical-=mini(step,ceili(-y))
			else:panel.scroll_vertical+=mini(step,ceili(y))
			return
	choice.pressed.emit()

func key_input(e):
	if a.title or a.editing or not ready_to_play or blocked():return false
	if e is InputEventKey and e.pressed and not e.echo and a.ui.section=="play" and e.keycode==KEY_T and not e.ctrl_pressed:
		navigation=(navigation+1)%3
		a.tracker.clock=0.
		a.ui.note(["Navigace   ·   kompas a cíl","Navigace   ·   jen kompas","Navigace vypnuta"][navigation])
		return true
	if a.wild.riding():return false
	if e is InputEventMouseButton and e.pressed and a.ui.section=="chapter" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var parent=a.ui.card.get_parent()
		if parent is ScrollContainer and parent.get_global_rect().has_point(e.position):return false
		var fake=InputEventKey.new()
		fake.pressed=true
		fake.keycode=KEY_S if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else KEY_W
		return key_input(fake)
	if not e is InputEventKey or not e.pressed or e.echo:return false
	if a.get_viewport().gui_get_focus_owner() is LineEdit:return false
	var k=e.keycode
	if a.ui.section=="chapter":
		if r.inventory_open:return false
		if k==KEY_J and journal_open:c.close();return true
		if k in [KEY_W,KEY_S,KEY_UP,KEY_DOWN,KEY_E]:
			var list=[]
			for b in a.ui.card.get_children():
				if b is Button and not b.disabled:list.append(b)
			if list:
				var pos=list.find(a.get_viewport().gui_get_focus_owner())
				if k==KEY_E:
					confirm_visible(list[maxi(pos,0)])
				else:
					var direction=-1 if k in [KEY_W,KEY_UP] else 1
					if pos==-1 and direction==-1:pos=0
					list[posmod(pos+direction,list.size())].grab_focus()
			return true
	if a.ui.section!="play":return false
	journal_open=false
	if k==KEY_E:
		interact(e.shift_pressed)
		return true
	if (k==KEY_J and not e.shift_pressed) or k==KEY_F2:journal();return true
	return false
func _process(dt):
	if a==null or not ready_to_play or a.loading or a.title or a.editing:return
	sites.update(dt)
	if pulse.mode=="gap" and pulse.clock>=15.1 and is_instance_valid(pulse.strip) and pulse.strip.has_meta("stamp"):
		end_listen(pulse.strip.get_meta("stamp"))
	if a.ui.section!="play":return
	if s.node=="elohim.svedek" and near("fire.seat"):a.avatar.rest=1.
	age-=dt
	pace+=dt
	if age>0:return
	age=.12
	var p=here()
	if p.distance_to(last_point)>.86:
		if pace<1.6:
			pulse.feet.append(pace)
			if pulse.feet.size()>5:pulse.feet.pop_front()
		pace=0.
		last_point=p
	a.ui.chosen_mark.hide()
	if blocked() or a.wild.riding() or a.veil.meditation>0.:a.ui.prompt.text="";return
	var opts=actions()
	if not opts:picked=""
	if opts.size()>1 and opts[0][2] is Vector2 and zone()!="cave" and navigation!=2:
		var at=c.ground(opts[0][2])+Vector3.UP*1.85
		var cam=a.get_viewport().get_camera_3d()
		if cam and not cam.is_position_behind(at):
			a.ui.chosen_mark.position=cam.unproject_position(at)-Vector2(9,9)
			a.ui.chosen_mark.show()
	a.ui.prompt.text=("["+a.keys.key("use")+"]   "+opts[0][0]+("     ·     ["+a.keys.key("cycle")+"]  další" if opts.size()>1 else "")) if opts else ""
	if r.inside() and not opts and navigation==0 and a.tracker.focus=="flames":
		a.ui.prompt.text="◇    "+s.db.objects[target()].label+"    ·    "+str(roundi(p.distance_to(point(target()))))+" m" if s.db.objects[target()].zone=="cave" else "Východ na jihu"
