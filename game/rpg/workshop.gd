extends Window
# Keep author additions outside player saves and the shipped catalogue.
const FILE="user://tvorba.json"
const TYPES=["běžný","úkol","unikát","listina","klíč","sbírka"]
const CLASSES=["Vedlejší","Hlavní","Skrytý","Průzkum","Easter egg","Rozhovor","Doručení","Sběr","Hledání"]
var r
var content={"version":1,"items":{},"quests":{},"pins":{}}
var draft={}
var body=VBoxContainer.new()
var notice=Label.new()
var category="quests"
var uid=""
var index=0
var invalid=false
var markers={}
func init(owner_node):
	r=owner_node
	visible=false
	title="Dílna    /    Místa, předměty a úkoly"
	size=Vector2i(974,634)
	exclusive=true
	transient=true
	close_requested.connect(hide)
	var panel=PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel",r.app.ui.plate("101728",true))
	panel.add_child(body)
	body.add_child(notice)
	body.add_theme_constant_override("separation",10)
	if FileAccess.file_exists(FILE):
		var raw=JSON.parse_string(FileAccess.get_file_as_string(FILE))
		if raw is Dictionary and validate(raw)=="":content=raw
		else:invalid=true
	apply_data()
func apply_data():
	r.items.merge(content.items,true)
	r.defs.merge(content.quests,true)
	markers=content.pins.duplicate(true)
func validate(doc):
	if doc.get("version")!=1:return "Neplatná verze."
	for cat in ["items","quests","pins"]:
		if not doc.get(cat) is Dictionary:return "Chybí kolekce "+cat
		for k in doc[cat]:
			var obj=doc[cat][k]
			if not k.begins_with("own-") or not obj is Dictionary or not obj.get("name") is String or obj.name.strip_edges()=="":return "Chybí název nebo ID."
			if cat=="items":
				if obj.get("type") not in TYPES or not obj.get("symbol") is String or not obj.get("description") is String:return "Neúplný předmět."
			if cat=="pins":
				if not obj.get("at") is Array or obj.at.size()!=2 or not obj.get("info") is String:return "Chybná poloha."
				if not (obj.at[0] is float and obj.at[1] is float) or not r.app.geo.inside(Vector2(obj.at[0],obj.at[1])):return "Bod leží mimo mapu."
	for k in doc.quests:
		var q=doc.quests[k]
		if not q.get("steps") is Array or q.steps.is_empty() or not q.get("story") is String or not q.get("reward") is Dictionary or q.get("category") not in CLASSES:return "Úkol vyžaduje popis a cíle."
		var seen=[k]
		var pre=q.get("after","")
		while pre!="":
			if pre in seen:return "Kruhová závislost úkolů."
			if pre not in doc.quests and pre not in r.defs:return "Neexistující úkol "+str(pre)
			if not doc.quests.has(pre):break
			seen.append(pre)
			pre=doc.quests[pre].get("after","")
		for goal in q.steps:
			if not goal is Array or goal.size()!=5 or not goal[1] is String or goal[1].strip_edges()=="":return "Chybí cíl fáze."
			if not (goal[2] is int or goal[2] is float) or goal[2]!=floorf(goal[2]) or int(goal[2])<0 or int(goal[2])>=r.app.wild.PLACES.size() or int(goal[2])==28:return "Neplatné místo."
			if goal[4]!="" and goal[4] not in r.app.voice.lines:return "Chybějící dialog."
			for prizes in [q.reward,goal[3]]:
				if not prizes is Dictionary:return "Neplatná odměna."
				for id in prizes:
					if id not in r.items and id not in doc.items:return "Neznámý předmět "+str(id)
					var n=prizes[id]
					if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n!=floorf(n) or n<1 or n>9999:return "Chybný počet kusů."
					var item=doc.items.get(id,r.items.get(id,{}))
					if n>1 and item.type in ["unikát","klíč","listina"]:return "Tento předmět může být v brašně jen jednou."
					if id in r.STORY or id=="key" or (prizes==goal[3] and id in r.items and r.items[id].type!="běžný" and not id.begins_with("own-")):return "Příběhový předmět je chráněný."
	return ""
func open():
	menu()
	popup_centered()
func clear():
	for n in body.get_children():
		body.remove_child(n)
		if n!=notice:n.queue_free()
	notice.text=""
