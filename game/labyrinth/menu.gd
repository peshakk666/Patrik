extends RefCounted
const Art=preload("res://labyrinth/art.gd")
const KEYS=["quests","map","bag","skills","insights","souls","options"]
const TABS=["Úkoly","Mapa","Inventář","Schopnosti","Poznání","Duše","Nastavení"]
const GLYPHS=["book","map","bag","feather","eye","soul","gear"]
const GOLD=Color("f1d99b")
const JADE=Color("72cdb9")
const INK=Color("ede7d8")
const GREY=Color("a7b2c4")
const BODY=[
["move","Chůze","Pohyb vzhledem k natočení kamery.","up"],
["run","Běh","Zrychlí pohyb po zemi. V ovládání vyber držení nebo přepínání.","run"],
["jump","Skok","Odraz od země. Krátce stiskni a pusť.","jump"],
["wing","Krátký přelet","Rozběhni se, odraz se a drž klávesu. Při přeletu můžeš upravit směr.","jump"],
["glide","Plachtění","Při sestupu drž klávesu. Mávání omezí rychlost pádu až po dobu 0,99 s od odrazu.","jump"],
["crow","Zakokrhání","Zastav se a zavolej. Ptáci vzlétnou, ve skalách odpoví ozvěna. Další volání po 4,2 s.","crow"],
["dig","Hrabání","V měkké půdě do tří metrů od stopy vyhrabeš drobný nález. Zkus se podívat pod kořeny.","dig"],
["peck","Klování","Přibliž se k drobnému mechanismu nebo předmětu. Zobák použiješ podle situace.","use"],
["sound","Naslouchání","Podrž a soustřeď se na vodu, kroky nebo kameny. Chůze zpomalí na 22 %.","listen"],
["rest","Meditace","Usaď se. Po 3,2 s se otevře odemčený zrak. Pohybem vstaneš.","sit"]]
const ASPECTS=["Otisky u ohně a na cestě, světlo v tůni a pod kořeny.","U Martinových krystalů zakokrhej a poslouchej. Šev ve skále má dvě výpovědi.","Při setkání s duší ji můžeš požádat o vzpomínku.","Vrať se k náhonu a všimni si, kudy by voda ještě mohla téct.","Usedni tam, kde cesta začala. Nech pět proudů splynout a prozkoumej první stopu."]
const GIFTS=["Dosah nálezů se zvětší ze 3 na 5 metrů.","Volání zesílí. Rezonance po druhém plameni dosáhne 31 m a vydrží 7 s.","Působení plachtění se prodlouží až na 1,58 s od odrazu. Patrik ve vzduchu snáz mění směr.","Ponoření do meditace už po 1,45 s. S pátým plamenem přibližně po sekundě."]
var w
var u
var active=-1
var tabbar
var panel
var category=0
var selected=""
var skill=0
var capture=""
var slot=0
var scroll=0
var field
var note=""
var recalling=false
var compact=false
var detail=false
var ledger=preload("res://labyrinth/logbook.gd").new()
var tab_root=""
var map_return=false
var diary_site=-1
var before=""
func setup(app):
	w=app
	u=w.ui
	u.process_mode=Node.PROCESS_MODE_ALWAYS
	u.host.theme=Art.theme_for_game()
func detach():
	if is_instance_valid(tabbar):
		tabbar.hide()
		tabbar.queue_free()
	tabbar=null
	if active>=0 or u.pause_mode:w.get_tree().paused=false
	u.pause_mode=false
	active=-1
	capture=""
	recalling=false
	map_return=false
	diary_site=-1
func sound():
	if w.options.ui_volume>0:w.voice.click.play()
func heading(p,text,n=17,color=INK,book=false):
	var l=u.label(p,text,n,color,book)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return l
