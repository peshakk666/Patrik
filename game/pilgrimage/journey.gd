extends Node
const Site=preload("res://pilgrimage/sites.gd")
const SITES=Site.SITES
const HEARTH=Vector2(-.37,-2.62)
var app
var ch
var guide
var prompt
var bell=AudioStreamPlayer.new()
var clock=0.
var route=JSON.parse_string(FileAccess.get_file_as_string("res://flames/pout.json"))
var feathers=[]
var phase=0
var choice=0
var visited={}
var closest=-2

func setup(owner):
	app=owner
	ch=app.chapter
	guide=preload("res://pilgrimage/bird.gd").new()
	guide.holy=true
	app.realm.add_child(guide)
	guide.scale=Vector3.ONE*1.75
	guide.position=Vector3(HEARTH.x,.89*1.75,HEARTH.y)
	guide.rotation.y=-2.03
	prompt=app.ui.floating(Vector2(.5,1),Vector2(-450,-137),Vector2(900,40),17,app.ui.gold)
	prompt.hide()
	add_child(bell)
	bell.stream=load("res://echo/sound/bell.wav")

func reset(memory):
	var data=memory.get("pilgrimage",{})
	feathers=[]
	phase=0
	choice=0
	visited={}
	if not data is Dictionary or not data.get("feathers") is Array:return
	if data.feathers.size()>4:return
	for i in data.feathers:
		if not ch.s.valid_number(i) or int(i) not in [0,1]:return
	for value in data.feathers:feathers.append(int(value))
	phase=clampi(int(data.get("phase",0)),0,2) if feathers.size()<4 else 0
	choice=clampi(int(data.get("choice",0)),0,1)
	if data.get("visited") is Dictionary:visited=data.visited.duplicate()

func sync():
	app.memory.pilgrimage={"feathers":feathers.duplicate(),"phase":phase,"choice":choice,"visited":visited.duplicate()}

func nearby():
	var v=app.in_village()
	var p=app.flat(app.village.player.position if v else app.hero.position)
	if not v and p.distance_to(HEARTH)<3.64:return -1
	for i in SITES.size():
		if SITES[i][2]==v and p.distance_to(SITES[i][3])<=3.35:return i
	return -2

func _process(dt):
	if app.rpg.inside():
		prompt.hide()
		return
	clock+=dt
	if not app.in_village():
		var d=guide.position.direction_to(app.hero.position)
		d.y=0.
		guide.animate(Vector3.ZERO,0.,dt)
		if app.title:
			guide.position=Vector3(1.42,2.38*.89,-2.62)
			guide.scale=Vector3.ONE*2.38
			guide.rotation.y=2.28
		else:
			guide.position=Vector3(HEARTH.x,.89*1.75,HEARTH.y)
			guide.scale=Vector3.ONE*1.75
		if not app.title and app.hero.position.distance_to(guide.position)<7.:
			guide.rotation.y=lerp_angle(guide.rotation.y,atan2(-d.x,-d.z),minf(1,dt*1.7))
		elif not app.title:guide.rotation.y=lerp_angle(guide.rotation.y,-2.03,minf(1,dt))
		guide.halo.visible=app.ui.section not in ["chapter","dialog"]
	prompt.hide()
	if app.title or app.wild.riding() or app.editing or app.ui.section!="play":return
	if app.in_village():
		var v=app.village
		if v.map_ui.expanded or v.target.visible or v.car or v.residents.menu.panel.visible or (v.residents.editor and v.residents.editor.panel.visible):return
	closest=nearby()
	if closest==-2:return
func journal():
	app.tracker.journal()

func atlas():
	ch.say("Místa obřadů","Vyber místo pro sledování. U znamení stiskni E.","book")
	for i in SITES.size():
		var s=SITES[i]
		ch.option(("✦   " if visited.has(str(i)) else "○   ")+s[1]+"   /   "+s[0],app.tracker.visit.bind(i))
	ch.option("Zpět",journal)
	ch.option("Zavřít",ch.close)

