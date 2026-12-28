extends CanvasLayer
const Portrait=preload("res://npc/portrait.gd")
const Picker=preload("res://npc/picker.gd")
const Defs=preload("res://npc/definitions.gd")
const DAYS=["Pondělí","Úterý","Středa","Čtvrtek","Pátek","Sobota","Neděle"]
const TABS=["Identita","Vzhled","Místa","Rozvrh","Osobnost","Vztahy","Dialogy","Úkoly","Ladění"]
const LOOK={"sex":["muž","žena"],"hairstyle":["krátké","dlouhé","culík","vyholené"],"clothing":["tričko","mikina","bunda","pracovní oděv"],"footwear":["tenisky","pracovní boty"],"accessory":["žádný","brýle","batoh","čepice","klobouk"],"fabric":["jednobarevná","pruhy","káro"]}
const TITLES={"sex":"Pohlaví","hairstyle":"Účes","clothing":"Svrchní oděv","footwear":"Obuv","accessory":"Doplněk","fabric":"Vzor látky","hair":"Vlasy","outfit":"Oděv","shoes":"Boty","pants":"Kalhoty","skin":"Pleť"}
var sim
var store
var panel:=PanelContainer.new()
var roster:=ItemList.new()
var tabs:=TabBar.new()
var body:=VBoxContainer.new()
var note:=Label.new()
var title:=Label.new()
var search:=LineEdit.new()
var roster_title:=Label.new()
var portrait
var live_label:Label
var draft:Dictionary={}
var initial:Dictionary={}
var tab:=0
var day:=0
var part:=0
var topic:=0
var task:=0
var filter:=0
var picker
var mode:int
var playing:=false
var back_to_editor:=false

func setup(v):
	sim=v;store=sim.definitions;TranslationServer.set_locale("cs");layer=30;add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg:=StyleBoxFlat.new();bg.bg_color=Color("#101728");bg.set_content_margin_all(15);panel.add_theme_stylebox_override("panel",bg)
	panel.theme=editor_theme()
	var shell:=VBoxContainer.new();panel.add_child(shell)
	var top:=row(shell)
	var brand:=label(top,"ELOHIM   /   OBYVATELÉ");brand.add_theme_color_override("font_color",Color("#e8b967"));brand.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if sim.world.pilgrimage:btn(top,"Dílna",sim.world.get_parent().rpg.workshop.open)
	if sim.world.pilgrimage:btn(top,"Hlasy a dabing",sim.world.get_parent().voice.studio.open)
	btn(top,"Importovat…",import_file);btn(top,"Obnovit zálohu…",backup);btn(top,"Zavřít   F8",request_close)
	var split:=HSplitContainer.new();shell.add_child(split);split.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var left:=VBoxContainer.new();left.custom_minimum_size.x=238;split.add_child(left)
	search.placeholder_text="Vyhledat jméno, ID, dům…";left.add_child(roster_title);roster_title.add_theme_color_override("font_color",Color("#ccc49e"));left.add_child(search);search.text_changed.connect(func(_t):fill())
	choice(left,[0,1,2],0,func(i):filter=i;fill(),["Všichni obyvatelé","Ručně upravení","Venku"])
	left.add_child(roster);roster.size_flags_vertical=Control.SIZE_EXPAND_FILL
	roster.item_selected.connect(func(i):
		var id:String=roster.get_item_metadata(i)
		guard(func():select_id(id)))
	var actions:=row(left);btn(actions,"Nová",func():guard(func():new_person(false)));btn(actions,"Duplikovat",func():guard(func():new_person(true)))
	btn(left,"Odstranit postavu…",remove_record)
	var right:=VBoxContainer.new();right.size_flags_horizontal=Control.SIZE_EXPAND_FILL;split.add_child(right)
	right.add_child(title);title.add_theme_font_size_override("font_size",24)
	right.add_child(tabs);tabs.clip_tabs=true
	for t in TABS:tabs.add_tab(t)
	tabs.tab_changed.connect(func(i):tab=i;render())
	var scroll:=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;right.add_child(scroll);scroll.add_child(body);body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var footer:=row(right);footer.add_child(note);note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;note.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	btn(footer,"Exportovat…",export_file);btn(footer,"Vrátit změny",func():draft=initial.duplicate(true);render();note.text="Změny konceptu byly vráceny.")
	var apply:=btn(footer,"Uložit postavu",save);apply.add_theme_stylebox_override("normal",surface("#47705f"))
	panel.hide()
