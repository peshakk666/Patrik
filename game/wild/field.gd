extends Node
const PLACES=preload("res://wild/index.gd").PLACES
const TEAM=preload("res://wild/team.gd")
const INTRO="Pod křídlem tě šimrá stříbrná píšťalka. Dvě lišky vedle jabloně čekají, jako by tě znaly odjakživa. Na oji je vyryto tvé jméno."
var app
var ch
var team
var preview
var whistle_player=AudioStreamPlayer.new()
var phrase=AudioStreamPlayer.new()
var selected=0
var state={}
var active={}
var rolls={}
var chance=RandomNumberGenerator.new()
var local=false
var timer=0.
var age=0.
var near=-1
var opening=false
var caption
var legend
var old_zoom
var cooldown=0.
var pending=0
var pending_angle=0.
var open_page=0

func setup(world):
	app=world
	ch=app.chapter
	add_child(whistle_player)
	whistle_player.stream=preload("res://wild/call.wav")
	add_child(phrase)
	caption=app.ui.floating(Vector2(.5,1),Vector2(-485,-148),Vector2(970,44),20,app.ui.gold)
	legend=app.ui.floating(Vector2(.5,1),Vector2(-606,-95),Vector2(1212,50),17,app.ui.cream)
	for l in [caption,legend]:
		l.add_theme_color_override("font_outline_color",Color("070d18"))
		l.add_theme_constant_override("outline_size",6)
		l.hide()
	reset({})

func reset(memory):
	leave_map()
	chance.randomize()
	state=memory.get("wilderness",{})
	if not state is Dictionary:state={}
	for key in ["found","meetings"]:
		if not state.get(key) is Dictionary:state[key]={}
	selected=clampi(int(state.get("pin",0)),0,PLACES.size()-1)
	pending=0
	cooldown=0.
	age=0.
	opening=false
	rolls.clear()

func sync():
	state.pin=selected
	state.hitched=riding()
	if riding():state.angle=team.yaw
	app.memory.wilderness=state

func riding():
	return is_instance_valid(team)

func player():
	return app.village.player if app.in_village() else app.hero

func at():
	var p=player().position
	return Vector2(p.x,p.z)

func quiet():
	return app.in_village() and app.village.weather.muted

func whistle():
	if not quiet():
		whistle_player.volume_db=linear_to_db(maxf(.0001,.62*app.options.effects))
		whistle_player.play()

func note(i):
	if quiet():return
	phrase.stream=load("res://wild/string%d.wav"%posmod(i,4))
	phrase.volume_db=linear_to_db(maxf(.0001,.74*app.options.effects))
	phrase.play()

func leave_map():
	pending=0
	opening=false
	if riding():dismiss()
	if is_instance_valid(preview):preview.free()
	preview=null
	for site in active.values():
		if is_instance_valid(site):site.free()
	active.clear()
	timer=0.
	near=-1

func wake():
	app.loading=true
	app.ui.panel("loading","Sýkořice    •    První písknutí",780,178)
	app.ui.body_text(app.ui.card,INTRO)
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	app.old_world(app.ORIGIN+PLACES[0][3]+Vector2(-1.6,3.8))
	var v=app.village
	v.player.position.y=v.terrain.elevation(v.player.position)+.91
	v.weather.hours=5.72
	v.weather.apply_environment()
	v.yaw=.32
	v.iso_pitch=.58
	v.zoom=11.4
	v.move_camera(1.)
	v.avatar.rest=.96
	app.loading=false
	opening=true
	app.tracker.select_goal("field")
	selected=0
	app.memory.fragments["whistle"]=INTRO
	app.save_path("pout")
	app.ui.note("Sýkořice     /     Na píšťalce je vyryto tvoje jméno.")
	timer=0.

func make_team():
	var wagon=TEAM.new()
	var parent=app.village if app.in_village() else app.realm
	parent.add_child(wagon)
	wagon.build(app)
	return wagon

