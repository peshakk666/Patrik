extends RefCounted
# Authored records contain JSON-compatible definition fields only.
const FIELDS = ["id","first","last","nick","age","sex","height","width","hair","outfit","style","clothing","footwear","home","work","job","traits","offset","relations","affinity","schedule_week","schedule_rest","description","notes","skin","pants","shoes","face","hairstyle","beard","accessory","fabric","locations","week","lines","nodes","tasks"]
const ACTIONS = {"AT_HOME":"Doma","WORKING":"Práce","SLEEPING":"Spánek","WANDERING":"Procházka","SOCIALIZING":"Návštěva","SHOPPING":"Nákup","GARDEN":"Zahradničení","READ":"Četba venku","EXERCISE":"Cvičení","PHOTO":"Fotografování"}
const EVENTS = {"greeting":"Pozdrav","goodbye":"Rozloučení","meeting":"Náhodné setkání","knock":"Zaklepání","night":"Zaklepání v noci","refusal":"Odmítnutí","repeat":"Opakované rušení","offer":"Zadání úkolu","success":"Dokončení úkolu","failure":"Nesplnění úkolu"}
const TASKS = {"message":"Doručit zprávu","talk":"Promluvit s osobou","pickup":"Vyzvednout předmět","delivery":"Předat předmět","visit":"Navštívit místo","return":"Vrátit se k zadavateli"}
const HOME_TYPES = ["residential","house","collectiveresidence","individualresidence"]
const PLACES = {"home":"Bydliště","work":"Pracoviště","favorite":"Oblíbené místo","meeting":"Místo setkání","visit":"Navštěvovaný dům","leisure":"Volný čas","exit_point":"Výstup z mapy","entry_point":"Návrat na mapu"}
var sim
var base := {}
var records := {}
var layer_data := {"version":1,"overrides":{},"deleted":[]}
var path := "user://obyvatele-editor.json"
var read_only := false

func extract(p:Dictionary)->Dictionary:
	var d := {}
	for k in FIELDS:
		if p.has(k):d[k]=p[k]
	var s := int(p.style)
	d.merge({"description":"","notes":"","skin":"dab18d","pants":"41505a","shoes":"594e42","face":1.0,"hairstyle":"dlouhé" if s%3==0 else "krátké","beard":p.sex=="muž" and s%3==1,"accessory":["čepice","brýle","batoh","žádný"][s%4],"fabric":["jednobarevná","pruhy","káro"][s%3],"locations":{},"week":{},"lines":{},"nodes":[],"tasks":[]})
	return d.duplicate(true)

func setup(v):
	sim=v
	for p in sim.people.values():base[p.id]=extract(p)
	if FileAccess.file_exists(path):
		var data=read_json(path)
		if layer_error(data)=="":layer_data=data
		else:
			read_only=true
			sim.message="Soubor úprav je poškozený. Obnovte zálohu v editoru."
	rebuild()

func read_json(file:String):
	var f:=FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()>16000000:return null
	return JSON.parse_string(f.get_as_text())

func rebuild():
	records=base.duplicate(true)
	records.merge(layer_data.overrides.duplicate(true),true)
	for id in layer_data.deleted:records.erase(id)

func layer_error(data)->String:
	if not data is Dictionary or data.get("version")!=1 or not data.get("overrides") is Dictionary or not data.get("deleted") is Array:return "Neplatná verze souboru."
	var ids:=base.duplicate()
	ids.merge(data.overrides,true)
	for id in data.deleted:ids.erase(id)
	for id in data.overrides:
		var d=data.overrides[id]
		if not d is Dictionary or d.get("id")!=id:return "Neplatné ID."
		var issue:=validate(d,ids)
		if issue!="":return issue
	return ""

func loc_node(loc:String)->int:
	if loc=="exit":return sim.exit_node
	if sim.doors.has(loc):return int(sim.doors[loc].node)
	if loc.begins_with("@") and loc.substr(1).is_valid_int():
		var n:=loc.substr(1).to_int()
		if sim.graph.has_point(n):return n
	return -1