func surface(color:String)->StyleBoxFlat:
	var style:=StyleBoxFlat.new();style.bg_color=Color(color);style.set_corner_radius_all(4)
	style.set_content_margin(SIDE_LEFT,9);style.set_content_margin(SIDE_RIGHT,9);style.set_content_margin(SIDE_TOP,4);style.set_content_margin(SIDE_BOTTOM,4)
	return style
func editor_theme()->Theme:
	var theme:=Theme.new();theme.default_font_size=15
	for control in ["Button","OptionButton"]:
		for state in {"normal":"#2e4640","hover":"#405d50","pressed":"#506d5c"}:
			theme.set_stylebox(state,control,surface({"normal":"#2e4640","hover":"#405d50","pressed":"#506d5c"}[state]))
	for control in ["ItemList","LineEdit","TextEdit"]:
		theme.set_stylebox("panel" if control=="ItemList" else "normal",control,surface("#11231f"))
	theme.set_stylebox("selected","ItemList",surface("#436756"))
	theme.set_stylebox("tab_selected","TabBar",surface("#426457"));theme.set_stylebox("tab_unselected","TabBar",surface("#203a32"))
	theme.set_constant("v_separation","ItemList",3)
	return theme
func row(parent)->HBoxContainer:
	var r:=HBoxContainer.new();r.add_theme_constant_override("separation",8);parent.add_child(r);return r
func label(parent,text:String)->Label:
	var l:=Label.new();l.text=text;parent.add_child(l);return l
func btn(parent,text:String,callback:Callable)->Button:
	var b:=Button.new();b.text=text;b.pressed.connect(callback);parent.add_child(b);return b
func choice(parent,keys:Array,current,callback:Callable,names:Array=[])->OptionButton:
	var c:=OptionButton.new();parent.add_child(c)
	for i in keys.size():c.add_item(str(keys[i] if names.is_empty() else names[i]))
	c.select(keys.find(current));c.item_selected.connect(func(i):callback.call(keys[i]));return c
func field(parent,text:String):
	var r=row(parent);var l:=label(r,text);l.custom_minimum_size.x=160;return r
func edit(parent,dict:Dictionary,k:String,caption:String,multi:=false):
	var r=field(parent,caption)
	if multi:
		var e:=TextEdit.new();e.custom_minimum_size.y=64;e.text=str(dict.get(k,""));r.add_child(e);e.size_flags_horizontal=Control.SIZE_EXPAND_FILL;e.text_changed.connect(func():dict[k]=e.text)
	else:
		var e:=LineEdit.new();e.text=str(dict.get(k,""));r.add_child(e);e.size_flags_horizontal=Control.SIZE_EXPAND_FILL;e.text_changed.connect(func(t):dict[k]=t)
func number(parent,dict:Dictionary,k:String,caption:String,low:float,high:float,step_value:=1.,update:=false):
	var spin:=SpinBox.new();spin.min_value=low;spin.max_value=high;spin.step=step_value;spin.value=dict[k];field(parent,caption).add_child(spin)
	spin.value_changed.connect(func(v):dict[k]=v;if update:refresh_model())
func clear(parent):
	for child in parent.get_children():parent.remove_child(child);child.queue_free()