func column(p,wide=0):
	var outer=PanelContainer.new()
	p.add_child(outer)
	outer.add_theme_stylebox_override("panel",Art.box("141b2af5","394356",18))
	outer.custom_minimum_size.x=wide
	if not wide:outer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var scrollbox=ScrollContainer.new()
	scrollbox.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scrollbox.follow_focus=true
	outer.add_child(scrollbox)
	var v=VBoxContainer.new()
	scrollbox.add_child(v)
	v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",10)
	return v
func row(p):
	var h=HBoxContainer.new()
	p.add_child(h)
	h.add_theme_constant_override("separation",9)
	return h
func button(p,text,cb,glyph="",on=false):
	var z=Button.new()
	p.add_child(z)
	z.text=text
	z.alignment=HORIZONTAL_ALIGNMENT_LEFT
	z.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	z.custom_minimum_size.y=42
	z.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	z.tooltip_text=text
	if glyph:z.icon=Art.icon(glyph,{"done":"72cdb9","star":"be9deb","target":"76c7fa","talk":"ede7d8"}.get(glyph,"d8b66a"))
	if on:
		z.add_theme_stylebox_override("normal",Art.box("31424b","72cdb9"))
		z.add_theme_color_override("font_color",JADE)
	z.pressed.connect(sound)
	z.pressed.connect(cb)
	return z
func header():
	if is_instance_valid(tabbar):tabbar.hide();tabbar.queue_free()
	tabbar=HBoxContainer.new()
	tabbar.theme=u.host.theme
	u.add_child(tabbar)
	tabbar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	tabbar.offset_left=34
	tabbar.offset_right=-34
	tabbar.offset_top=10
	tabbar.offset_bottom=58
	tabbar.add_theme_constant_override("separation",5)
	for i in TABS.size():
		var tab=button(tabbar,TABS[i],open.bind(i),GLYPHS[i],i==active)
		tab.alignment=HORIZONTAL_ALIGNMENT_CENTER
		tab.tooltip_text=TABS[i]+("    ·    "+w.keys.key(KEYS[i]) if KEYS[i] in w.keys.TABLE else "")
		var style=Art.box("17605e" if i==active else "101522fc","72cdb9" if active==i else "505363",8)
		tab.add_theme_stylebox_override("normal",style)
	var leave=button(tabbar,"Zavřít",close)
	leave.alignment=HORIZONTAL_ALIGNMENT_CENTER
	leave.size_flags_stretch_ratio=.54
func close():
	if active==6:w.apply()
	w.play()
func open(i,at=null):
	if w.title or w.editing or w.loading:return
	if active==6 and i!=6:w.apply()
	if i!=1:
		map_return=false
		diary_site=-1
	if active!=i:detail=false;recalling=false
	capture=""
	w.veil.release()
	w.keys.running=false
	active=i
	w.rpg.inventory_open=false
	w.get_tree().paused=true
	w.tracker.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	header()
	compact=w.get_window().size.x<1400
	match i:
		0:quests()
		1:u.atlas(at)
		2:w.rpg.inventory()
		3:skills()
		4:insights()
		5:souls()
		6:u.settings()
	tab_root=u.section
func surface(title,sub):
	u.clear("codex")
	var bg=ColorRect.new()
	u.host.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color=Color("080e1adf")
	var margin=MarginContainer.new()
	u.host.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.offset_top=78 if active>=0 else 35
	margin.offset_bottom=-28
	margin.offset_left=36
	margin.offset_right=-36
	var v=VBoxContainer.new()
	margin.add_child(v)
	v.add_theme_constant_override("separation",15)
	var top=row(v)
	heading(top,title,30,GOLD,true)
	var text=heading(top,sub,16,GREY)
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	panel=row(v)
	panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	u.card=v
	if not w.byti.record.get("reduced",false):
		v.modulate.a=.3
		v.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(v,"modulate:a",1.,.15)
func filtered(rows,i):
	return rows.filter(func(q):return ledger.belongs(q,i))
func choose_group(i):
	category=i
	detail=false
	selected=""
	recalling=false
	quests()
func choose(id):
	selected=id
	recalling=false
	detail=true
	quests()