func park():
	preview=make_team()
	var p=player().position+Vector3(3.4,0,.36)
	if not preview.fit(p,-1.21):
		preview.free()
		preview=null
		return
	preview.rider.hide()
	preview.occupied=false
	preview.flash.hide()

func call_team():
	if cooldown>0 or pending!=0:return
	if app.in_village():
		var v=app.village
		if v.free or v.residents.following!="" or (v.car!=null and not riding()):
			app.ui.note("Nejdřív se vrať k Patrikovi pěšky.")
			return
	if riding():
		if absf(team.speed)>.72:app.ui.note("Zastav klávesou "+app.keys.key("brake")+" a potom stiskni "+app.keys.key("fox")+".");return
		whistle()
		pending=-1
	else:
		whistle()
		pending=1
		pending_angle=app.village.yaw if app.in_village() else app.yaw
	cooldown=.48

func summon(heading):
	if riding():return true
	var p=player()
	if is_instance_valid(preview):preview.free()
	preview=null
	var w=make_team()
	if not w.take_place(p.position,heading):
		w.free()
		app.ui.note("Lišky se sem nevejdou. Zapískej na volném prostranství.")
		return false
	team=w
	app.travel=false
	opening=false
	state.called=true
	p.velocity=Vector3.ZERO
	p.collision_layer=0
	p.collision_mask=0
	if app.in_village():
		var v=app.village
		v.car=w
		v.toggle_car_pending=false
		v.avatar.hide()
		v.walk_camera_mode=v.camera_mode
		v.walk_yaw=v.yaw
		v.walk_pitch=v.pitch
		v.set_camera_mode(0)
		v.free=false
		old_zoom=v.zoom
		v.zoom=clampf(v.zoom,11.8,18.)
		v.player.position=w.position+Vector3.UP*1.1
		v.hint=""
	else:
		app.avatar.hide()
		app.hero.position=w.position
		old_zoom=app.zoom
		app.zoom=clampf(app.zoom,12.,19.)
		app.ui.hint.text=""
		app.ui.prompt.text=""
		app.ui.signpost.text=""
		for m in app.trail:m.hide()
	app.ui.note("Rezka a Slída    ·    Obě si pamatují cestu.")
	return true

func dismiss():
	if not riding():return
	var p=player()
	var q=team.position
	team.collision_layer=0
	team.collision_mask=0
	p.collision_layer=2
	p.velocity=Vector3.ZERO
	if app.in_village():
		var v=app.village
		v.car=null
		p.collision_mask=1|4|8
		p.position=Vector3(q.x,v.terrain.elevation(q)+.925,q.z)
		v.zoom=old_zoom
		v.pitch=v.walk_pitch
		v.set_camera_mode(v.walk_camera_mode)
		v.toggle_car_pending=false
	else:
		p.position=Vector3(q.x,team.level(q),q.z)
		p.collision_mask=1
		app.avatar.show()
		app.zoom=old_zoom
	team.free()
	team=null
	if app.ui.section=="play":app.play()

func transfer(p,destination_village):
	var dir=team.yaw
	dismiss()
	if destination_village:app.old_world(p)
	else:app.arrive(p)
	pending_angle=dir
	pending=1

func steer(dt):
	var turn=int(app.keys.held(KEY_RIGHT))-int(app.keys.held(KEY_Q))
	app.yaw+=turn*dt*1.61
	team.drive(dt,float(app.keys.held(KEY_W))-float(app.keys.held(KEY_S)),float(app.keys.held(KEY_A))-float(app.keys.held(KEY_D)),app.keys.held(KEY_SPACE),null)
	app.hero.position=team.position
	app.follow(dt)

func consume(k):
	if k==KEY_K or (riding() and k==KEY_G):
		call_team()
		return true
	if riding():
		match k:
			KEY_U:team.set_lights(not team.headlights_on)
			KEY_O:whistle()
			KEY_X:team.reset_car()
			KEY_I,KEY_R,KEY_ENTER,KEY_KP_ENTER,KEY_F2,KEY_TAB,KEY_T,KEY_F8:
				app.ui.note("Zastav klávesou "+app.keys.key("brake")+" a sesedni klávesou "+app.keys.key("fox")+".")
			KEY_E,KEY_V:
				if app.in_village():return false
			_:return false
		return true
	return false