func confirm(question:String,action:Callable,cancel:=Callable()):
	var d:=ConfirmationDialog.new();add_child(d);d.title="Potvrzení";d.dialog_text=question;d.ok_button_text="Potvrdit";d.cancel_button_text="Zpět"
	d.confirmed.connect(func():d.hide();action.call();d.queue_free())
	d.canceled.connect(func():
		if cancel.is_valid():cancel.call()
		d.queue_free())
	d.popup_centered()
func dirty()->bool:return draft!=initial or (not draft.is_empty() and not store.records.has(draft.id))
func guard(action:Callable):
	if dirty():confirm("Zahodit neuložené změny této postavy?",action,fill)
	else:action.call()
func open():
	if panel.visible:return
	sim.following=""
	if is_instance_valid(sim.menu.overlay):sim.menu.overlay.queue_free();sim.menu.overlay=null
	mode=Input.mouse_mode;Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;panel.show()
	if draft.is_empty() or not store.records.has(draft.id):
		if not store.records.is_empty():select_id(store.records.keys()[0])
		else:new_person(false)
	else:select_id(draft.id)
	fill()
func request_close():guard(close)
func close():
	panel.hide();draft={};initial={};Input.mouse_mode=mode;sim.following=""
	if is_instance_valid(portrait):portrait.hide()
func _input(e):
	if panel.visible and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled();request_close()
func fill():
	roster.clear()
	for p in store.records.values():
		if filter==1 and not store.layer_data.overrides.has(p.id):continue
		if filter==2 and sim.people[p.id].place!="":continue
		if search.text!="" and not (sim.full(p)+" "+p.id+" "+p.home+" "+p.nick).to_lower().contains(search.text.to_lower()):continue
		var ix:=roster.add_item(sim.full(p));roster.set_item_metadata(ix,p.id)
		if p.id==draft.get("id",""):roster.select(ix)
	roster_title.text="Obyvatelé  ·  %d / %d"%[roster.item_count,store.records.size()]
func select_id(id:String):
	if not store.records.has(id):return
	draft=store.records[id].duplicate(true);initial=draft.duplicate(true);part=0;topic=0;task=0;note.text="";render();fill()
func new_person(copy:bool):
	var d:Dictionary=store.fresh()
	if copy and not draft.is_empty():
		var id:String=d.id;d=draft.duplicate(true);d.id=id;d.relations={};d.first+=" II"
	draft=d;initial=d.duplicate(true);part=0;topic=0;task=0;render();fill();note.text="Nová postava. Uložením ji přidáte do obce."
func save():
	if draft.is_empty():return
	var issue:String=store.put(draft)
	if issue!="":note.text=issue;return
	select_id(draft.id);note.text="Postava uložena."
func remove_record():
	if draft.is_empty() or not store.records.has(draft.id):return
	confirm("Odstranit postavu %s?"%sim.full(draft),func():
		var issue:String=store.erase(draft.id)
		if issue!="":note.text=issue;return
		draft={};initial={}
		if store.records.is_empty():new_person(false)
		else:select_id(store.records.keys()[0]))
func files(saving:bool,filters:PackedStringArray,callback:Callable,filename:=""):
	var f:=FileDialog.new();add_child(f);f.access=FileDialog.ACCESS_FILESYSTEM
	f.title="Uložit soubor" if saving else "Otevřít soubor";f.ok_button_text="Uložit" if saving else "Vybrat"
	f.file_mode=FileDialog.FILE_MODE_SAVE_FILE if saving else FileDialog.FILE_MODE_OPEN_FILE
	f.filters=filters;f.current_dir=OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS);f.current_file=filename
	f.file_selected.connect(func(path):f.hide();callback.call(path);f.queue_free());f.canceled.connect(f.queue_free);f.popup_centered_ratio(.7)
func export_file():
	if draft.is_empty():return
	var definition:=draft.duplicate(true)
	files(true,["*.json ; Obyvatel"],func(path):note.text="Export dokončen." if store.write_json(path,{"version":1,"npc":definition}) else "Export selhal.",draft.id+".json")
