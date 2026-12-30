extends RefCounted

# The third column is the VI layout. Gameplay reads actions, not raw keyboard state.
const TABLE={
	"up":["Vpřed",KEY_W,KEY_W],"left":["Vlevo",KEY_A,KEY_A],"down":["Vzad",KEY_S,KEY_S],"right":["Vpravo",KEY_D,KEY_D],
	"run":["Běh",KEY_SHIFT,KEY_SHIFT],"jump":["Skok a přelet",KEY_SPACE,KEY_F],"use":["Oslovit nebo použít",KEY_E,KEY_E],
	"cycle":["Další cíl v dosahu",KEY_N,KEY_COMMA],"vision":["Duchovní zrak",KEY_Q,KEY_SPACE],"crow":["Zakokrhat",KEY_F,KEY_C],
	"dig":["Hrabat",KEY_X,KEY_X],"listen":["Naslouchat",KEY_C,KEY_N],"sit":["Meditace",KEY_R,KEY_PAGEDOWN],
	"fox":["Spřežení",KEY_V,KEY_K],"book":["Hlavní nabídka hráče",KEY_TAB,KEY_SEMICOLON],
	"quests":["Úkoly",KEY_J,KEY_J],"map":["Mapa",KEY_M,KEY_M],"bag":["Inventář",KEY_I,KEY_I],
	"skills":["Schopnosti",KEY_K,KEY_F3],"compass":["Navigace",KEY_T,KEY_T],"help":["Ovládání",KEY_H,KEY_H],
	"back":["Zpět a pauza",KEY_ESCAPE,KEY_ESCAPE],"save":["Uložit cestu",KEY_F5,KEY_F5],
	"spin_l":["Kamera doleva",KEY_LEFT,KEY_Q],"spin_r":["Kamera doprava",KEY_RIGHT,KEY_RIGHT],
	"reset":["Obnovit pohled",KEY_Z,KEY_Z],"trail":["Následovat světlo",KEY_G,KEY_V],
	"goal":["Cíl na mapě",KEY_BACKSLASH,KEY_TAB],"rest":["Odpočinek u ohně",KEY_PAGEDOWN,KEY_R],
	"near":["Přiblížit",KEY_PAGEUP,KEY_EQUAL],"far":["Oddálit",KEY_END,KEY_MINUS],
	"song":["Pauza písně",KEY_F4,KEY_F4],"sky":["Nálada oblohy a čas",KEY_L,KEY_L],
	"brake":["Brzda v sedle",KEY_SPACE,KEY_SPACE]}
const LEGACY={KEY_W:"up",KEY_S:"down",KEY_A:"left",KEY_D:"right",KEY_Q:"spin_l",KEY_RIGHT:"spin_r",KEY_SHIFT:"run",KEY_SPACE:"brake"}
const PATH="user://ovladani-vii.json"
var w
var bindings={}
var legacy=false
var sensitivity=1.
var invert=false
var toggle_run=false
var running=false
func setup(app):
	w=app
	layout(false)
	if FileAccess.file_exists(PATH):
		var data=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if data is Dictionary:
			layout(data.get("legacy")==true)
			var rows=data.get("bindings")
			if rows is Dictionary:
				for id in TABLE:
					var v=rows.get(id)
					if v is Array and v.size()==2 and v[0] is float and v[1] is float and v[0]>0:bindings[id]=[int(v[0]),int(v[1])]
			invert=data.get("invert")==true
			toggle_run=data.get("run")==true
			if data.get("speed") is float:sensitivity=clampf(data.speed,.25,3.)
			register()
func layout(old):
	legacy=old
	running=false
	for id in TABLE:bindings[id]=[TABLE[id][2 if old else 1],0]
	register()
func register():
	for id in TABLE:
		var action="p7_"+id
		if InputMap.has_action(action):InputMap.action_erase_events(action)
		else:InputMap.add_action(action)
		for code in bindings[id]:
			if code:
				var e=InputEventKey.new()
				e.keycode=code
				InputMap.action_add_event(action,e)
func save():
	var out=FileAccess.open(PATH,FileAccess.WRITE)
	if not out:return false
	out.store_string(JSON.stringify({"legacy":legacy,"bindings":bindings,"speed":sensitivity,"invert":invert,"run":toggle_run}))
	return true
func key(id,slot=0):
	var code=bindings[id][slot]
	return {KEY_SPACE:"Mezerník",KEY_SHIFT:"Shift",KEY_LEFT:"←",KEY_RIGHT:"→",KEY_PAGEUP:"Page Up",KEY_PAGEDOWN:"Page Down",KEY_ESCAPE:"Esc",0:"—"}.get(code,OS.get_keycode_string(code))
func collision(id,other):
	if "brake" in [id,other]:return (other if id=="brake" else id) not in ["jump","vision","crow","listen","sit","run","use","cycle"]
	return true