func _physics_process(dt):
	caption.hide()
	legend.hide()
	cooldown=maxf(0.,cooldown-dt)
	if app==null or app.rpg.inside() or app.loading or app.title or app.editing or app.ui.section!="play":return
	if app.in_village():
		var v=app.village
		if v.map_ui.expanded or v.target.visible or v.residents.menu.panel.visible or (v.residents.editor and (v.residents.editor.panel.visible or is_instance_valid(v.residents.editor.picker))):
			pending=0
			return
		if v.car and not riding():return
	age+=dt
	if opening:
		if age<.5 and not is_instance_valid(preview):park()
		app.village.avatar.rest=maxf(0.,1.-age*.5)
		if is_instance_valid(preview):
			for fox in preview.foxes:fox.gait(dt,0.)
		if at().distance_to(PLACES[0][3])>11.:
			opening=false
			if is_instance_valid(preview):preview.free()
			preview=null
	if pending==1:
		pending=0
		summon(pending_angle)
	elif pending==-1:
		pending=0
		dismiss()
	timer-=dt
	if timer<=0:
		timer=.24
		stream()
	if riding() and team.life<6.:
		legend.text="%s / %s    jízda a couvání     •     %s / %s    směr     •     %s    brzda     •     %s    sesednout     •     U    lucerny" % ["up","down","left","right","brake","fox"].map(func(id):return app.keys.key(id))
		legend.show()
	elif opening and age<15.:
		caption.text="První písknutí    /    Pod křídlem tě šimrá píšťalka. Obě lišky čekají na tebe."
		legend.text="%s    zapískat a nasednout      ·      %s    prozkoumat jabloň      ·      %s    deník" % [app.keys.key("fox"),app.keys.key("use"),app.keys.key("quests")]
		caption.show()
		legend.show()
const VERBS=["Zavěsit přání","Rozezvučet struny","Nabrat vodu","Přiložit do ohně","Vstoupit do světla","Dotknout se podhoubí","Nastavit souhvězdí","Dokončit obřad"]
const REPLIES=["Na nejnižší větvi přibylo zlaté jablko. Na slupce máš otisk svého křídla.","Vítr zadrnčel o poslední strunu. Tentokrát ses trefil do tónu.","Hladina se zavlnila. V odrazu už jdeš o pár kroků napřed.","Pod popelem zůstal teplý uhlík. Vzduch voní po dřevě a letní bouřce.","Na chvíli jsi viděl louku před sto lety. Stejná pěšina, docela jiné stopy.","Jeden klobouk zablikal a další mu odpověděl. Světlo pod zemí běží až do vsi.","Poslední hvězda zapadla do důlku. Nad lesem zakokrhal někdo jiný.","Kameny se rozezpívaly tak hluboko, že tě z toho lechtají pařáty."]
func stream():
	var p=at()
	near=-1
	var closest=5.45
	for i in PLACES.size():
		var s=PLACES[i]
		if s[2]!=app.in_village():continue
		var d=p.distance_to(s[3])
		if d>82. and active.has(i):
			active[i].free()
			active.erase(i)
			rolls.erase(i)
		if d<62. and not active.has(i):
			var event=0
			if i in [3,11,17,29,34,45,51]:
				event=1 if i==3 or chance.randf()<.69 else 2
			elif i!=28 and s[4] in [4,7,5,0] and i!=0:
				event=2 if i in [14,25] or chance.randf()<.48 else 0
			var node=preload("res://wild/glade.gd").new()
			var parent=app.village if app.in_village() else app.realm
			parent.add_child(node)
			node.build(self,i,event)
			rolls[i]=event
			active[i]=node
		if d<closest:
			near=i
			closest=d