func import_file():
	guard(func():files(false,["*.json ; Obyvatel"],func(path):
		var data=store.read_json(path)
		if not data is Dictionary or data.get("version")!=1 or not data.get("npc") is Dictionary:note.text="Neplatný soubor postavy.";return
		var d:Dictionary=data.npc;var ids:Dictionary=store.records.duplicate();ids[d.get("id","")]=d
		var issue:String=store.validate(d,ids)
		if issue!="":note.text=issue;return
		draft=d;initial=store.records.get(d.id,{}).duplicate(true);topic=0;task=0;part=0;render();fill();note.text="Import je připraven ke kontrole a uložení."))
func backup():
	confirm("Obnovit definice všech postav ze zálohy před posledním uložením?",func():
		var issue:String=store.restore()
		if issue!="":note.text=issue;return
		draft={};initial={};close();open();note.text="Záloha obnovena.")
func render():
	if draft.is_empty():return
	clear(body);portrait=null;live_label=null
	title.text="%s   ·   %s"%[sim.full(draft),draft.id]
	match tab:
		0:
			for k in {"first":"Jméno","last":"Příjmení","nick":"Přezdívka","job":"Povolání"}:edit(body,draft,k,{"first":"Jméno","last":"Příjmení","nick":"Přezdívka","job":"Povolání"}[k])
			number(body,draft,"age","Věk",1,110);edit(body,draft,"description","Popis",true);edit(body,draft,"notes","Poznámky vývojáře",true)
			btn(body,"Vygenerovat novou náhodnou postavu",func():guard(func():new_person(false)))
		1:appearance()
		2:locations()
		3:timetable()
		4:personality()
		5:relations()
		6:dialogue()
		7:quests()
		8:debug_tools()
func appearance():
	var columns=row(body);var studio:=VBoxContainer.new();columns.add_child(studio)
	portrait=Portrait.new();studio.add_child(portrait);refresh_model()
	choice(studio,["IDLE","WALKING","RUNNING","TALKING","READ","GARDEN","PHOTO","EXERCISE"],"IDLE",func(k):portrait.animation=k,["Stání","Chůze","Běh","Rozhovor","Četba","Zahradničení","Fotografování","Cvičení"])
	label(studio,"Tažení otáčí · kolečko přibližuje")
	btn(studio,"Náhodný vzhled",random_look)
	var form:=VBoxContainer.new();columns.add_child(form);form.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for k in LOOK:
		choice(field(form,TITLES[k]),LOOK[k],draft[k],func(v):draft[k]=v;refresh_model())
	number(form,draft,"height","Výška v metrech",1.1,2.25,.01,true)
	number(form,draft,"width","Šířka těla",.65,1.5,.01,true)
	number(form,draft,"face","Šířka obličeje",.75,1.3,.01,true)
	var beard:=CheckButton.new();beard.button_pressed=draft.beard;field(form,"Vousy").add_child(beard);beard.toggled.connect(func(v):draft.beard=v;refresh_model())
	for k in ["skin","hair","outfit","pants","shoes"]:
		var color:=ColorPickerButton.new();color.edit_alpha=false;color.color=Color(draft[k]);color.custom_minimum_size.x=88;field(form,TITLES[k]).add_child(color)
		color.color_changed.connect(func(v):draft[k]=v.to_html(false);refresh_model())
func random_look():
	var d:Dictionary=store.fresh()
	for k in ["sex","height","width","hair","outfit","clothing","footwear","style","accessory","beard","fabric"]:draft[k]=d[k]
	draft.hairstyle=LOOK.hairstyle.pick_random();draft.skin=["dab18d","ce9c7d","b58464","91694f","efd1af"].pick_random();draft.face=randf_range(.83,1.18);render()
func refresh_model():
	if is_instance_valid(portrait):portrait.show_person(draft)
