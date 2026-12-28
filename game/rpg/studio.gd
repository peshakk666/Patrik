extends Window
const STYLES=["Neutrální","Poetický","Filozofický","Agresivní","Smutný","Veselý","Ironický","Sarkastický","Tajemný","Vznešený","Vyděšený","Rozrušený","Melancholický","Šeptající"]
const PRESETS={"Mladý muž":[1.02,1.04],"Starší muž":[.92,.91],"Mladá žena":[1.07,1.02],"Starší žena":[.98,.93],"Vznešený filozof":[.97,.84],"Tajemný vypravěč":[.92,.9],"Hluboký dramatický":[.87,.88],"Komediální":[1.08,1.14],"Přízračný":[.95,.78]}
var v
var roles=OptionButton.new()
var rows=ItemList.new()
var text=TextEdit.new()
var preset=OptionButton.new()
var policy=OptionButton.new()
var style=OptionButton.new()
var note=Label.new()
var title_line=Label.new()
var pitch=SpinBox.new()
var rate=SpinBox.new()
var gain=SpinBox.new()
var filter=LineEdit.new()
var dialog=FileDialog.new()
var request=HTTPRequest.new()
var ids=[]
var current=""
var jobs=[]
var path_id=""
var generated=""
var auto_mode=false
var profile_id=""
var model=LineEdit.new()
var status_button
var backup=""
func stack(p,h=false):
	var b=HBoxContainer.new() if h else VBoxContainer.new()
	p.add_child(b)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_constant_override("separation",8)
	return b
func label(p,s):
	var l=Label.new()
	l.text=s
	p.add_child(l)
	return l
func btn(p,s,callback):
	var b=Button.new()
	p.add_child(b)
	b.text=s
	b.pressed.connect(callback)
	return b
func spinner(p,k,s,lo,hi,val):
	label(p,k)
	p.add_child(s)
	s.min_value=lo
	s.max_value=hi
	s.step=.01
	s.value=val
func init(voice):
	v=voice
	visible=false
	title="Patrik    /    Režie dialogů a hlasů"
	size=Vector2i(1050,632)
	transient=true
	exclusive=true
	close_requested.connect(close)
	var panel=PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel",v.app.ui.plate("101728",true))
	var all=stack(panel,true)
	var col=stack(all)
	col.custom_minimum_size.x=331
	col.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	col.add_child(roles)
	var names=[]
	for info in v.lines.values():
		if info.name not in names:names.append(info.name)
	names.sort()
	for s in names:roles.add_item(s)
	roles.select(0)
	roles.item_selected.connect(func(_i):fill())
	col.add_child(filter)
	filter.placeholder_text="Hledat ID nebo text v roli"
	filter.text_changed.connect(func(_t):fill())
	col.add_child(rows)
	rows.size_flags_vertical=Control.SIZE_EXPAND_FILL
	rows.item_selected.connect(select)
	btn(col,"Importovat více nahrávek podle ID",browse.bind(true))
	btn(col,"Otevřít složku pro nahrávky",func():OS.shell_open(ProjectSettings.globalize_path(v.ROOT)))
	var form=stack(all)
	form.add_child(title_line)
	title_line.add_theme_color_override("font_color",Color("edbf79"))
	form.add_child(text)
	text.custom_minimum_size.y=120
	text.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	var line=stack(form,true)
	label(line,"Hudba")
	line.add_child(policy)
	for s in ["Podle nastavení"]+v.POLICY:policy.add_item(s)
	line.add_child(style)
	for s in STYLES:style.add_item(s)
	label(form,"HLAS POSTAVY     /     přehrávání nahrávek")
	line=stack(form,true)
	line.add_child(preset)
	for s in PRESETS:preset.add_item(s)
	preset.item_selected.connect(func(i):
		var spec=PRESETS.values()[i]
		pitch.value=spec[0]
		rate.value=spec[1])
	spinner(line,"Výška ×",pitch,.72,1.4,1.)
	spinner(line,"dB",gain,-30.,6.,0.)
	line=stack(form,true)
	btn(line,"Uložit text a profil",store)
	btn(line,"Přiřadit soubor…",browse.bind(false))
	btn(line,"Poslech",func():note.text="Chybí nahrávka." if current=="" or not v.audition(current) else "Přehrávám "+current)
	btn(line,"Stop",v.stop)
	label(form,"LOKÁLNÍ SYNTÉZA     /     vyžaduje spuštěný hlasový server")
	line=stack(form,true)
	line.add_child(model)
	model.custom_minimum_size.x=280
	model.placeholder_text="Model na serveru (default)"
	spinner(line,"Tempo syntézy ×",rate,.65,1.4,1.)
	line=stack(form,true)
	btn(line,"Poslech",func():
		if not v.audition(current,v.ROOT+current+".zkouska.wav"):note.text="Chybí zkouška.")
	btn(line,"Vytvořit zkoušku",generate.bind(false))
	btn(line,"Chybějící v roli",generate.bind(true))
	btn(line,"Schválit zkoušku",approve)
	btn(line,"Zastavit dávku",cancel)
	form.add_child(note)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size=Vector2(563,78)
	note.add_theme_color_override("font_color",Color("96e8d0"))
	btn(form,"Zavřít",close)
	add_child(dialog)
	dialog.access=FileDialog.ACCESS_FILESYSTEM
	dialog.filters=PackedStringArray(["*.wav,*.mp3,*.ogg ; Nahrávky"])
	dialog.title="Vyber nahrávky"
	dialog.files_selected.connect(batch)
	dialog.file_selected.connect(func(path):batch(PackedStringArray([path])))
	add_child(request)
	request.timeout=60
	request.body_size_limit=16777216
	request.request_completed.connect(receive)
