extends CanvasLayer
var app
var veil
var host
var hint
var signpost
var toast
var toast_time=0.
var prompt
var card
var gold=Color("edc989")
var cream=Color("f7ead7")
var silver=Color("becbd8")
var serif=preload("res://echo/art/title.ttf")
var section=""
var vista=true
var pause_mode=false
var subpage=""
var last_key=""
var seek_bar
var seek_time
var seeking=false
func setup(owner_node):
	layer=5
	app=owner_node
	veil=ColorRect.new()
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.material=ShaderMaterial.new()
	veil.material.shader=preload("res://echo/veil.gdshader")
	host=Control.new()
	add_child(host)
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter=Control.MOUSE_FILTER_IGNORE
	signpost=floating(Vector2(0,0),Vector2(29,22),Vector2(790,46),17,gold)
	toast=floating(Vector2(.5,0),Vector2(-370,78),Vector2(740,46),20,cream)
	prompt=floating(Vector2(.5,1),Vector2(-430,-92),Vector2(860,54),18,cream)
	hint=floating(Vector2(0,1),Vector2(26,-42),Vector2(1250,32),14,silver)

func anchor(n,at,bias,extent):
	n.anchor_left=at.x
	n.anchor_top=at.y
	n.anchor_bottom=at.y
	n.anchor_right=at.x
	n.position=host.size*at+bias
	n.size=extent

func floating(at,bias,extent,s,color):
	var l=label(self,"",s,color)
	anchor(l,at,bias,extent)
	l.add_theme_color_override("font_shadow_color",Color.BLACK)
	l.add_theme_constant_override("shadow_offset_y",2)
	l.add_theme_color_override("font_outline_color",Color("101728b0"))
	l.add_theme_constant_override("outline_size",5)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if at.x==.5 else HORIZONTAL_ALIGNMENT_LEFT
	return l

func label(parent,text,s=20,color=Color.WHITE,book=false):
	var l=Label.new()
	parent.add_child(l)
	l.text=text
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",s)
	l.add_theme_color_override("font_color",color)
	if book:l.add_theme_font_override("font",serif)
	return l

func plate(bg,border=false):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(bg)
	if border:
		s.border_color=Color("d8b073aa")
		s.border_width_top=1
		s.border_width_bottom=1
	s.content_margin_left=22
	s.content_margin_right=22
	s.content_margin_top=5
	s.content_margin_bottom=5
	return s

func btn(parent,text,action,large=false):
	var b=Button.new()
	parent.add_child(b)
	b.text=text
	b.add_theme_font_size_override("font_size",25 if large else 18)
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if section in ["chapter","dialog"] else TextServer.AUTOWRAP_OFF
	if large:b.add_theme_font_override("font",serif)
	b.alignment=HORIZONTAL_ALIGNMENT_CENTER if large else HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_color_override("font_color",cream)
	b.add_theme_color_override("font_hover_color",gold)
	b.add_theme_color_override("font_focus_color",gold)
	b.add_theme_color_override("font_pressed_color",Color("48c9b0"))
	b.add_theme_color_override("font_disabled_color",Color("adaabb99"))
	for k in ["normal","disabled","focus","pressed","hover"]:
		b.add_theme_stylebox_override(k,plate("e8b96718" if k in ["pressed","hover","focus"] else "00000000",k in ["pressed","hover","focus"]))
	b.custom_minimum_size.y=46 if large else 36
	if section in ["chapter","dialog"]:
		b.text=text if text.begins_with("›") or text.begins_with("◆") or text.begins_with("?") or text.begins_with("!") else "›     "+text
		b.custom_minimum_size.y=43
		for state in ["normal","hover","focus","pressed"]:
			var skin=plate("192439" if state=="normal" else "403241")
			skin.border_width_left=2
			skin.border_color=Color("647a8b") if state=="normal" else gold
			b.add_theme_stylebox_override(state,skin)
	b.pressed.connect(func():
		if app.voice.click.is_inside_tree() and app.options.ui_volume>0:app.voice.click.play()
		if section in ["chapter","dialog"]:app.voice.response(text))
	b.pressed.connect(action)
	return b

func clear(next):
	section=next
	app.realm.visible=not (app.title and vista and next=="menu")
	for c in host.get_children():
		host.remove_child(c)
		c.queue_free()
	signpost.visible=next=="play"
	prompt.visible=next=="play"
	hint.visible=next=="play"
	veil.visible=not app.in_village()
	veil.material.set_shader_parameter("title",1. if next=="menu" else .05)
	toast.text=""