func locations():
	for k in Defs.PLACES:
		var value:String=draft.get(k,draft.locations.get(k,""))
		var r=field(body,Defs.PLACES[k]);var text:=label(r,value if value!="" else "Podle denního režimu");text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		btn(r,"Vybrat na mapě",func():pick(k,value,func(loc):
			if k in ["home","work"]:draft[k]=loc
			else:draft.locations[k]=loc
			render()))
		if k not in ["home","work"] and value!="":btn(r,"Zrušit",func():draft.locations.erase(k);render())
		if sim.doors.has(value):
			var door:Dictionary=sim.doors[value];var xy:Vector2=sim.points[int(door.node)];var residents:=PackedStringArray()
			for p in sim.people.values():
				if p.home==value:residents.append(sim.full(p))
			label(body,"  %s  ·  dveře %.1f, %.1f m  ·  přístup %.1f, %.1f m\n  Obyvatelé: %s"%[building_type(door.kind),door.door[0],door.door[1],xy.x,xy.y,", ".join(residents) if not residents.is_empty() else "nikdo"])
	if draft.work!="exit":btn(body,"Nastavit zaměstnání mimo mapu",func():draft.work="exit";render())
func building_type(kind:String)->String:
	return str({"individualresidence":"Rodinný dům","house":"Dům","residential":"Obytný dům","collectiveresidence":"Bytový dům","agriculture":"Zemědělský objekt","publicservices":"Veřejná budova","office":"Kancelář","industrial":"Průmyslový objekt","commerceandservices":"Obchod a služby","farm_auxiliary":"Hospodářský objekt"}.get(kind,"Jiná budova"))
func pick(role:String,loc:String,done:Callable):
	panel.hide();picker=Picker.new();sim.add_child(picker);picker.setup(sim,role,loc,func(v):
		panel.show();picker=null
		if v!="":done.call(v))
func default_day()->Array:
	var values:Array=draft.schedule_rest if day>=5 or draft.age>=67 else draft.schedule_week
	var slots:=[]
	for i in values.size():
		var start:=posmod(int(values[i][0])+int(draft.offset),1440)
		var end:=posmod(int(values[(i+1)%values.size()][0])+int(draft.offset),1440)
		var a:={"start":start,"end":end,"action":values[i][1],"target":"","chance":100,"jitter":0,"priority":0,"fallback":"AT_HOME"}
		if end<=start:
			a.end=1440
			if end>0:
				var early:=a.duplicate();early.start=0;early.end=end;slots.append(early)
		slots.append(a)
	slots.sort_custom(func(a,b):return a.start<b.start);return slots
func clock_text(minutes:int)->String:return "%02d:%02d"%[minutes/60,minutes%60]
func clock_input(r,slot:Dictionary,k:String):
	var e:=LineEdit.new();e.custom_minimum_size.x=75;e.text=clock_text(slot[k]);r.add_child(e)
	e.text_changed.connect(func(t):
		var pieces:Array=t.split(":")
		if pieces.size()==2 and pieces[0].is_valid_int() and pieces[1].is_valid_int() and int(pieces[1])>=0 and int(pieces[1])<60:
			slot[k]=int(pieces[0])*60+int(pieces[1])
		else:slot[k]=-1)