func assign(id,n,code):
	if code==KEY_ESCAPE and id!="back":return "Esc zůstává bezpečným návratem."
	if code in [KEY_F8,KEY_F6,KEY_F7,KEY_F2,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_CTRL,KEY_ALT,KEY_P,KEY_B,KEY_U,KEY_O,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:return "Tato klávesa patří rozhraní nebo nástrojům."
	if not code and n==0:return "Hlavní klávesu je nutné zachovat."
	if code:
		for other in bindings:
			if code in bindings[other] and collision(id,other) and (other!=id or bindings[id][n]!=code):return "Obsazeno    ·    "+TABLE[other][0]
	bindings[id][n]=code
	register()
	return "" if save() else "Nastavení se nepodařilo uložit."
func match_key(e):
	var k=e.keycode if e.keycode else e.physical_keycode
	for id in TABLE:
		if id=="brake" and not w.wild.riding():continue
		if w.wild.riding() and id!="brake" and not collision(id,"brake"):continue
		if InputMap.event_is_action(e,"p7_"+id) or (k and k in bindings[id]):return id
	return ""
func down(id):
	if id=="run" and toggle_run:return running
	return Input.is_action_pressed("p7_"+id)
func held(code):
	if LEGACY.has(code):return down(LEGACY[code])
	return Input.is_physical_key_pressed(code)
func delta(v):
	return v*.004*sensitivity*(-1. if invert else 1.)
func release_key(e):
	# A held action can outlive a modifier, a modal window or a mount change.
	var code=e.keycode if e.keycode else e.physical_keycode
	if not code:return
	if code in bindings.jump:w.veil.held=false
	if code in bindings.listen:w.veil.listening=false
	if code in bindings.vision and not w.options.toggle_sight:w.veil.vision_requested=false

func dispatch(e):
	if w.editing or w.loading or w.byti.blocked() or (w.music.picker and w.music.picker.visible):return false
	if w.book.capture!="" and e is InputEventKey:
		if e.pressed and not e.echo:w.book.capture_key(e.keycode)
		return true
	var play=w.ui.section=="play" and not w.title
	if play and e is InputEventMouse:
		if e is InputEventMouseButton and e.pressed:
			if e.button_index==MOUSE_BUTTON_MIDDLE and not legacy:w.reset_view();return true
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				w.zoom_step(e.button_index==MOUSE_BUTTON_WHEEL_UP)
				return true
		if e is InputEventMouseMotion and e.button_mask & (MOUSE_BUTTON_MASK_MIDDLE if legacy else MOUSE_BUTTON_MASK_RIGHT):
			w.turn_view(delta(e.relative))
			return true
	if not e is InputEventKey or not e.pressed or e.ctrl_pressed:return false
	var k=e.keycode if e.keycode else e.physical_keycode
	if (e.alt_pressed or (legacy and e.shift_pressed)) and w.in_village() and k in [KEY_F,KEY_N,KEY_J,KEY_K,KEY_G,KEY_V] and play:
		if k==KEY_K:
			if e.pressed and not e.echo:w.village.weather.next_weather()
			return true
		return false
	if e.alt_pressed and e.pressed:return false
	var id=match_key(e)
	if e.echo:return id!="" and (play or w.book.active>=0)
	if k==KEY_ESCAPE:id="back"
	if id=="song":w.music.toggle();return true
	if w.book.active>=0:return w.book.handle(id,k)
	if not play:
		if id=="help" and w.ui.section=="codex":w.book.back();return true
		if id=="back":w.back_screen();return true
		if w.ui.section=="chapter":
			if id in ["use","up","down"] or k in [KEY_UP,KEY_DOWN]:
				return w.byti.key_input(translated(e,{"use":KEY_E,"up":KEY_W,"down":KEY_S}.get(id,k)))
			if w.rpg.inventory_open and id=="bag":w.rpg.inventory();return true
			return k in [KEY_E,KEY_W,KEY_S,KEY_I,KEY_J]
		return false
	if k==KEY_F2:id="quests"
	if id in w.book.KEYS or id=="book":
		w.book.open(0 if id=="book" else w.book.KEYS.find(id))
		return true
	if id=="help":
		if w.in_village():w.village.process_mode=Node.PROCESS_MODE_DISABLED
		w.ui.controls()
		return true
	if id=="back":
		if w.veil.meditation>0.:w.veil.meditation=0.
		else:w.back_screen()
		return true
	if id=="save":w.manual_save();return true
	if id=="compass":return w.byti.key_input(translated(e,KEY_T))
	if id=="fox":
		if not w.rpg.inside() and not (legacy and e.shift_pressed) and not w.veil.flying:w.wild.call_team()
		return true
	if id=="reset":w.reset_view();return true
	if id in ["near","far"]:w.zoom_step(id=="near");return true
	if id=="goal":w.book.map_goal();return true
	if w.wild.riding():
		if k in [KEY_U,KEY_O]:return w.wild.consume(k)
		if id=="dig":return w.wild.consume(KEY_X)
		return k!=KEY_F8
	if id=="run":
		if toggle_run:running=not running
		return true
	if id=="cycle":w.byti.cycle_target();return true
	if id=="use":w.byti.interact(e.shift_pressed);return true
	if id=="rest" or (id=="sit" and not legacy and not w.byti.s.has("f5") and not w.in_village() and not w.rpg.inside() and w.meditation_close()):
		if not w.in_village() and not w.rpg.inside() and w.meditation_close():w.meditate()
		else:w.veil.key(translated(e,KEY_PAGEDOWN))
		return true
	if id=="trail":
		if not w.in_village() and not w.rpg.inside():w.travel=not w.travel
		return true
	if id=="sky":
		if w.in_village():w.village.weather.skip_time()
		else:
			w.options.atmosphere=(int(w.options.atmosphere)+1)%7
			w.weather.forecast=0
			w.weather.delay=120.
			w.options.weather=0
			w.env.apply(w.options)
		return true
	if id in ["up","down","left","right"]:w.veil.meditation=0.;return true
	var codes={"vision":KEY_SPACE,"jump":KEY_F,"crow":KEY_C,"dig":KEY_X,"listen":KEY_N,"sit":KEY_PAGEDOWN}
	if id in codes:w.veil.key(translated(e,codes[id]));return true
	return id!="" or k in [KEY_G,KEY_V,KEY_M,KEY_J,KEY_F,KEY_N,KEY_X,KEY_T,KEY_Z,KEY_H,KEY_L]
func translated(e,code):
	var f=e.duplicate()
	f.keycode=code
	f.physical_keycode=code
	f.shift_pressed=false
	return f