func note(text):
	toast.text=text
	toast_time=4.
	toast.modulate.a=1.

func timestamp(sec):
	return "%02d:%02d"%[floori(sec/60.),int(sec)%60]

func tick(dt):
	if section=="music" and is_instance_valid(seek_bar) and app.music.stream:
		if not seeking:seek_bar.set_value_no_signal(app.music.get_playback_position())
		seek_time.text=timestamp(seek_bar.value)+"    /    "+timestamp(seek_bar.max_value)
	toast_time-=dt
	toast.modulate.a=clampf(toast_time*2.,0.,1.)
	if toast_time<0.:toast.text=""

func menu():
	clear("menu")
	if vista:
		var photo=landscape(host,Rect2(Vector2.ZERO,host.size),0.)
		photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var view=btn(host,"Živé nádvoří" if vista else "Výhled na Trosky",func():vista=not vista;menu())
	anchor(view,Vector2(1,0),Vector2(-219,27),Vector2(184,40))
	var title=Control.new()
	host.add_child(title)
	anchor(title,Vector2(0,.5),Vector2(92,-314),Vector2(370,630))
	title.add_child(preload("res://echo/trim.gd").new())
	var text=label(title,"P A T R I K",68,cream,true)
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	text.position=Vector2(0,118)
	text.size=Vector2(370,99)
	var sub=label(title,"C E S T A    Z A    E L O H I M",16,gold)
	sub.position=Vector2(0,202)
	sub.size=Vector2(370,30)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var edition=label(title,"VI     /     SVĚT ZA ZÁVOJEM",15,Color("98d6ca"))
	edition.position=Vector2(0,231)
	edition.size=Vector2(370,24)
	edition.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var list=VBoxContainer.new()
	title.add_child(list)
	list.position=Vector2(13,263)
	list.size=Vector2(344,328)
	var fresh=btn(list,"Nová cesta",paths,true)
	var cont=btn(list,"Pokračovat",app.resume_path,true)
	cont.disabled=not app.has_save()
	btn(list,"Načíst hru",slots,true)
	btn(list,"Píseň pouti",music_panel,true)
	btn(list,"Ovládání",controls,true)
	btn(list,"Nastavení",settings,true)
	btn(list,"Opustit hru",app.leave,true)
	fresh.grab_focus()
	var copy=label(host,"© ČÚZK   ·   © OpenStreetMap contributors   ·   Poly Haven",13,silver)
	anchor(copy,Vector2(0,1),Vector2(34,-37),Vector2(540,26))
	var dev=btn(host,"Editor obyvatel   ·   Ctrl + Shift + I",app.open_editor)
	dev.add_theme_font_size_override("font_size",14)
	anchor(dev,Vector2(1,1),Vector2(-324,-57),Vector2(312,41))

func panel(page,title,w,h,top=0):
	clear(page)
	var p=PanelContainer.new()
	host.add_child(p)
	p.add_theme_stylebox_override("panel",plate("0c1223f5",true))
	anchor(p,Vector2(.5,.5),Vector2(-w*.5,-h*.5+top),Vector2(w,h))
	card=VBoxContainer.new()
	p.add_child(card)
	card.add_theme_constant_override("separation",6)
	label(card,title,30,gold,true)

func paths():
	panel("paths","VI    /    Svět za závojem",740,310)
	label(card,"Trosky    /    U věčného ohně",22,gold,true)
	label(card,"Promluv s Janem. Na cestě hledej očíslované kameny.",18,silver)
	btn(card,"Začít u ohně",app.start.bind("chapter")).grab_focus()
	btn(card,"Zpět",menu)

func pause_screen():
	panel("pause","Na okamžik",600,555)
	btn(card,"Pokračovat",app.play).grab_focus()
	if not app.rpg.inside() and not app.wild.riding() and (not app.in_village() or app.village.car==null):btn(card,"Deník a místa obřadů   ·   F2",app.journey.journal)
	btn(card,"Píseň pouti   ·   F4",music_panel)
	btn(card,"Uložit cestu",app.manual_save)
	btn(card,"Načíst hru",slots)
	btn(card,"Ovládání",controls)
	btn(card,"Nastavení",settings)
	if not app.wild.riding() and not app.rpg.inside():btn(card,"Editor obyvatel",app.open_editor)
	btn(card,"Hlavní menu",app.home)
	btn(card,"Opustit hru",app.leave)