func timetable():
	choice(field(body,"Den v týdnu"),[0,1,2,3,4,5,6],day,func(v):day=v;part=0;render(),DAYS)
	var key:=str(day);var inherited:bool=not draft.week.has(key)
	var slots:Array=default_day() if inherited else draft.week[key]
	if inherited:
		for a in slots:label(body,"%s – %s    %s"%[clock_text(a.start),clock_text(a.end),Defs.ACTIONS[a.action]])
		btn(body,"Upravit rozvrh tohoto dne",func():draft.week[key]=slots;render());return
	var bar=row(body)
	btn(bar,"Přidat aktivitu",func():slots.append({"start":720,"end":750,"action":"READ","target":"","chance":100,"jitter":0,"priority":0,"fallback":"AT_HOME"});part=slots.size()-1;render())
	btn(bar,"Obnovit výchozí den",func():draft.week.erase(key);render())
	if slots.is_empty():return
	part=clampi(part,0,slots.size()-1)
	var names:=[]
	for s in slots:names.append("%s – %s   %s"%[clock_text(s.start),clock_text(s.end),Defs.ACTIONS[s.action]])
	choice(body,range(slots.size()),part,func(v):part=v;render(),names)
	var slot:Dictionary=slots[part];var times=field(body,"Od / do");clock_input(times,slot,"start");clock_input(times,slot,"end")
	for k in ["action","fallback"]:
		choice(field(body,"Činnost" if k=="action" else "Náhradní činnost"),Defs.ACTIONS.keys(),slot[k],func(v):slot[k]=v,Defs.ACTIONS.values())
	var loc=field(body,"Cíl");label(loc,slot.target if slot.target!="" else "Podle aktivity")
	btn(loc,"Mapa",func():pick("leisure",slot.target,func(v):slot.target=v;render()));btn(loc,"Výchozí",func():slot.target="";render())
	number(body,slot,"chance","Pravděpodobnost (%)",0,100);number(body,slot,"jitter","Odklad do (min)",0,120);number(body,slot,"priority","Priorita",0,100)
	btn(body,"Odebrat aktivitu",func():slots.remove_at(part);render())
func personality():
	for k in draft.traits:
		var caption:String={"ochota":"Ochota pomáhat","důvěra":"Důvěřivost","humor":"Smysl pro humor"}.get(k,str(k).capitalize())
		var r=field(body,caption);var slider:=HSlider.new();slider.min_value=0;slider.max_value=100;slider.step=1;slider.value=round(draft.traits[k]*100);slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL;r.add_child(slider)
		var v:=label(r,str(int(slider.value)));v.custom_minimum_size.x=40
		slider.value_changed.connect(func(x):draft.traits[k]=x/100.;v.text=str(int(x)))
func relations():
	number(body,draft,"affinity","Výchozí vztah k hráči",-100,100)
	var others:Array=store.records.keys();others.erase(draft.id)
	if others.is_empty():return
	var names:=[];for id in others:names.append(sim.full(store.records[id])+" · "+id)
	var who:=OptionButton.new();body.add_child(who)
	for n in names:who.add_item(n)
	var types:=["rodina","přátelství","partnerství","sousedství","rivalita","neutrální","známost","spolubydlící"]
	var kind:=choice(body,types,draft.relations.get(others[0],"neutrální"),func(_v):pass)
	who.item_selected.connect(func(i):kind.select(types.find(draft.relations.get(others[i],"neutrální"))))
	btn(body,"Nastavit vzájemný vztah",func():draft.relations[others[who.selected]]=types[maxi(0,kind.selected)];render())
	for id in draft.relations:
		if store.records.has(id):label(body,"%s   ·   %s"%[sim.full(store.records[id]),draft.relations[id]])