func row():
	var line=HBoxContainer.new()
	body.add_child(line)
	line.add_theme_constant_override("separation",8)
	return line
func button(p,label,callback):
	var b=Button.new()
	p.add_child(b)
	b.text=label
	b.pressed.connect(callback)
	return b
func label(p,s):
	var b=Label.new()
	p.add_child(b)
	b.text=s
	b.custom_minimum_size.x=125
	return b
func field(p,s,d,k):
	label(p,s)
	var e=LineEdit.new()
	p.add_child(e)
	e.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	e.text=d[k]
	e.max_length=420 if str(k)!="name" else 42
	e.text_changed.connect(func(t):d[k]=t)
func pick(p,keys,options,selected,fn):
	var b=OptionButton.new()
	p.add_child(b)
	b.fit_to_longest_item=false
	b.custom_minimum_size.x=230
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for val in options:b.add_item(str(val))
	b.select(maxi(0,keys.find(selected)))
	b.item_selected.connect(func(i):fn.call(keys[i]))
func menu():
	clear()
	var bar=row()
	for cat in ["quests","items","pins"]:
		button(bar,{"quests":"Úkoly","items":"Předměty","pins":"Mapové značky"}[cat],switch.bind(cat))
	button(bar,"+ Přidat",edit.bind(""))
	button(bar,"Kontrola vazeb",check)
	button(bar,"Zavřít",hide)
	label(body,{"quests":"VLASTNÍ ÚKOLY","items":"VLASTNÍ PŘEDMĚTY","pins":"VLASTNÍ BODY NA MAPĚ"}[category])
	var list=ItemList.new()
	list.custom_minimum_size.y=364
	body.add_child(list)
	for key in content[category]:list.add_item(content[category][key].name+"    /    "+key)
	list.item_activated.connect(func(i):edit(content[category].keys()[i]))
	body.add_child(notice)
	notice.text="Poškozené souřadnice nebo definice. Zápis uzamčen." if invalid else "Dvojklik otevře úpravu. Změny jsou společné pro všechny cesty."
func check():
	var error=validate(content)
	notice.text="Soubor se nenačetl. Původní verze je chráněná." if invalid else (error if error else "Vazby míst, odměn, replik a předchozích úkolů jsou v pořádku.")
func switch(which):
	category=which
	menu()
func step(n):
	return ["place"+str(n),"",0,{},""]
func edit(key):
	index=0
	uid=key if key!="" else "own-"+str(Time.get_ticks_usec())+"-"+str(randi())
	if key!="":draft=content[category][key].duplicate(true)
	elif category=="quests":draft={"name":"","story":"","category":CLASSES[0],"reward":{},"steps":[step(0)]}
	elif category=="items":draft={"name":"","type":TYPES[0],"description":"","symbol":"◇"}
	else:
		var p=r.app.point() if not r.app.title and not r.inside() else Vector2.ZERO
		draft={"name":"","at":[float(p.x),float(p.y)],"info":"","source":"fiction"}
	form()
func item_pick(line,d):
	var options=["Bez předmětu"]
	var keys=[""]
	for id in r.items:
		if id=="key":continue
		keys.append(id)
		options.append(r.items[id].name)
	var before=d.keys()[0] if d else ""
	var count=SpinBox.new()
	count.min_value=1
	count.max_value=99
	count.value=d.get(before,1)
	pick(line,keys,options,before,func(k):
		d.clear()
		if k!="":d[k]=int(count.value))
	line.add_child(count)
	count.value_changed.connect(func(v):
		if d:d[d.keys()[0]]=int(v))
func change(i):
	index=i
	form()
func add_step():
	draft.steps.append(step(draft.steps.size()))
	change(draft.steps.size()-1)
func remove_step():
	if draft.steps.size()>1:
		draft.steps.remove_at(index)
		for j in draft.steps.size():draft.steps[j][0]="place"+str(j)
		change(0)