func slots():
	panel("slots","Uložené cesty",660,450)
	for pair in [["pout","Poslední cesta"],["ohen","Vzpomínka u ohně"],["pout.bak","Předchozí cesta"]]:
		var save=app.read_save(pair[0])
		var b=btn(card,pair[1]+("    ·    "+save.when if not save.is_empty() else "    ·    prázdné"),app.load_path.bind(pair[0]))
		b.disabled=save.is_empty()
	btn(card,"Zpět",back).grab_focus()

func row(text):
	var line=HBoxContainer.new()
	card.add_child(line)
	var l=label(line,text,18,silver)
	l.custom_minimum_size=Vector2(280,33)
	return line

func options(text,values,selected,cb):
	var choose=OptionButton.new()
	row(text).add_child(choose)
	choose.custom_minimum_size.x=316
	for item in values:choose.add_item(item)
	choose.select(selected)
	choose.item_selected.connect(cb)

func settings():
	panel("settings","Nastavení",732,649)
	var o=app.options
	options("Kvalita",["Nízká","Střední","Vysoká","Ultra"],int(o.quality),func(i):app.preset(i);settings())
	options("Atmosféra",app.env.MODES,int(o.atmosphere),func(i):o.atmosphere=i;app.env.apply(o))
	for p in [["Hustota porostu","density",.3,1.65,.05],["Dohled v sektorech","radius",1,4,1]]:
		var line=row(p[0])
		var slider=HSlider.new()
		line.add_child(slider)
		slider.custom_minimum_size.x=246
		slider.min_value=p[2]
		slider.max_value=p[3]
		slider.step=p[4]
		var key=p[1]
		slider.value=o[key]
		var num=label(line,str(o[key]),16,gold)
		slider.value_changed.connect(func(v):o[key]=v;num.text=str(v))
	for pair in [["Stíny","shadows"],["Mlha","fog"],["Záře a částice","glow"]]:
		var check=CheckButton.new()
		row(pair[0]).add_child(check)
		var key=pair[1]
		check.button_pressed=o[key]
		check.toggled.connect(func(v):o[key]=v;app.env.apply(o))
	btn(card,"Svět za závojem    ·    schopnosti a krajina",veil_settings)
	btn(card,"Zvuk",app.voice.menu)
	btn(card,"Dílna    ·    úkoly, předměty a značky",app.rpg.workshop.open)
	btn(card,"Hlasy a dabing    ·    editor",app.voice.studio.open)
	btn(card,"Použít a vrátit se",func():app.apply();back())

func back():
	if app.title:menu()
	else:pause_screen()

func dialog(_key):
	app.byti.advise()

func resting():
	panel("rest","Věčný oheň",600,332,135)
	label(card,"I zavřené oči poznají světlo.",21,cream,true)
	btn(card,"Meditovat    ·    přijmout vzpomínku",app.reflect)
	btn(card,"Uložit u ohně",app.at_fire)
	if app.byti.s.has("plant") and not app.byti.record.get("morning",false):
		btn(card,"Počkat na první svítání",func():
			app.options.atmosphere=0
			app.env.apply(app.options)
			app.memory.time+=1.
			app.play())
	btn(card,"Vstát",app.play).grab_focus()