func dialogue():
	var sections:=["Události","Větvený rozhovor"]
	var page:String=get_meta("speech_page",sections[0])
	choice(body,sections,page,func(v):set_meta("speech_page",v);render())
	if page==sections[0]:
		var event:String=get_meta("speech_event","greeting")
		choice(field(body,"Událost"),Defs.EVENTS.keys(),event,func(v):set_meta("speech_event",v);render(),Defs.EVENTS.values())
		var line:Dictionary=draft.lines.get(event,{"text":"","audio":""})
		var e:=TextEdit.new();e.custom_minimum_size.y=95;body.add_child(e);e.text=line.text;e.placeholder_text="Výchozí hláška hry"
		e.text_changed.connect(func():line.text=e.text;draft.lines[event]=line)
		label(body,line.audio.get_file() if line.audio!="" else "Bez zvukové nahrávky")
		btn(body,"Vybrat nahrávku…",func():files(false,["*.wav,*.mp3,*.ogg ; Zvuk"],func(path):line.audio=path;draft.lines[event]=line;render()))
		btn(body,"Odpojit zvuk",func():line.audio="";draft.lines[event]=line;render());return
	var nodes:Array=draft.nodes;var bar=row(body)
	btn(bar,"Přidat uzel",func():nodes.append({"key":"uzel-"+Crypto.new().generate_random_bytes(4).hex_encode(),"title":"Nové téma","text":"","affinity":-100,"answers":[]});topic=nodes.size()-1;render())
	if nodes.is_empty():return
	var graph:=preload("res://npc/conversation_graph.gd").new();body.add_child(graph);graph.setup(nodes,clampi(topic,0,nodes.size()-1))
	graph.selected_topic.connect(func(i):topic=i;render.call_deferred())
	graph.links_changed.connect(func():render.call_deferred())
	label(body,"Tažením mezi porty propojíte odpověď s další replikou. Dvojklik otevře uzel.")
	topic=clampi(topic,0,nodes.size()-1)
	var names:=[];var keys:=[];for n in nodes:names.append(n.title);keys.append(n.key)
	choice(body,range(nodes.size()),topic,func(v):topic=v;render(),names)
	var node:Dictionary=nodes[topic]
	edit(body,node,"title","Název tématu");edit(body,node,"text","Replika",true);number(body,node,"affinity","Min. vztah k hráči",-100,100)
	btn(body,"Přidat odpověď",func():node.answers.append({"label":"Na shledanou","next":""});render())
	for a in node.answers:
		edit(body,a,"label","Odpověď hráče")
		choice(field(body,"Další uzel"),[""]+keys,a.next,func(v):a.next=v,["Konec rozhovoru"]+names)
		btn(body,"Odebrat odpověď",func():node.answers.erase(a);render())
	btn(body,"Odstranit tento uzel",func():
		for n in nodes:
			for a in n.answers:
				if a.next==node.key:a.next=""
		nodes.remove_at(topic);render())
func quests():
	var tasks:Array=draft.tasks
	btn(body,"Přidat úkol",func():
		var target:String=draft.id if store.records.is_empty() else store.records.keys()[0]
		tasks.append({"key":"ukol-"+Crypto.new().generate_random_bytes(4).hex_encode(),"name":"Nový úkol","request":"Pomůžete mi?","action":"talk","target":target,"item":"pohlednice","reward":45,"requires":"","location":draft.home,"min_affinity":0});task=tasks.size()-1;render())
	if tasks.is_empty():return
	task=clampi(task,0,tasks.size()-1);var names:=[]
	for q in tasks:names.append(q.name)
	choice(body,range(tasks.size()),task,func(v):task=v;render(),names)
	var q:Dictionary=tasks[task];edit(body,q,"name","Název");edit(body,q,"request","Zadání",true)
	choice(field(body,"Cíl úkolu"),Defs.TASKS.keys(),q.action,func(v):q.action=v;render(),Defs.TASKS.values())
	var ids:Array=store.records.keys()
	if draft.id not in ids:ids.append(draft.id)
	var who:=[]
	for id in ids:who.append(sim.full(store.records.get(id,draft))+" · "+id)
	choice(field(body,"Cílová postava"),ids,q.target,func(v):q.target=v,who)
	if q.action=="visit":
		var r=field(body,"Cílové místo");label(r,q.location);btn(r,"Vybrat",func():pick("leisure",q.location,func(v):q.location=v;render()))
	if q.action in ["delivery","pickup"]:edit(body,q,"item","Předmět")
	number(body,q,"reward","Odměna v Kč",0,100000);number(body,q,"min_affinity","Min. vztah k hráči",-100,100)
	var keys:=[""];var prior:=["Žádný"]
	for i in task:keys.append(tasks[i].key);prior.append(tasks[i].name)
	choice(field(body,"Po dokončení úkolu"),keys,q.requires,func(v):q.requires=v,prior)
	btn(body,"Odebrat úkol",func():
		for other in tasks:
			if other.requires==q.key:other.requires=""
		tasks.remove_at(task);render())