func interact(i):
	if i==28:
		app.byti.underground()
		return
	var spot=PLACES[i]
	var desc=INTRO if i==0 else spot[1]+"   /   "+("Zlatá kresba stále jemně září." if state.found.has(str(i)) else "Ve vzduchu se nehybně vznáší uzel ze světla.")
	var event=rolls.get(i,0)
	if event==1:desc+="\n\nJelen shrnuje do ohně větvičky. Zajíc ti udělal trochu místa. Co když i ty patříš k jejich smečce?"
	if event==2:desc+="\n\nPostavy v kápích vyslovují jména lidí, na které se přestalo myslet. Po každém jménu následuje dlouhé ticho."
	ch.say(spot[0],desc,"book")
	if i==0 and app.rpg.phase("spring")==1:ch.option("Zalít kořeny    ·    kapka vody",app.rpg.spring)
	app.rpg.workshop.offers(i)
	ch.option(VERBS[spot[4]],resolve.bind(i,0))
	if event:ch.option("Přisednout ke zvířatům" if event==1 else "Říct své vlastní jméno",resolve.bind(i,event))
	ch.option("Odejít",ch.close)

func resolve(i,event):
	note(i+event)
	if active.has(i):active[i].awaken()
	var result=REPLIES[PLACES[i][4]]
	var key=str(i)
	var item=["apple","echo","water","ember","dust","dust","star","echo"][PLACES[i][4]]
	if event:
		key+="-"+str(event)
		result="Liška položila vedle tebe žalud. Oba se tváříte, že to nic neznamená." if event==1 else "Z lesa se ozvalo „Patriku“. Poznáš vlastní hlas, jen je o mnoho let starší."
		item="acorn" if event==1 else "echo"
	var record=state.meetings if event else state.found
	if not record.has(key):
		record[key]=true
		app.rpg.gain(item,1)
		if item=="water":app.rpg.event("spring","water")
		result+="\n\nDo brašny   ·   "+app.rpg.items[item].name
	ch.say(PLACES[i][0],result,"book")
	ch.option("Zpět na cestu",ch.close)

func pin(i,jump):
	selected=i
	if jump:app.tracker.choose("field")
	else:app.tracker.track("field")

func catalog(page=0):
	ch.say("Živá krajina","Navštívená místa    %d / %d      ·      Setkání    %d"%[state.found.size(),PLACES.size(),state.meetings.size()],"book")
	for i in range(page*7,mini(PLACES.size(),page*7+7)):
		ch.option(("◆   " if str(i) in state.found else "◇   ")+PLACES[i][0]+"     /     "+PLACES[i][1],detail.bind(i))
	if page<7:ch.option("Další místa   ›",catalog.bind(page+1))
	if page>0:ch.option("Předchozí místa",catalog.bind(page-1))
	ch.option("Deník",app.tracker.journal)
func detail(i):
	ch.say(PLACES[i][0],PLACES[i][1]+"   ·   "+("Vchod do podzemí" if i==28 else VERBS[PLACES[i][4]]),"book")
	ch.option("Sledovat",pin.bind(i,false))
	ch.option("Zpět",catalog.bind(i/7))

func go_to_pin():
	if not OS.get_cmdline_args().has("--script"):return
	var spot=PLACES[selected]
	if spot[2]:
		var p=spot[3]+Vector2(0,3.8)
		if not app.in_village():
			app.loading=true
			app.ui.panel("loading",spot[0],610,140)
			if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
			app.old_world(p+app.ORIGIN)
			app.loading=false
		else:app.village.teleport_local(p)
		var v=app.village
		v.player.position.y=v.terrain.elevation(v.player.position)+.92
		v.yaw=.29
		v.iso_pitch=.69
		v.zoom=12.2
		v.move_camera(1.)
	else:
		app.yaw=.24
		app.elevation_angle=.65
		app.zoom=12.2
		app.sight_clock=0.
		app.arrive(spot[3]+Vector2(0,3.8))
	timer=0.
	app.save_path("pout")