func validate(d:Dictionary, ids:Dictionary)->String:
	if not d.has_all(FIELDS):return "Chybí část definice postavy."
	for k in ["id","first","last","nick","job","description","notes","home","work","hair","skin","outfit","pants","shoes","sex","clothing","footwear","accessory","hairstyle","fabric"]:
		if not d[k] is String or d[k].length()>4000:return "Neplatné textové pole."
	if d.id.is_empty() or d.id.length()>96 or not str(d.id).is_valid_filename() or d.first.strip_edges()=="" or d.last.strip_edges()=="":return "Vyplňte jméno, příjmení a platné ID."
	for key in ["age","height","width","face","offset","affinity","style"]:
		if typeof(d[key]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(d[key]):return "Neplatná číselná hodnota."
	if not d.beard is bool or d.sex not in ["muž","žena"] or d.hairstyle not in ["krátké","dlouhé","culík","vyholené"] or d.footwear not in ["tenisky","pracovní boty"] or d.clothing not in ["tričko","mikina","bunda","pracovní oděv"]:return "Neplatné nastavení vzhledu."
	if d.height<1.10 or d.height>2.25 or d.width<.65 or d.width>1.5 or d.age<1 or d.age>110 or d.face<.75 or d.face>1.3:return "Rozměry nebo věk jsou mimo rozsah."
	for k in ["hair","skin","outfit","pants","shoes"]:
		if not Color.html_is_valid(d[k]):return "Neplatná barva."
	if not sim.doors.has(d.home) or sim.doors[d.home].kind not in HOME_TYPES:return "Vyberte obytnou budovu s přístupným vchodem."
	if not d.locations is Dictionary or not d.week is Dictionary or not d.lines is Dictionary or not d.relations is Dictionary or not d.traits is Dictionary:return "Neplatné skupiny vlastností."
	var ends:Array=d.locations.values()+[d.work]
	for day in d.week:
		if day not in ["0","1","2","3","4","5","6"] or not d.week[day] is Array:return "Neplatný den."
		var intervals:=[]
		for slot in d.week[day]:
			if not slot is Dictionary or not slot.has_all(["start","end","action","target","chance","jitter","priority","fallback"]):return "Neúplná aktivita."
			for k in ["start","end","chance","jitter","priority"]:
				if typeof(slot[k]) not in [TYPE_INT,TYPE_FLOAT]:return "Chybná hodnota aktivity."
			if slot.start<0 or slot.end>1440 or slot.start>=slot.end or slot.action not in ACTIONS or slot.fallback not in ACTIONS or slot.chance<0 or slot.chance>100 or slot.jitter<0 or slot.jitter>120:return "Neplatná aktivita nebo časový rozsah."
			for span in intervals:
				if slot.start<span.y and slot.end>span.x:return "Aktivity se v jednom dni překrývají."
			intervals.append(Vector2(slot.start,slot.end))
			if slot.target!="":ends.append(slot.target)
	for id in d.relations:
		if id!=d.id and not ids.has(id):return "Vztah odkazuje na neexistující postavu."
	for loc in ends:
		if not loc is String:return "Neplatná lokace."
		var n:=loc_node(loc)
		if n<0 or sim.graph.get_id_path(sim.target_node(d.home),n).is_empty():return "Nedosažitelná lokace %s."%loc
	for k in ["přátelskost","společenskost","ochota","trpělivost","agresivita","důvěra","pracovitost","humor","zvědavost"]:
		if typeof(d.traits.get(k)) not in [TYPE_INT,TYPE_FLOAT] or d.traits[k]<0 or d.traits[k]>1:return "Neplatná osobnost."
	for k in ["schedule_week","schedule_rest"]:
		if not d[k] is Array or d[k].is_empty():return "Chybí denní režim."
		for s in d[k]:
			if not s is Array or s.size()!=2 or typeof(s[0]) not in [TYPE_INT,TYPE_FLOAT] or s[1] not in ACTIONS:return "Chybný základní rozvrh."
	if not d.nodes is Array or not d.tasks is Array:return "Neplatná data rozhovoru nebo úkolů."
	var keys:=[]
	for node in d.nodes:
		if not node is Dictionary or not node.has_all(["key","title","text","answers","affinity"]) or not node.answers is Array or node.key in keys:return "Chybný dialogový uzel."
		if not node.key is String or not node.title is String or not node.text is String or typeof(node.affinity) not in [TYPE_INT,TYPE_FLOAT]:return "Chybná replika nebo podmínka."
		if node.key=="" or str(node.key).validate_node_name()!=node.key:return "Neplatné ID uzlu."
		if node.has("graph_xy") and (not node.graph_xy is Array or node.graph_xy.size()!=2 or typeof(node.graph_xy[0]) not in [TYPE_INT,TYPE_FLOAT] or typeof(node.graph_xy[1]) not in [TYPE_INT,TYPE_FLOAT]):return "Neplatná poloha uzlu."
		keys.append(node.key)
	for node in d.nodes:
		for a in node.answers:
			if not a is Dictionary or not a.has_all(["label","next"]) or not a.label is String or not a.next is String or (a.next!="" and a.next not in keys):return "Odpověď odkazuje na neexistující uzel."
	for line in d.lines.values():
		if not line is Dictionary or not line.get("text") is String or not line.get("audio","") is String:return "Neplatná hláška."
	var prior:=[]
	for q in d.tasks:
		if not q is Dictionary or not q.has_all(["key","name","request","action","target","item","reward","min_affinity","requires","location"]):return "Neúplný úkol."
		for k in ["key","name","request","action","target","item","requires","location"]:
			if not q[k] is String:return "Chybné textové pole úkolu."
		if q.key in prior or q.action not in TASKS or not ids.has(q.target) or (q.requires!="" and q.requires not in prior):return "Zkontrolujte cíl a návaznost úkolu."
		if typeof(q.reward) not in [TYPE_INT,TYPE_FLOAT] or q.reward<0 or typeof(q.min_affinity) not in [TYPE_INT,TYPE_FLOAT]:return "Neplatná odměna nebo podmínka."
		if q.action in ["pickup","delivery"] and q.item.strip_edges()=="":return "Vyplňte předmět úkolu."
		if q.action=="visit" and (loc_node(q.location)<0 or sim.graph.get_id_path(sim.target_node(d.home),loc_node(q.location)).is_empty()):return "Cíl návštěvy je nedosažitelný."
		prior.append(q.key)
	return ""

func write_json(file:String,value)->bool:
	var f:=FileAccess.open(file+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(value,"  "));f.flush()
	var ok:=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(file+".tmp",file)==OK

func commit(layer:Dictionary,restoring:=false)->String:
	if read_only and not restoring:return "Zápis je zablokován. Obnovte zálohu."
	var issue:=layer_error(layer)
	if issue!="":return issue
	if not read_only and not restoring and not write_json(path+".bak",layer_data):return "Nelze zapsat zálohu."
	if not write_json(path,layer):return "Nelze uložit změny."
	var before:=records
	layer_data=layer;read_only=false;rebuild()
	sim.apply_definitions(before)
	sim.save_game()
	return ""

func put(d:Dictionary)->String:
	var layer:=layer_data.duplicate(true)
	layer.deleted.erase(d.id)
	layer.overrides[d.id]=d.duplicate(true)
	# Mirror edited social links into the other resident's definition.
	var old:Dictionary=records.get(d.id,{}).get("relations",{})
	for id in records:
		if id==d.id or old.get(id)==d.relations.get(id):continue
		var other:Dictionary=records[id].duplicate(true)
		if d.relations.has(id):other.relations[d.id]=d.relations[id]
		else:other.relations.erase(d.id)
		layer.overrides[id]=other
	return commit(layer)

func erase(id:String)->String:
	for d in records.values():
		if d.id==id:continue
		for task in d.tasks:
			if task.target==id:return "Postava je cílem úkolu u %s."%d.first
	var layer:=layer_data.duplicate(true)
	layer.overrides.erase(id)
	if base.has(id) and id not in layer.deleted:layer.deleted.append(id)
	for k in records:
		if k!=id and records[k].relations.has(id):
			var other:Dictionary=records[k].duplicate(true);other.relations.erase(id);layer.overrides[k]=other
	return commit(layer)

func fresh()->Dictionary:
	var id:="npc-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var p:Dictionary=sim.Population.generate(sim.options,sim.doors,{id:{}},0,sim.flat(sim.world.player.position),sim.points)[id]
	p.relations={}
	return extract(p)

func restore()->String:
	var backup=read_json(path+".bak")
	if not backup is Dictionary:return "Záloha se nepodařila načíst."
	return commit(backup,true)