func atlas(center=null):
	if app.in_village():app.village.process_mode=Node.PROCESS_MODE_DISABLED
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	panel("atlas","Atlas poutníka",1180,686)
	var both=HBoxContainer.new()
	card.add_child(both)
	both.add_theme_constant_override("separation",19)
	var map=preload("res://echo/atlas.gd").new()
	both.add_child(map)
	map.custom_minimum_size=Vector2(762,584)
	map.app=app
	map.prepare()
	var side=VBoxContainer.new()
	both.add_child(side)
	side.custom_minimum_size.x=344
	side.add_theme_constant_override("separation",5)
	label(side,"Země mezi věžemi",24,gold,true)
	label(side,"◉   Patrik      ?   úkol      ◆   cíl\nZlatá   /   sledovaný cíl a stezka\nČísla   /   cestovní kameny po 500 m",16,silver)
	var loc=app.point()
	label(side,"UTM 33N     %.0f E   %.0f N"%[516356+loc.x,5596086-loc.y],14,silver)
	map.info=label(side,"Táhni mapu myší. Přibliž kolečkem.\nKlikni na číslo kamene nebo na úkol.",16,gold)
	map.info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	map.info.custom_minimum_size=Vector2(324,64)
	btn(side,"Najít Patrika",func():map.locate(loc,2.4))
	btn(side,"Celá krajina",func():map.locate(map.NORTH+map.EXTENT*.5,.081))
	btn(side,"Sledovaný cíl",func():
		var q=app.tracker.quest(app.tracker.focus)
		if q:map.locate(q[3]+(app.ORIGIN if q[2] else Vector2.ZERO),2.6)
		else:map.info.text="Vyber úkol v deníku nebo na mapě.")
	if not app.wild.riding() and (not app.in_village() or app.village.car==null):
		btn(side,"Deník a sledování cíle",app.journey.journal)
		if not app.in_village():
			btn(side,"Skrýt světelnou stopu" if app.guide else "Ukázat světelnou stopu",func():app.guide=not app.guide;atlas())
			btn(side,"Následovat světlo    ·    V",func():app.play();app.travel=true)
			
		else:btn(side,"Podrobná místní mapa",func():app.play();app.village.toggle_map())
	if app.byti.ways.current()>=0:btn(side,"Cestovat mezi kameny",app.byti.ways.menu)
	btn(side,"Vzpomínky",memories)
	btn(side,"Zpět    ·    M",app.play)
	if center!=null:
		map.center=center
		map.zoom=2.3
		map.target=map.zoom

func memories():
	app.chapter.say("Vzpomínky","\n\n".join(app.memory.fragments.values()) if app.memory.fragments.size() else "Na popelu zatím není ani stopa.","book")
	app.chapter.option("Zpět na mapu",atlas)

func music_panel():
	panel("music","Patrik, cesta za Elohim",750,554)
	var a=app.music
	var art=TextureRect.new()
	art.texture=preload("res://pilgrimage/Kohouti.png")
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size.y=164
	card.add_child(art)
	var status="Přetáhni do hry soubor MP3 nebo zvol nahrávku níže."
	if a.stream:status=("Hraje" if a.active else "Pozastaveno")+"    /    In Nomine Patrik     ·     F4   přehrát nebo pozastavit"
	label(card,status,17,silver)
	if a.stream:
		seeking=false
		var clock=row("")
		seek_time=clock.get_child(0)
		seek_bar=HSlider.new()
		clock.add_child(seek_bar)
		seek_bar.custom_minimum_size.x=316
		seek_bar.max_value=a.stream.get_length()
		seek_bar.step=.25
		seek_bar.set_value_no_signal(a.get_playback_position())
		seek_bar.drag_started.connect(func():seeking=true)
		seek_bar.drag_ended.connect(func(changed):
			seeking=false
			if changed:a.seek(minf(seek_bar.value,seek_bar.max_value-.2)))
		seek_bar.value_changed.connect(func(value):
			if not seeking:a.seek(minf(value,seek_bar.max_value-.2)))
	var line=row("Hlasitost hudby")
	var slider=HSlider.new()
	slider.custom_minimum_size.x=316
	slider.max_value=1.
	slider.step=.01
	slider.value=app.options.music
	slider.value_changed.connect(func(value):app.options.music=value)
	slider.drag_ended.connect(func(_changed):app.apply())
	line.add_child(slider)
	if a.stream:btn(card,"Pozastavit" if a.active else "Přehrát",a.toggle)
	btn(card,"Vybrat nahrávku MP3…",a.browse)
	btn(card,"Zpět",back).grab_focus()

func picture(parent,texture,rect):
	var p=TextureRect.new()
	parent.add_child(p)
	p.texture=texture
	p.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.position=rect.position
	p.size=rect.size
	return p

func landscape(parent,rect,dim):
	var p=picture(parent,preload("res://pilgrimage/Krajina.png"),rect)
	var m=ShaderMaterial.new()
	m.shader=preload("res://pilgrimage/haze.gdshader")
	m.set_shader_parameter("edge",dim)
	p.material=m
	return p