func go(i):
	if not OS.get_cmdline_args().has("--script"):return
	if app.loading:return
	if app.in_village() and app.village.car!=null:
		app.ui.note("Nejprve vystup z auta.")
		return
	ch.sync()
	sync()
	app.play()
	if i==-1:
		app.arrive(HEARTH+Vector2(-1.86,.24))
		app.avatar.rotation.y=-1.74
		app.yaw=-.06
		app.sight_clock=0.
		app.zoom=9.
		app.elevation_angle=.67
		app.follow(1.)
	elif SITES[i][2]:
		var place=SITES[i][3]+Vector2(0,2.38)
		if not app.in_village():
			app.loading=true
			app.ui.panel("loading",SITES[i][1],636,144)
			app.ui.label(app.ui.card,"Obec vyvstává z mlhy…",19,app.ui.cream)
			if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
			app.old_world(place+app.ORIGIN)
			app.loading=false
		else:app.village.teleport_local(place)
		app.village.player.position.y=app.village.terrain.elevation(app.village.player.position)+.928
		app.village.yaw=.32
		app.village.zoom=11.
		app.village.iso_pitch=.69
		app.village.move_camera(1.)
	else:
		app.arrive(SITES[i][3]+Vector2(0,2.38))
		app.yaw=.24
		app.sight_clock=0.
		app.elevation_angle=.61
		app.zoom=10.4
		app.follow(1.)
	app.save_path("pout")

func interact():
	var at=nearby()
	if at==-2:return
	if at==-1:
		guide_dialog()
		return
	var s=SITES[at]
	visited[str(at)]=true
	app.memory.fragments["ritual"+str(at)]=s[5]
	for node in get_tree().get_nodes_in_group("patrik_sites"):
		if node.index==at:node.pulse=3.0
	var player=app.village.avatar if app.in_village() else app.avatar
	player.peck=.6
	if not app.in_village() or not app.village.weather.muted:
		bell.pitch_scale=[.72,.52,.9,.82,.39,.61,.8,.36,.44,.77][at]
		bell.volume_db=linear_to_db(maxf(.0001,.34*app.options.effects))
		bell.play()
	if phase==1 and feathers.size()==at:
		var q=route.quests[at]
		ch.say(q.place,q.scene,"patrik")
		ch.trial.plate(5+at)
		app.ui.body_text(ch.ui,q.probe,app.ui.gold,18)
		for k in 2:ch.option(q.tests[k],probe.bind(at,k))
	else:
		ch.say(s[0],s[5])
		if at<4 and feathers.size()<=at:ch.option("Sledovat Strážce úsvitu",app.tracker.track.bind("guide"))
		if at>=4:ch.option(["Naslouchat hladině","Rozeznít třetí zvon","Obětovat stín","Dovolit krokům odejít","Posadit se mezi ně","Vrátit večer"][at-4],ritual.bind(at))
	ch.option("Odejít",ch.close)

func probe(i,k):
	if phase!=1 or feathers.size()!=i:return
	var q=route.quests[i]
	ch.fire.m["pero"+str(i)]=k
	ch.fire.speech(q.place,"pero."+str(i)+".discovery"+str(k),"patrik")
	ch.trial.plate(5+i)
	if i==0:ch.trial.beat(0,.82)
	if i==1 and k==0:ch.trial.beat(-1,.72)
	if i==3:ch.trial.beat(2,.8)
	app.ui.body_text(ch.ui,verse(i*2+1).strip_edges(),app.ui.gold,17)
	for pick in 2:ch.option(q.actions[pick],resolve.bind(pick))
	ch.option("Vyzkoušet to znovu",interact)
	ch.option("Odejít",ch.close)

func ritual(i):
	var line=["Tvé jméno se vrátilo o hlas starší.","Po vsi se rozlilo ráno.","Ve větvích zůstalo světlo dvou měsíců.","Z lesa odešla barva. Mezi kmeny zůstala jen mlha.","V prázdných kápích se rozsvítilo. Vesnice usnula.","Večer znovu začal."][i-4]
	if app.in_village():
		app.village.weather.hours={4:23.4,5:6.25,8:1.55,9:18.4}[i]
		app.village.weather.apply_environment()
	else:
		app.options.atmosphere=6 if i==6 else 5
		app.env.apply(app.options)
	app.memory.fragments["ritual"+str(i)]=line
	ch.fire.m["ritual"+str(i)]=true
	ch.close()
	app.ui.note(line)