func quests():
	surface("Deník poutníka","PŘIJATÉ VÝPRAVY     /     "+w.keys.key("compass")+"   navigace")
	var entries=ledger.collect(w)
	var tasks=filtered(entries,category)
	if not compact or not detail:
		var categories=column(panel,297)
		heading(categories,"KAPITOLY",14,JADE)
		for i in ledger.GROUPS.size():
			var n=filtered(entries,i).size()
			var btn=button(categories,ledger.GROUPS[i]+"   ·   "+str(n),choose_group.bind(i),["book","star","flame","feather","sound","map","done","lock"][i],i==category)
			if i==category:btn.grab_focus()
		if w.tracker.focus!="":button(categories,"Ukončit sledování",stop,"target")
	var mid=column(panel,424 if not compact or detail else 0)
	heading(mid,ledger.GROUPS[category],22,GOLD,true)
	if tasks.is_empty():
		heading(mid,"Tahle stránka zatím zůstává prázdná.",18,INK)
		heading(mid,"Nová výprava se zapíše, až se pro ni rozhodneš v rozhovoru.",16,GREY)
		detail=false
		return
	if selected not in tasks.map(func(q):return q.id):selected=tasks[0].id
	var current
	for q in tasks:
		var tracked=ledger.tracked(q)
		var focus=selected==q.id
		if focus:current=q
		var mark="target" if tracked else "done" if q.state=="done" else "return" if q.state=="turnin" else "feather" if q.group==3 else "flame" if q.group==2 else "book"
		var btn=button(mid,q.title+"\n"+ledger.STATES[q.state]+"   ·   "+q.goal,choose.bind(q.id),mark,focus)
		btn.custom_minimum_size.y=80
		btn.add_theme_font_size_override("font_size",16)
		if focus and detail:btn.grab_focus()
	if compact and not detail:return
	var v=column(panel)
	heading(v,current.giver.to_upper()+"    /    "+ledger.STATES[current.state],15,JADE)
	heading(v,current.title,26,GOLD,true)
	if recalling:
		for line in current.talk:heading(v,line,17,INK)
		button(v,"Zpět k výpravě",choose.bind(selected))
		return
	heading(v,current.desc,18)
	if current.state not in ["done","failed"]:
		heading(v,"NYNÍ     /     "+current.area,14,JADE)
		heading(v,current.goal,19)
	if current.items:heading(v,"V brašně    ·    "+", ".join(current.items),16)
	if current.reward:heading(v,"Získáno    ·    "+current.reward,17,GOLD)
	if current.route and current.state not in ["done","failed"]:
		var h=row(v)
		button(h,"Přestat sledovat" if ledger.tracked(current) else "Sledovat úkol",track.bind(current),"target")
		button(h,"Ukázat na mapě",show_destination.bind(current),"map")
	if current.talk:button(v,"Připomenout rozhovor",recall,"talk")
	if current.actions.is_valid():button(v,"Podrobnosti výpravy",current.actions,"book")
	if current.steps:
		heading(v,"TVÉ KROKY",14,JADE)
		for step in current.steps:heading(v,"✓   "+str(step),16,GREY)
	button(v,"Zpět",back)
func stop():
	w.tracker.select_goal("")
	quests()
func recall():
	recalling=true
	quests()
func track(q):
	ledger.toggle(q)
	quests()
func show_destination(q):
	map_goal(ledger.route(q),q.route,q.target)
func map_goal(goal=null,route="",pin=""):
	if goal==null:goal=w.tracker.quest(w.tracker.focus)
	if not goal:return u.note("Zatím nesleduješ žádný cíl.")
	if active==0:map_return=true
	if w.rpg.inside():
		open(1,w.tracker.cave_leg(route,goal,pin))
		return
	open(1,goal[3]+(w.ORIGIN if goal[2] else Vector2.ZERO))
func pick_skill(i):
	skill=i
	skills()