func open():
	v.scan()
	filter.text=""
	fill()
	popup_centered()
func close():
	cancel()
	v.stop()
	hide()
func fill():
	rows.clear()
	ids.clear()
	current=""
	var actor=roles.get_item_text(roles.selected)
	for id in v.lines:
		if v.lines[id].name!=actor:continue
		if filter.text!="" and not (id+" "+v.show_text(id)).to_lower().contains(filter.text.to_lower()):continue
		rows.add_item(("✓  " if id in v.listed else "–   ")+id)
		ids.append(id)
	if ids:
		rows.select(0)
		select(0)
	else:text.text="";title_line.text="Nic nenalezeno"
	note.text="Nahrávky   %d / %d     ·     Chybí %d\nVýška mění také rychlost přehrávání. Styl je režijní poznámka. Tempo syntézy vyžaduje podporu modelu."%[v.listed.size(),v.lines.size(),v.lines.size()-v.listed.size()]
func select(i):
	current=ids[i]
	var info=v.lines[current]
	title_line.text=current+"   ·   "+info.emotion
	text.text=v.show_text(current)
	text.editable=info.get("kind","") not in ["výrok","esej"]
	if not text.editable:title_line.text+="    ·    ELOHIM, s. "+str(int(info.page))
	profile_id=info.actor
	var prof=v.profiles.get(profile_id,{})
	pitch.value=prof.get("pitch",1.)
	rate.value=prof.get("rate",1.)
	gain.value=prof.get("gain",0.)
	model.text=prof.get("model","default")
	preset.select(int(prof.get("preset",0)))
	var edit=v.edits.get(current,{})
	policy.select(int(edit.get("policy",-1))+1)
	style.select(int(edit.get("delivery",0)))
func store():
	if current=="" or text.text.strip_edges()=="":return
	v.edits[current]={"text":text.text,"policy":policy.selected-1,"delivery":style.selected,"style":STYLES[style.selected]}
	v.index[text.text]=current
	v.profiles[profile_id]={"pitch":pitch.value,"gain":gain.value,"preset":preset.selected,"rate":rate.value,"model":model.text}
	note.text="Uloženo." if v.save() else "Zápis se nezdařil."
func browse(auto_assign):
	if current=="" and not auto_assign:return
	auto_mode=auto_assign
	path_id=current
	dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILES if auto_assign else FileDialog.FILE_MODE_OPEN_FILE
	dialog.popup_centered_ratio(.83)
func batch(paths):
	var used={}
	var bad=[]
	var total=0
	for path in paths:
		var id=path.get_file().get_basename() if auto_mode else path_id
		if id not in v.lines:bad.append("Neznámé ID "+id)
		elif used.has(id) or (auto_mode and v.listed.has(id)):bad.append("Duplicita "+id)
		elif v.install(path,id):used[id]=true;total+=1
		else:bad.append("Nelze číst "+id)
	var old=current
	fill()
	if old in ids:rows.select(ids.find(old));select(ids.find(old))
	var report="Přiřazeno %d. Chybí %d. Odmítnuto %d. "%[total,v.lines.size()-v.listed.size(),bad.size()]+" • ".join(bad)
	note.text=report.left(190)
	var log=FileAccess.open(v.ROOT+"import.txt",FileAccess.WRITE)
	if log:log.store_string(report)
func cancel():
	request.cancel_request()
	jobs.clear()
func generate(many):
	if current=="" or jobs:return
	store()
	generated=""
	for id in ids:
		if (many and not v.listed.has(id)) or (not many and id==current):jobs.append(id)
	next_job()
func next_job():
	if jobs.is_empty():return
	var id=jobs.front()
	var profile=v.profiles.get(v.lines[id].actor,{})
	var body={"text":v.show_text(id),"model":profile.get("model","default"),"speed":profile.get("rate",1.),"style":v.edits.get(id,{}).get("style",v.lines[id].style)}
	note.text="Připravuji "+id+"   ·   zbývá "+str(jobs.size())
	var error=request.request("http://127.0.0.1:18761/tts",PackedStringArray(["Content-Type: application/json"]),HTTPClient.METHOD_POST,JSON.stringify(body))
	if error!=OK:cancel();note.text="Lokální hlasový server není dostupný."
func receive(result,code,_headers,body):
	if jobs.is_empty():return
	var id=jobs.pop_front()
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or body.slice(0,4).get_string_from_ascii()!="RIFF":
		cancel()
		note.text="Syntéza není dostupná. Spusť hlasový server podle příručky a zkontroluj název modelu."
		return
	var path=v.ROOT+id+".zkouska.wav"
	var file=FileAccess.open(path,FileAccess.WRITE)
	if not file:cancel();return
	file.store_buffer(body)
	file.close()
	generated=id
	if jobs:next_job()
	else:
		note.text="Zkoušky čekají ve složce. Vyber repliku a schval ji. Původní zvuk zůstává do schválení."
		v.audition(id,path)
func approve():
	if current=="":return
	var path=v.ROOT+current+".zkouska.wav"
	if not FileAccess.file_exists(path):note.text="Tato replika zatím nemá zkoušku.";return
	path_id=current
	auto_mode=false
	batch([path])
