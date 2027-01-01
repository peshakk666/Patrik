extends RefCounted
# Optional trails use Core.log / choices / reward. Only the sustained gesture is transient.
const Landmark=preload("res://rpg/landmark.gd")
const VERBS={"listen":"Naslouchej","crow":"Zakokrhej","sit":"Medituj"}
var visits=preload("res://rpg/returns.gd").new()
var core
var w
var ids=[]
var elapsed={}
var last_prompt=""
var signs={}

func setup(r):
	core=r
	w=r.app
	for id in r.defs:
		if id.begins_with("path_") and r.defs[id].has("landmark"):ids.append(id)
	visits.setup(r)

func reset():
	visits.clear()
	elapsed.clear()
	last_prompt=""
	signs.clear()

func destination(id):
	var d=core.defs[id]
	return w.wild.PLACES[int(d.steps[1][2])][3]+Vector2(d.offset[0],d.offset[1])

func instruction(d):
	var verb=d.steps[1][0]
	return d.landmark+"   ·   "+VERBS[verb]+"  ["+w.keys.key(verb)+"]"

func decorate(glade):
	for id in ids:
		var d=core.defs[id]
		if glade.id==int(d.steps[1][2]):Landmark.new().build(glade,d)
		if glade.id==int(d.steps[0][2]) and core.phase(id)==3:
			Landmark.consequence(glade,d,core.data.choices.get(id,"a"))
	visits.decorate(glade)

func near(id):
	var d=core.defs[id]
	var site=int(d.steps[1][2])
	return w.in_village()==w.wild.PLACES[site][2] and site in w.wild.active and w.wild.at().distance_to(destination(id))<3.6

func permits(id,action):
	if w.wild.riding() or core.inside() or id not in ids:return false
	var d=core.defs[id]
	if action=="accept":return w.wild.within(int(d.steps[0][2]))
	if action=="decide":return w.wild.within(int(d.steps[0][2])) and core.data.choices.get(id,"") in d.endings
	return near(id) and elapsed.get(id,0.)>=1.8

func options(site):
	visits.options(site)
	for id in ids:
		var d=core.defs[id]
		if site!=int(d.steps[0][2]):continue
		var n=core.phase(id)
		if n==0:core.ch.option("?   "+d.name,open.bind(id))
		if n==2:core.ch.option("!   "+d.name,open.bind(id))

func open(id):
	var d=core.defs[id]
	if not w.wild.within(int(d.steps[0][2])):return
	var ch=core.ch
	match core.phase(id):
		0:
			ch.say(d.name,d.story,"book")
			ch.option("Vydat se po stopě",accept.bind(id))
		2:
			ch.say(d.name,d.finding+"\n\n"+d.question,"book")
			for key in d.endings:ch.option(d.endings[key][0],finish.bind(id,key))
		_:return
	ch.option("Rozmyslím si to.",ch.close)

func accept(id):
	if not core.event(id,"accept"):return false
	var d=core.defs[id]
	core.ch.say(d.name,d.steps[1][1]+"\n\n"+instruction(d),"book")
	core.ch.option("Sledovat v kompasu",core.focus.bind(id,0))
	core.ch.option("Najdu cestu sám",core.ch.close)
	return true

func finish(id,choice):
	var d=core.defs[id]
	if core.phase(id)!=2 or choice not in d.endings:return false
	core.data.choices[id]=choice
	if not core.event(id,"decide"):
		core.data.choices.erase(id)
		return false
	var g=w.wild.active.get(int(d.steps[0][2]))
	if is_instance_valid(g):Landmark.consequence(g,d,choice)
	visits.begin(id)
	core.ch.say(d.name,d.endings[choice][1]+"\n\nVrať se později. V Knize cesty zjistíš, kdy se tu něco změní.","book")
	core.ch.option("Zavřít knihu",core.ch.close)
	return true

func sample(dt,called=false):
	if w.wild.riding() or core.inside() or w.ui.section!="play" or w.editing or w.loading:
		elapsed.clear()
		visits.clear()
		return
	visits.sample(dt,called)
	var prompt=""
	for id in ids:
		if core.phase(id)!=1 or not near(id):
			elapsed.erase(id)
			continue
		prompt=id
		var d=core.defs[id]
		if id!=last_prompt:w.ui.note(instruction(d))
		var verb=d.steps[1][0]
		var held=(verb=="sit" and w.veil.meditation>0.) or (verb=="listen" and w.veil.listening)
		if verb=="crow" and called:elapsed[id]=1.81
		elif held:elapsed[id]=elapsed.get(id,0.)+minf(.15,dt)
		else:elapsed[id]=0.
		if elapsed[id]>=1.8 and core.event(id,verb):
			elapsed.erase(id)
			w.ui.note(d.finding+"   ·   "+w.wild.PLACES[int(d.steps[0][2])][0])
			w.wild.note(1)
	last_prompt=prompt

func markers():
	for id in ids:
		var n=core.phase(id)
		var d=core.defs[id]
		var old=signs.get(id)
		if is_instance_valid(old):old.hide()
		if n<0 or n>=3:continue
		var site=int(d.steps[n][2])
		var node=w.wild.active.get(site)
		if not is_instance_valid(node):continue
		if n==1:node=node.get_node_or_null("Pamatka")
		if not node or w.wild.at().distance_to(w.flat(node.global_position))>22.:continue
		var label=node.get_node_or_null(id)
		if not label:
			label=core.tag(node,"")
			label.name=id
			label.position.y=2.92 if n==1 else 3.48
			label.pixel_size=.0035
		signs[id]=label
		label.text=["?","◆","!"][n]
		label.visible=not w.byti.hidden and w.ui.section=="play"
		label.modulate=Color("78c6ff" if w.tracker.focus=="quest" and core.chosen==id else "f4c985")