func sigil(v,fire):
	var a=Art.new()
	v.add_child(a)
	a.ring=fire
	a.still=w.byti.record.get("reduced",false)
	a.flames=w.byti.s.count()
	a.feathers=w.journey.feathers.size()
	a.custom_minimum_size.y=257 if fire else 47
	a.mouse_filter=Control.MOUSE_FILTER_IGNORE
func skills():
	surface("Patrikova cesta","TĚLO      /      PĚT PLAMENŮ      /      POUŤ PEŘÍ")
	var v=column(panel,318)
	heading(v,"TĚLESNÉ SCHOPNOSTI",15,JADE)
	for i in BODY.size():
		var desc=BODY[i]
		var z=button(v,desc[1]+"    ·    "+w.keys.key(desc[3]),pick_skill.bind(i),desc[0],skill==i)
		if skill==i:z.grab_focus()
	var middle=column(panel,402)
	var n=w.byti.s.count()
	var count=w.journey.feathers.size()
	heading(middle,"Plameny bytí     ·     %d / 5"%n,22,GOLD,true)
	sigil(middle,true)
	for j in 5:
		var z=button(middle,w.veil.TITLES[j].split("   ")[0],pick_skill.bind(j+10),"flame" if j<n else "lock",skill==j+10)
		if skill==j+10:z.grab_focus()
	var right=column(panel)
	var unlocked=skill<10 or skill<10+n or (skill>=15 and skill<15+count)
	var kind="AKTIVNÍ" if skill<10 else "PLAMEN" if skill<15 else "PASIVNÍ"
	var icon=TextureRect.new()
	right.add_child(icon)
	icon.texture=Art.icon(BODY[skill][0] if skill<10 else "flame" if skill<15 else "feather","d8b66a" if unlocked else "7f8eab",40)
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heading(right,kind+"     /     "+("ODEMČENO" if unlocked else "ZAMČENO"),14,JADE if unlocked else GREY)
	if skill<10:
		var d=BODY[skill]
		heading(right,d[1],28,GOLD,true)
		var binding=w.keys.key(d[3])
		if skill==0:binding="  ".join(["up","left","down","right"].map(func(id):return w.keys.key(id)))
		heading(right,binding+"    ·    Od začátku pouti",17,JADE)
		heading(right,d[2],18)
		heading(right,["Obejdi jabloň a sleduj liščí stopy.","Rozběhni se na otevřené louce.","Přeskoč nízký kořen.","Přeleť krátký příkop.","Snes se z kamenné římsy.","U severní loutny odpověz Martinovi.","U jabloně odhrň listí.","Zkus západku u Rady mlčenlivých.","Zaposlouchej se v Katedrále ozvěn.","Usedni u Jana před svítáním."][skill],16,JADE)
		var adv={4:2,5:1,6:0,9:3}.get(skill,-1)
		if adv>=0 and count>adv:heading(right,GIFTS[adv],16,JADE)
		if skill==2:heading(right,"Nastavená výška    %.2f m"%w.options.jump_height,16,GREY)
	elif skill<15:
		heading(right,w.veil.TITLES[skill-10],26,GOLD,true)
		heading(right,"Plamen %d    ·    "%(skill-9)+w.keys.key("vision")+"    /    "+("přepnout" if w.options.toggle_sight else "podržet"),17,JADE)
		heading(right,ASPECTS[skill-10],18)
	else:
		heading(right,w.veil.BONUS[skill-15],23,GOLD,true)
		heading(right,"Pouť peří    /    pero %d"%(skill-14),16,JADE)
		heading(right,GIFTS[skill-15],18)
		heading(right,w.keys.key(["dig","crow","jump","sit"][skill-15])+"    ·    "+["Zkus hlínu pod starým stromem.","Zavolej u krystalů.","Snes se z nízké skály.","Ztiš se u pramene."][skill-15],16,JADE)
	heading(right,"POSVÁTNÁ PERA     ·     %d / 4"%count,15,JADE)
	sigil(right,false)
	for j in 4:
		var z=button(right,["Hlína","Ohlas","Letky","Ztišení"][j],pick_skill.bind(15+j),"feather" if j<count else "lock",skill==15+j)
		if skill==15+j:z.grab_focus()