var bag_art
func folio(page,title,who=""):
	clear(page)
	var scrim=ColorRect.new()
	host.add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color=Color("060916a9")
	var frame=Control.new()
	host.add_child(frame)
	anchor(frame,Vector2(.5,.5),Vector2(-595,-315),Vector2(1190,630))
	var bg=ColorRect.new()
	frame.add_child(bg)
	bg.color=Color("0d1222fc")
	bg.size=frame.size
	var art=Control.new()
	frame.add_child(art)
	art.size=Vector2(400,630)
	art.clip_contents=true
	var backdrop=landscape(art,Rect2(0,0,400,630),1. if who!="" else .12)
	if who=="":backdrop.material.set_shader_parameter("edge",.34)
	var tint=Color("9ee8d7") if who=="book" else (Color("f1a4c4") if who=="martin" else gold)
	var heading="P O U Ť    Č E S K Ý M    R Á J E M"
	var role="Patrikova cesta"
	if who in ["martin","jan"]:
		heading="R O Z H O V O R     /     T R O S K Y" if who=="jan" else "R O Z H O V O R     /     K R U H   T I C H A"
		var clip=AtlasTexture.new()
		clip.atlas=preload("res://pilgrimage/Dvojice.png")
		clip.region=Rect2(768 if who=="martin" else 0,0,768,1024)
		picture(art,clip,Rect2(-37,12,474,632))
		role="Martin   •   Rytmus skal" if who=="martin" else "Jan   •   Svědek"
	elif who in ["rooster","patrik"]:
		heading="P O U Ť    P E Ř Í" if who=="rooster" else "C E S T A    Z A    E L O H I M"
		role="Strážce úsvitu" if who=="rooster" else "Patrik"
		picture(art,preload("res://pilgrimage/Kohouti.png"),Rect2(11,136,380,265))
	elif who=="hen":
		heading="P L A T Ó N Ů V    K U R N Í K"
		role="Ornithus"
		var portrait=preload("res://rpg/portrait.gd").new()
		art.add_child(portrait)
		portrait.setup(app.rpg)
	elif who=="knowledge":
		heading="S V Ě T    Z A    Z Á V O J E M       /       VI"
		role="Plameny a pera"
		var emblem=preload("res://veil/seal.gd").new()
		emblem.flames=app.byti.s.count()
		emblem.feathers=app.journey.feathers.size()
		art.add_child(emblem)
		emblem.position=Vector2(40,143)
		emblem.size=Vector2(320,320)
	elif who=="book":
		heading="Z Á P I S N Í K    /    Č E S K Ý   R Á J"
		role="Krajina vzpomínek"
	elif who=="spirit":
		heading="D U Š E    /    V Z P O M Í N K A"
		role=title.get_slice(" • ",0)
		var seal=preload("res://echo/trim.gd").new()
		art.add_child(seal)
		seal.position=Vector2(15,236)
	var fade=GradientTexture2D.new()
	fade.gradient=Gradient.new()
	fade.gradient.colors=PackedColorArray([Color("080c1800"),Color("080c18fc")])
	fade.fill_from=Vector2(.5,.70)
	fade.fill_to=Vector2(.5,.96)
	var band=picture(art,fade,Rect2(0,0,400,630))
	band.stretch_mode=TextureRect.STRETCH_SCALE
	var caption=label(art,"" if who=="bag" else role,25,tint,true)
	caption.position=Vector2(12,546)
	caption.size=Vector2(376,52)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if who=="bag":bag_art=art
	var top=label(frame,heading,13,tint)
	top.position=Vector2(446,39)
	var title_line=label(frame,title,32 if title.length()<37 else 25,cream,true)
	title_line.position=Vector2(445,68)
	var rule=ColorRect.new()
	frame.add_child(rule)
	rule.color=Color(tint,.55)
	rule.position=Vector2(446,125)
	rule.size=Vector2(698,1)
	var scroll=ScrollContainer.new()
	frame.add_child(scroll)
	scroll.position=Vector2(446,149)
	scroll.size=Vector2(705,426)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	card=VBoxContainer.new()
	card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	card.add_theme_constant_override("separation",9)
	scroll.add_child(card)
	var bottom=label(frame,"Kolečko   ·   posun                                           Esc   ·   zavřít",14,Color("9caabf"))
	bottom.position=Vector2(446,589)
	var border=preload("res://pilgrimage/border.gd").new()
	border.tone=tint
	frame.add_child(border)
	border.size=frame.size
	frame.modulate.a=.3
	frame.create_tween().tween_property(frame,"modulate:a",1.,.14)

func body_text(block,text,color=Color("eae5da"),font_size=21):
	var l=label(block,text,font_size,color,true)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing",4)
	return l