func verse(i):
	return "\n\n♪   "+route.songs[i][0]+"\n"+route.songs[i][1]

func guide_dialog():
	var i=feathers.size()
	if i==4:
		notes()
		return
	var q=route.quests[i]
	if phase==2:
		ch.fire.speech(route.guide,"pero."+str(i)+".answer"+str(choice),"rooster")
		app.ui.body_text(ch.ui,"♪   "+route.songs[i*2+1][0]+"     /     Související čtení   ·   ELOHIM, s. "+q.pages,app.ui.gold,16)
		ch.option(q.objection,second.bind(i))
		ch.option("Přijmout pero",accept)
	else:
		ch.fire.speech(q.name,"pero."+str(i)+".start","rooster")
		app.ui.body_text(ch.ui,verse(i*2),app.ui.gold,17)
		if phase==0:ch.option("Přijmout pouť",begin)
		else:ch.option("Sledovat místo   ·   "+q.place,app.tracker.track.bind("feathers"))
	ch.option("Odejít",ch.close)

func second(i):
	var pre="pero."+str(i)
	ch.fire.speech(route.guide,pre+".second","rooster",pre+".objection")
	ch.option("Přijmout pero",accept)
	ch.option("Ještě si to promyslet",ch.close)

func begin():
	phase=1
	app.tracker.suggest("feathers")
	ch.close()
	app.ui.note("F2   ·   Deník pouti a kompas")

func resolve(k):
	if phase!=1 or k not in [0,1] or feathers.size()>=4 or not ch.fire.m.has("pero"+str(feathers.size())):return
	choice=k
	phase=2
	ch.fire.speech("Patrik","pero."+str(feathers.size())+".result"+str(k),"patrik")
	ch.fire.m["volba"+str(feathers.size())]=k
	ch.trial.plate(5+feathers.size())
	ch.option("Sledovat Strážce úsvitu",app.tracker.track.bind("guide"))
	ch.option("Zůstat na místě",ch.close)

func accept():
	if phase!=2 or feathers.size()>=4:return
	feathers.append(choice)
	app.byti.project()
	phase=0
	ch.close()
	app.ui.note("Pero   %d / 4    ·    "%feathers.size()+app.veil.BONUS[feathers.size()-1])

func notes():
	var msg=""
	for i in 5:
		var j=int(route.links[i])
		var line=route.echoes[i][int(feathers[j])] if app.byti.s.count()>i and feathers.size()>j else "Čeká na plamen %d a pero %d."%[i+1,j+1]
		msg+=app.byti.NAMES[i+1]+"\n"
		msg+=line+"\n\n"
	ch.say("Ozvěny   /   Patrikovy zápisky",msg,"book")
	if app.byti.s.count()==5 and feathers.size()==4:
		ch.option("Poslední zakokrhání   ·   závěr písně",ending)
	ch.option("Zpět do deníku",journal)
	ch.option("Zavřít",ch.close)
func ending():
	ch.say("Strážce úsvitu   /   Poslední zakokrhání","Čtyři pera sis přinesl ze čtyř míst. Páté jsem ti nedal. Pamatuješ, jak jsi na hřebeni na chvíli přestal počítat kroky? Ten okamžik můžeš zažít i bez peří. Právě o něm zpíváš na konci písně.","rooster")
	ch.option("Takže jsem kvůli tomu všemu mohl zůstat doma?",last_verse)
	ch.option("Ještě si prohlédnout zápisky",notes)
	ch.option("Odejít",ch.close)

func last_verse():
	ch.say("Strážce úsvitu","Mohl. A byl by sis toho doma všiml?","rooster")
	app.ui.body_text(ch.ui,"♪    In Nomine Patrik   /   závěr písně",app.ui.gold,17)
	app.ui.body_text(ch.ui,"„"+route.last.replace(" ,",",")+"“")
	ch.option("Otevřít pátý list",app.tracker.leaf.bind(4))
	ch.option("Zavřít",ch.close)