func form():
	clear()
	label(body,uid)
	field(row(),"Název",draft,"name")
	if category=="pins":
		field(row(),"Popis",draft,"info")
		var line=row()
		label(line,"X a Z od Trosek")
		for i in 2:
			var spin=SpinBox.new()
			line.add_child(spin)
			spin.min_value=-6048
			spin.max_value=4128
			spin.step=.1
			spin.value=draft.at[i]
			spin.value_changed.connect(func(x):draft.at[i]=float(x))
		var sources=["fiction","creative"]
		pick(row(),sources,["Herní místo","Místní autorský název"],draft.source,func(s):draft.source=s)
	elif category=="items":
		field(row(),"Popis",draft,"description")
		field(row(),"Znak",draft,"symbol")
		pick(row(),TYPES,TYPES,draft.type,func(s):draft.type=s)
	else:
		field(row(),"Příběh",draft,"story")
		var line=row()
		label(line,"Druh")
		pick(line,CLASSES,CLASSES,draft.category,func(s):draft.category=s)
		var prev=[""]
		var names=["Bez podmínky"]
		for k in r.defs:
			if k==uid:continue
			prev.append(k)
			names.append("Po úkolu • "+r.defs[k].name)
		pick(line,prev,names,draft.get("after",""),func(s):
			if s=="":draft.erase("after")
			else:draft.after=s)
		line=row()
		label(line,"Odměna")
		item_pick(line,draft.reward)
		line=row()
		label(line,"Fáze %d / %d"%[index+1,draft.steps.size()])
		button(line,"‹",change.bind(maxi(0,index-1)))
		button(line,"›",change.bind(mini(draft.steps.size()-1,index+1)))
		button(line,"Přidat fázi",add_step)
		button(line,"Odstranit fázi",remove_step)
		var s=draft.steps[index]
		field(row(),"Cíl",s,1)
		var keys=[]
		names=[]
		for j in r.app.wild.PLACES.size():
			if j==28:continue
			keys.append(j)
			names.append(r.app.wild.PLACES[j][0])
		line=row()
		label(line,"Místo")
		pick(line,keys,names,int(s[2]),func(n):s[2]=n)
		line=row()
		label(line,"Odevzdat")
		item_pick(line,s[3])
		line=row()
		label(line,"Replika")
		keys=[""]
		names=["Bez repliky"]
		for id in r.app.voice.lines:
			keys.append(id)
			names.append(r.app.voice.lines[id].name+" • "+r.app.voice.show_text(id).left(43))
		pick(line,keys,names,s[4],func(id):s[4]=id)
	var bar=row()
	button(bar,"Uložit definici",commit)
	button(bar,"Zrušit",menu)
	body.add_child(notice)
func commit():
	if invalid:notice.text="Soubor je chráněný.";return
	var next=content.duplicate(true)
	next[category][uid]=draft
	notice.text=validate(next)
	if notice.text!="":return
	if category=="quests" and r.phase(uid)>0 and r.defs.has(uid) and r.defs[uid].steps!=draft.steps:
		notice.text="V této cestě už úkol začal. Vytvoř novou definici."
		return
	var f=FileAccess.open(FILE+".new",FileAccess.WRITE)
	if not f:notice.text="Nelze zapisovat.";return
	f.store_string(JSON.stringify(next,"  "))
	f.close()
	var dir=DirAccess.open("user://")
	if FileAccess.file_exists(FILE) and dir.copy(FILE,FILE+".bak")!=OK:notice.text="Chyba zálohy.";return
	if dir.rename(FILE+".new",FILE)!=OK:notice.text="Chyba ukládání.";return
	content=next
	apply_data()
	menu()
	notice.text="Uloženo."
func offers(i):
	for k in content.quests:
		var q=r.defs[k]
		var n=r.phase(k)
		if n<0 or n>=q.steps.size() or (n==0 and not r.eligible(k)):continue
		if int(q.steps[n][2])==i:r.ch.option(q.name+"    /    "+q.steps[n][1],fulfill.bind(k,n))
func fulfill(k,n):
	if not r.defs.has(k) or n!=r.phase(k) or n<0 or n>=r.defs[k].steps.size():return
	var s=r.defs[k].steps[n]
	if not r.app.wild.within(int(s[2])):return
	if not r.event(k,s[0]):
		var missing:=PackedStringArray()
		for item in s[3]:
			var needed:=int(s[3][item])-int(r.count_item(item))
			if needed>0:missing.append("%s × %d"%[r.items[item].name,needed])
		if missing.is_empty():return
		r.ch.say("Odevzdání","Ještě chybí    ·    "+", ".join(missing),"book")
	else:
		var msg=r.app.voice.lines[s[4]].text if s[4]!="" else r.status(k)
		r.ch.say(r.defs[k].name,msg,"book")
	r.ch.option("Deník",r.journal.bind(k))
	r.ch.option("Zpět do krajiny",r.ch.close)