func debug_tools():
	if not sim.people.has(draft.id):label(body,"Pro testování nejprve uložte postavu.");return
	live_label=label(body,"");show_stats()
	if not sim.world.pilgrimage:btn(body,"Přenést hráče k postavě",func():sim.world.teleport_local(sim.people[draft.id].xy+Vector2(1.7,0));note.text="Hráč byl přemístěn.")
	btn(body,"Sledovat kamerou do dalšího F8",func():
		guard(func():var id:String=draft.id;close();sim.following=id))
	btn(body,"Zobrazit trasu a pěší síť",func():
		guard(func():var id:String=draft.id;close();sim.menu.selected=id;sim.menu.draw_routes()))
	btn(body,"Zobrazit kolizní tvary v okolí",func():guard(func():close();sim.menu.draw_collisions()))
	btn(body,"Ukázat bydliště na mapě",func():pick("home",draft.home,func(_v):pass))
	if not sim.world.pilgrimage:
		btn(body,"Test rozhovoru s postavou",func():
			if not sim.actors.has(draft.id):note.text="Obyvatel je mimo aktivní oblast nebo uvnitř. U domu můžete zaklepat.";return
			guard(func():var id:String=draft.id;sim.world.teleport_local(sim.people[id].xy+Vector2(1.5,0));close();sim.talk(id)))
		btn(body,"Otestovat zaklepání u domu",func():
			guard(func():
				var home:String=draft.home;var pos:Vector2=sim.points[sim.target_node(home)];close();sim.world.teleport_local(pos+Vector2(1.55,0));sim.knock(home,false)))
	var speed=field(body,"Rychlost času");choice(speed,[1,5,30,120],int(sim.speed),func(v):sim.speed=v,["1×","5×","30×","120×"])
	var hour=field(body,"Hodina");var when:=SpinBox.new();hour.add_child(when);when.min_value=0;when.max_value=23.75;when.step=.25;when.value=sim.world.weather.hours
	btn(hour,"Použít v obci",func():sim.world.weather.hours=when.value;sim.world.weather.apply_environment();sim.minute=-1)
	var weekday=field(body,"Test rozvrhu");var day_pick:=OptionButton.new();weekday.add_child(day_pick);for name_day in DAYS:day_pick.add_item(name_day)
	btn(weekday,"Vyhodnotit koncept",func():
		var state:String=sim.schedule(draft,when.value,day_pick.selected+1)
		note.text="%s v %s · %s"%[DAYS[day_pick.selected],clock_text(int(when.value*60)),Defs.ACTIONS.get(state,state)])
func show_stats():
	if not is_instance_valid(live_label) or not sim.people.has(draft.get("id","")):return
	var p:Dictionary=sim.people[draft.id]
	var states:Dictionary=Defs.ACTIONS.duplicate();states.merge({"IDLE":"Postává","WALKING":"Chůze","RUNNING":"Běh","GOING_HOME":"Na cestě domů","GOING_TO_WORK":"Na cestě do práce","OFF_MAP":"Mimo mapu","TALKING":"Rozhovor","WAITING":"Čeká","REACTING":"Reaguje","ANSWERING_DOOR":"Jde otevřít","RETURNING_HOME":"U cíle"})
	live_label.text="%s   ·   %.1f, %.1f m   ·   trasa %d bodů\n%d aktivních / %d obyvatel   ·   %d FPS\nNavigace: %s"%[states.get(p.state,p.state),p.xy.x,p.xy.y,p.route.size(),sim.actors.size(),sim.people.size(),Engine.get_frames_per_second(),p.get("nav_error","bez hlášené chyby")]
func _process(_dt):
	if panel.visible and tab==8:show_stats()