var diary=false
func flip_diary():
	diary=not diary
	open(4)

func show_return(site):
	if w.rpg.inside():return
	diary_site=site
	var s=w.wild.PLACES[site]
	open(1,s[3]+(w.ORIGIN if s[2] else Vector2.ZERO))

func travel_notes(text):
	var st=w.wild.state
	heading(text,"Kniha cesty",27,GOLD,true)
	heading(text,"Příhody   %d    ·    Vlastní značky   %d"%[st.recollections.size(),st.marks.size()],16,JADE)
	if st.get("greeted",false):heading(text,"Stačí zapískat, když stojíme. Rezka se otočí hned. Slída si dá načas.",17)
	var visits=w.rpg.paths.visits
	var heard=w.rpg.data.heard
	var order=[]
	for id in visits.rows:
		if visits.stage(id) in [0,1,2]:order.append(id)
	order.append_array(heard)
	if order:
		heading(text,"Sedm hlasů    /    %d ze 7"%heard.size(),20,GOLD,true)
		if heard:
			var score=preload("res://rpg/score.gd").new()
			score.name="Noty"
			text.add_child(score)
			score.build(w,heading(text,"Vyber tón a poslechni si místo, kde jsi ho našel.",16,GREY))
		if visits.complete():
			heading(text,"Pod jabloní jsem poznal první tón. Vybavilo se mi i to, kde jsem při něm stál." if w.rpg.data.get("chorus",false) else "Vrať se k Jabloni dvou ocasů v Sýkořicích. Všechny hlasy už znáš.",17,JADE)
		else:
			heading(text,"Zastav se znovu tam, kde ses rozhodl. Na místě použij ["+w.keys.key("use")+"] a vyber Návrat.",16,JADE)
	for id in order:
		var ending=w.rpg.defs[id].get("endings",{}).get(str(w.rpg.data.choices[id]))
		if ending:
			heading(text,w.rpg.defs[id].name,21,GOLD,true)
			heading(text,ending[1],17)
			var site=visits.origin(id)
			if id in heard:
				heading(text,"%d   /   "%(heard.find(id)+1)+visits.current(id).title,16,JADE)
				heading(text,visits.current(id).text,17)
			else:heading(text,visits.label(id),17,JADE)
			if not w.rpg.inside():button(text,w.wild.PLACES[site][0]+"   ·   Atlas",show_return.bind(site),"map")
	if not st.recollections:heading(text,"U Jabloně dvou ocasů v Sýkořicích poletuje osamělý lístek. Zastav se a chvíli ho pozoruj.",17)
	var ids=st.recollections.keys()
	ids.reverse()
	for id in ids:
		if id not in w.wild.moments:continue
		var s=w.wild.PLACES[int(id)]
		var season=clampi(int(st.recollections[id]),0,3)
		heading(text,s[0]+"   ·   "+["jaro","léto","podzim","zima"][season],20,GOLD,true)
		heading(text,w.wild.moments[id].text,17)
		if not w.rpg.inside():button(text,"Najít místo v atlasu",open.bind(1,s[3]+(w.ORIGIN if s[2] else Vector2.ZERO)),"map")

