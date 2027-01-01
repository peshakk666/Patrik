extends RefCounted
# Optional revisits are not quest phases. The original decision owns the branch.
const Score=preload("res://rpg/score.gd")
const Scene=preload("res://rpg/return_scene.gd")
const WAIT=90.
const CHANGES_AT=60.
const HOLD=1.8
const VERB={"sit":"Usedni","listen":"Naslouchej","crow":"Zakokrhej"}
const HOME="path_apple"
var rows=JSON.parse_string(FileAccess.get_file_as_string("res://rpg/returns.json"))
var sites={}
var core
var w
var armed=""
var held=0.

func setup(r):
	core=r
	w=r.app
	for id in rows:sites[int(core.defs[id].steps[0][2])]=id
	restore()

func clear():
	armed=""
	held=0.

func restore():
	clear()
	if not core:return
	# 9.0 saves have no timers. Do not make players wait a second time.
	var data=core.data
	if not data.get("ripening") is Dictionary:data.ripening={}
	# JSON object keys are sorted by save_files. Preserve the order as an array.
	var sequence=data.get("heard",[])
	data.heard=[]
	if sequence is Array:
		for id in sequence:
			if id is String and current(id) and id not in data.heard:data.heard.append(id)
	for id in data.ripening.keys():
		var n=data.ripening[id]
		if not current(id) or id in data.heard or typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<=0.:
			data.ripening.erase(id)
		else:data.ripening[id]=minf(n,WAIT)
	if not complete() or not data.get("chorus") is bool:data.erase("chorus")

func current(id):
	if id not in rows or core.phase(id)!=3:return {}
	return rows[id].get(core.data.choices.get(id,""),{})

func origin(id):
	return int(core.defs[id].steps[0][2])

func complete():
	return core.data.heard.size()==rows.size()

func stage(id):
	if not current(id):return -1
	if id in core.data.heard:return 3
	var left=core.data.ripening.get(id,0.)
	return 0 if left>CHANGES_AT else 1 if left>0. else 2

func begin(id):
	if not current(id):return
	core.data.ripening[id]=WAIT
	refresh(id)

func refresh(id):
	var glade=w.wild.active.get(origin(id))
	if is_instance_valid(glade):decorate(glade)

func decorate(glade):
	var id=sites.get(glade.id,"")
	var step=stage(id)
	if step<0:return
	var scene=glade.get_node_or_null("Navrat")
	if not scene:
		scene=Scene.new()
		scene.name="Navrat"
		glade.add_child(scene)
		scene.build(glade,core.defs[id].motif,core.data.choices[id]=="a")
	scene.change(step)

# Called only from the active outdoor simulation, including travel by sled.
func advance(dt):
	var times=core.data.ripening
	if times.is_empty():return
	for id in times.keys():
		var before=times[id]
		var after=before-dt
		if after<=0.:
			times.erase(id)
			refresh(id)
			w.ui.note("Kniha cesty   ·   "+w.wild.PLACES[origin(id)][0]+"   ·   "+current(id).title)
		else:
			times[id]=after
			if before>CHANGES_AT and after<=CHANGES_AT:refresh(id)

func nearby(id):
	if not current(id) or w.title or w.editing or w.loading:return false
	var i=origin(id)
	return w.wild.within(i) and is_instance_valid(w.wild.active.get(i)) and w.wild.active[i].has_node("Navrat")

func instruction(id):
	var action=current(id).action
	return VERB[action]+"   ["+w.keys.key(action)+"]"+("" if action=="crow" else ("   ·   podrž 2 s" if action=="listen" else "   ·   vyčkej 2 s"))

func label(id):
	match stage(id):
		0,1:return "Krajina se mění   ·   ještě %d s venku"%ceili(core.data.ripening[id])
		2:return "Návrat   ·   "+current(id).title
		3:return "Zapsáno   ·   "+current(id).title
	return ""

func options(site):
	var id=sites.get(site,"")
	if stage(id)<0:return
	var caption=label(id) if stage(id)<3 else "Připomenout si   ·   "+current(id).title
	core.ch.option(caption,read.bind(id))
	if id==HOME and complete():core.ch.option("Sedm hlasů pod jabloní",concert)

func read(id):
	if not nearby(id):return
	var row=current(id)
	var ch=core.ch
	var state=stage(id)
	if state<2:
		ch.say(row.title,label(id)+".\n\nČas plyne při průzkumu i za jízdy. Místo na mě počká, i když se vydám na druhý konec kraje.","book")
	else:
		ch.say(row.title,(row.hint+"\n\n"+instruction(id)) if state==2 else row.text,"book")
		ch.option("Zkusím to." if state==2 else "Zopakovat gesto",arm.bind(id))
	ch.option("Zavřít knihu",ch.close)

func arm(id):
	if not nearby(id) or stage(id)<2:return
	core.ch.close()
	armed=id
	held=0.
	w.ui.note(instruction(id))

func sample(dt,called):
	if armed=="":return
	if not nearby(armed) or not w.veil.free_to_play():
		clear()
		return
	if w.veil.flying or w.ui.section!="play":
		held=0.
		return
	var action=current(armed).action
	var active=(action=="sit" and w.veil.meditation>0.) or (action=="listen" and w.veil.listening)
	held=held+minf(.15,dt) if active else 0.
	if held<HOLD and not (action=="crow" and called):return
	var id=armed
	clear()
	var first=id not in core.data.heard
	if first:core.data.heard.append(id)
	refresh(id)
	var tone=note_for(id)
	w.wild.active[origin(id)].get_node("Navrat").sing([tone,[tone[0],tone[1]+7],tone],false)
	w.ui.note(current(id).title+"   ·   "+("Sedm hlasů čeká u jabloně" if complete() else "Zapsáno v Knize cesty"))
	if first:w.save_path("pout")

func note_for(id):
	return Score.TONES[id][0 if core.data.choices[id]=="a" else 1]

func concert():
	if not complete() or not nearby(HOME):return
	core.ch.say("Sedm hlasů pod jabloní","Z každého místa jsem si přinesl jeden tón. Seřadil jsem je tak, jak jsem je cestou zaslechl. Jestlipak poznám, který z nich byl můj?","book")
	core.ch.option("Poslechnout si svou cestu",play_song)
	core.ch.option("Jindy",core.ch.close)

func play_song():
	if not complete() or not nearby(HOME):return
	var notes=[]
	for id in core.data.heard:notes.append(note_for(id))
	core.data.chorus=true
	core.ch.close()
	w.wild.active[origin(HOME)].get_node("Navrat").sing(notes,true)