func controls():
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	panel("controls","Ovládání",1190,592)
	for pair in [
		["C E S T A","WASD   chůze     /     Shift   běh     /     F   skok, podrž pro přelet"],
		["Rozhlédnutí","Q, →   otočit     /     táhnout kolečkem   kamera     /     kolečko   zoom     /     Z   srovnat"],
		["Příběh","E   jednat a potvrdit    /    W, S   odpovědi    /    J   deník    /    T   cíl a kompas, kompas, vypnout"],
		["Vnímání",app.veil.binding()+"   zrak po prvním plameni     /     N   naslouchat     /     Page Down   meditace"],
		["Patrik","C   zakokrhat     /     X   hrabat     /     E   klovnout u předmětu     /     Shift + E   další akce"],
		["Výbava","I   brašna     /     F2   deník     /     Tab   cíl v atlasu     /     F5   uložit     /     F4   píseň"],
		["Mapa","M   atlas     /     v atlasu táhnout myší, kolečko mění měřítko     /     Shift + N   minimapa obcí"],
		["Přechody","E nebo M u kamene   cestovat pěšky mezi kameny     /     V   následovat stezku k hradu"],
		["S P Ř E Ž E N Í","K   přivolat a nasednout, v klidu sesednout     /     G   vůz v obci"],
		["Jízda","W, S   vpřed a vzad     /     A, D   řídit     /     mezerník   brzda     /     U   světla     /     O   signál     /     X   srovnat"],
		["O B C E","E   oslovit či zaklepat     /     Shift + F   volná kamera     /     R, C   výška     /     V   pohled"],
		["Prostředí","Shift + J   období     /     Shift + K   počasí     /     P   automatika     /     L   čas     /     B   zvuk"],
		["Vývoj","1 až 5   vrstvy     /     F6, F7   grafika     /     F8 nebo Ctrl + Shift + I   editor"],
		["T R O S K Y","R   odpočinek u ohně     /     L   atmosféra     /     Esc   nabídka či zpět     /     H   ovládání"]]:
		var line=HBoxContainer.new()
		card.add_child(line)
		label(line,pair[0],16,gold).custom_minimum_size.x=168
		var text=label(line,pair[1],16,cream)
		text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	btn(card,"Zpět",back).grab_focus()

func veil_settings(detail=false):
	panel("veil_settings","Svět za závojem    /    "+("Krajina" if detail else "Vnímání"),792,566)
	var o=app.options
	if detail:
		for pair in [["Kvalita vegetace","leaf_quality"],["Pískovec","stone"],["Kvalita vody","water"],["Dosah stínů","shade"],["Život v okolí","fauna"]]:
			var key=pair[1]
			options(pair[0],["Vypnuto" if key=="fauna" else "Nízká","Střední","Vysoká","Ultra"],o[key],func(i):o[key]=i)
		options("Počasí",app.weather.LABELS,o.weather,func(i):o.weather=i)
		for pair in [["Hustota trávy","grass"],["Hustota mlhy","mist"]]:veil_slider(pair[0],pair[1],1.65)
		label(card,"Stíny, mlhu a záři zapneš v hlavní nabídce nastavení.",16,silver)
	else:
		options("Duchovní zrak",["Mezerník","Y","Zpětné lomítko"],o.sight_key,func(i):o.sight_key=i)
		options("Režim",["Podržet","Přepínat"],int(o.toggle_sight),func(i):o.toggle_sight=i==1)
		options("Čas v krajině",["Přirozený","Zpomalit na 75 %"],int(o.slow),func(i):o.slow=i==1)
		options("Jemnost obrysů",["Bez obrysů","Střední","Vysoká","Ultra"],o.sight_quality,func(i):o.sight_quality=i)
		options("Optické zvukové nápovědy",["Vypnout","Zapnout"],int(o.sound_cues),func(i):o.sound_cues=i==1)
		veil_slider("Hlasitost duchovních zvuků","spirit_audio",1.)
		veil_slider("Intenzita světla","magic",1.5)
		veil_slider("Výška skoku v metrech","jump_height",.85,.45,.01)
		label(card,"Omezení pohybu efektů najdeš také v deníku.",16,silver)
	btn(card,"Schopnosti a zvuk" if detail else "Podrobnosti krajiny",veil_settings.bind(not detail))
	btn(card,"Použít a vrátit se",func():app.apply();settings())

func veil_slider(text,key,maximum,minimum=0.,step=.05):
	var line=row(text)
	var bar=HSlider.new()
	line.add_child(bar)
	bar.custom_minimum_size.x=238
	bar.min_value=minimum
	bar.max_value=maximum
	bar.step=step
	bar.value=app.options[key]
	var value=label(line,"%.2f"%bar.value,17,gold)
	bar.value_changed.connect(func(v):app.options[key]=v;value.text="%.2f"%v)