func insights():
	surface("Patrikovo poznání","CESTA    /    "+str(w.veil.memory.seen.size())+"   OTISKŮ")
	var v=column(panel,412)
	heading(v,"Místa, která si pamatují",25,GOLD,true)
	sigil(v,true)
	button(v,"Zápisník vzpomínek" if diary else "Kniha cesty",flip_diary,"feather",diary)
	button(v,"Patrikovy ozvěny",w.journey.notes,"feather")
	button(v,"Krajina a setkání",w.wild.catalog,"map")
	button(v,"Obřadní místa",w.journey.atlas,"star")
	if w.rpg.phase("spring")==3:heading(v,w.rpg.echoes.outcome(),17,JADE)
	if w.rpg.phase("lastbeat")==3:heading(v,"Poslední doba   ·   Nechal jsem místo větru. Loutna mi teď odpovídá sama.",17,JADE)
	button(v,"Výpravy ve skalách",w.ruins.maze.notes,"sound")
	button(v,"Omezit pohyb efektů     ·     "+("ano" if w.byti.record.get("reduced",false) else "ne"),w.byti.reduce_motion,"eye")
	var text=column(panel)
	if diary:
		travel_notes(text)
		return
	heading(text,"Zápisník vzpomínek",27,GOLD,true)
	if not w.veil.memory.seen:heading(text,"Vrať se po získání prvního plamene k bráně a otevři duchovní zrak.",18)
	for id in w.veil.memory.seen:
		var place=w.veil.layers.PLACES.get(id)
		if not place:continue
		heading(text,place[3],21,JADE,true)
		heading(text,place[4],17)
	if w.veil.memory.garden.has("bed"):heading(text,"V náhonu teče voda i k mladým rostlinám.",17,JADE)
	for k in ["still","quint","air","ear"]:
		if w.veil.memory.seen.has(k):heading(text,{"still":"Nádech u ohně","quint":"Kvinta v křemeni","air":"Průvan","ear":"Tep ve kameni"}[k],17,GOLD)
func souls():
	surface("Deset duší","DVA SVĚDCI    /    PĚT MÍST")
	for side in 2:
		var v=column(panel)
		for i in range(side,10,2):
			var soul=w.chapter.s.book.trials[i>>1].voices[i%2]
			button(v,soul.name+"   ·   "+soul.role,w.tracker.visit_soul.bind(i),"soul")
			var state=w.veil.memory.souls.get(soul.id,"")
			heading(v,w.veil.layers.SOUL[i] if state in ["shared","quiet"] else "Vzpomínka zatím zůstává u svého svědka.",16,JADE if state else GREY)
func controls():
	before=u.section
	capture=""
	note=""
	scroll=0
	bindings()
func bindings():
	surface("Ovládání","VYBER KLÁVESU     /     DELETE   odebrat alternativu     /     ESC   zrušit")
	var v=column(panel)
	var captions=row(v)
	heading(captions,"Akce",17,GOLD).size_flags_stretch_ratio=1.5
	heading(captions,"Hlavní",17,GOLD)
	heading(captions,"Druhá",17,GOLD)

	for id in w.keys.TABLE:
		var h=row(v)
		var caption=heading(h,w.keys.TABLE[id][0],17)
		caption.size_flags_stretch_ratio=1.5
		for i in 2:
			var selected_slot=capture==id and slot==i
			var z=button(h,"Stiskni klávesu…" if selected_slot else w.keys.key(id,i),begin_capture.bind(id,i),"",selected_slot)
			if selected_slot:z.grab_focus()
	field=v.get_parent()
	field.set_deferred("scroll_vertical",scroll)
	var opts=column(panel,493)
	heading(opts,"Rozložení kláves",23,GOLD,true)
	button(opts,"Výchozí   ·   Ozvěny krajiny",preset.bind(false),"star")
	button(opts,"Původní   ·   Svět za závojem",preset.bind(true),"feather")
	heading(opts,note if note else "Druhou klávesu můžeš přiřadit i na numerické klávesnici.",16,JADE)
	button(opts,"Běh    /    "+("přepnout" if w.keys.toggle_run else "držet"),switch.bind("run"))
	button(opts,"Duchovní zrak    /    "+("přepnout" if w.options.toggle_sight else "držet"),switch.bind("sight"))
	button(opts,"Obrátit pohyb myši    /    "+("ano" if w.keys.invert else "ne"),switch.bind("invert"))
	var l=heading(opts,"Citlivost kamery    %.2f"%w.keys.sensitivity,17)
	var slider=HSlider.new()
	opts.add_child(slider)
	slider.min_value=.25
	slider.max_value=3.
	slider.step=.05
	slider.value=w.keys.sensitivity
	slider.value_changed.connect(func(vv):w.keys.sensitivity=vv;l.text="Citlivost kamery    %.2f"%vv;w.keys.save())
	heading(opts,("Prostřední tlačítko otáčí pohled." if w.keys.legacy else "Táhni pravým tlačítkem pro otáčení, prostředním obnov pohled.")+" Přiblížení ovládá kolečko. V rozhovoru lze použít i šipky a myš.",16,GREY)
	heading(opts,"V obcích    Alt + F   volná kamera    /    Alt + N   minimapa    /    Alt + V   pohled    /    Alt + G   vozidlo.    F8   editor.",15,GREY)
	button(opts,"Zpět",back)
func begin_capture(id,i):
	scroll=field.scroll_vertical
	capture=id
	slot=i
	note="Nová klávesa    /    "+w.keys.TABLE[id][0]
	bindings()
func capture_key(code):
	if code==KEY_ESCAPE and not Input.is_key_pressed(KEY_SHIFT):note="Změna zrušena."
	else:note=w.keys.assign(capture,slot,0 if code==KEY_DELETE else code)
	capture=""
	bindings()
func preset(old):
	w.keys.layout(old)
	w.keys.invert=false
	w.keys.sensitivity=1.
	w.keys.toggle_run=false
	w.keys.save()
	note="Rozložení obnoveno."
	bindings()
func switch(id):
	scroll=field.scroll_vertical
	if id=="sight":w.options.toggle_sight=not w.options.toggle_sight;w.apply()
	elif id=="run":w.keys.toggle_run=not w.keys.toggle_run;w.keys.running=false
	else:w.keys.invert=not w.keys.invert
	w.keys.save()
	bindings()
func back():
	if u.section=="codex" and is_instance_valid(field) and field.is_inside_tree():
		capture=""
		if before=="settings":u.settings()
		elif before=="veil_settings":u.veil_settings()
		elif before=="play":w.play()
		else:u.back()
	elif u.section=="stone_note":w.ruins.maze.notes()
	elif u.section in ["sound","veil_settings"]:u.settings()
	elif active<0:u.back()
	elif u.section!=tab_root:open(active)
	elif active==1 and diary_site>=0:open(4)
	elif active==1 and map_return:map_return=false;open(0);detail=true;quests()
	elif active==0 and recalling:recalling=false;quests()
	elif active==0 and detail:detail=false;quests()
	else:
		close()
func handle(id,k):
	if id=="back":back();return true
	if id=="book" or id==KEYS[active]:
		close()
		return true
	if id in KEYS:open(KEYS.find(id));return true
	if k in [KEY_LEFT,KEY_RIGHT] and not w.get_viewport().gui_get_focus_owner() is HSlider:
		open(posmod(active+(1 if k==KEY_RIGHT else -1),7))
		return true
	if active==1 and u.section=="chapter" and (id in ["up","down"] or k in [KEY_UP,KEY_DOWN]):
		var event=InputEventKey.new()
		event.pressed=true
		event.keycode=KEY_UP if id=="up" or k==KEY_UP else KEY_DOWN
		return w.byti.key_input(event)
	if id=="use":
		var z=w.get_viewport().gui_get_focus_owner()
		if z is OptionButton and not z.disabled:z.show_popup()
		elif z is CheckBox and not z.disabled:z.button_pressed=not z.button_pressed
		elif z is Button and not z.disabled:z.pressed.emit()
		return true
	if id in ["up","down"]:
		var z=w.get_viewport().gui_get_focus_owner()
		var next=z.find_prev_valid_focus() if z and id=="up" else z.find_next_valid_focus() if z else tabbar.get_child(0)
		if next:next.grab_focus()
		return true
	return false
