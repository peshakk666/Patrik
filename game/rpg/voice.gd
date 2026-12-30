extends Node
const ROOT="user://dabing/"
const POLICY=["Automaticky ztišit","Pozastavit","Bez změny"]
const DEFAULT={"master":1.,"music":.72,"voice":1.,"effects":.87,"ambience":.73,"ui_volume":.54,"duck":.15,"policy":0}
var lines=JSON.parse_string(FileAccess.get_file_as_string("res://rpg/lines.json"))
var profiles={}
var index={}
var edits={}
var app
var speaker=AudioStreamPlayer.new()
var click=AudioStreamPlayer.new()
var waiting=[]
var listed={}
var duck=1.
var held=false
var paused=false
var preview=false
var policy=-1
var timer=0.
var lead=""
var last=""
var studio
func setup(w):
	app=w
	add_child(speaker)
	add_child(click)
	click.stream=preload("res://wild/string1.wav")
	click.pitch_scale=1.86
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	if FileAccess.file_exists(ROOT+"studio.json"):
		var doc=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"studio.json"))
		if doc is Dictionary:
			edits=doc.get("edits",{})
			profiles=doc.get("profiles",{})
	for id in lines:
		var s=lines[id].text
		if not index.has(s):index[s]=id
		if id in edits:index[show_text(id)]=id
	studio=preload("res://rpg/studio.gd").new()
	add_child(studio)
	studio.init(self)
	for key in ["Hlas","Rozhraní","Vůz"]:
		if AudioServer.get_bus_index(key)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,key)
	speaker.bus="Hlas"
	click.bus="Rozhraní"
	scan()
	update()
func update():
	for k in {"Master":"master","Hlas":"voice","Rozhraní":"ui_volume","Vůz":"effects"}:
		var key={"Master":"master","Hlas":"voice","Rozhraní":"ui_volume","Vůz":"effects"}[k]
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(k),linear_to_db(maxf(.00001,app.options[key])))
	click.volume_db=-17.
	if app.in_village():app.village.weather.elohim_mix=app.options.ambience
func save():
	var file=FileAccess.open(ROOT+"studio.json.new",FileAccess.WRITE)
	if not file:return false
	file.store_string(JSON.stringify({"edits":edits,"profiles":profiles},"  "))
	file.close()
	return DirAccess.open(ROOT).rename("studio.json.new","studio.json")==OK
func scan():
	listed.clear()
	var db=preload("res://byti/state.gd").db
	for id in db.audio:
		var path=db.audio[id]
		if ResourceLoader.exists("res://"+path):listed[id]="res://"+path
		if FileAccess.file_exists("user://"+path):listed[id]="user://"+path
	# Studio replacements take precedence over packaged and loose takes.
	for id in lines:
		if not id.begins_with("kraj."):continue
		for prefix in ["res://vo/","user://vo/"]:
			var path=prefix+id+".wav"
			if ResourceLoader.exists(path) or FileAccess.file_exists(path):listed[id]=path
	for file in DirAccess.get_files_at(ROOT):
		var id=file.get_basename()
		if lines.has(id) and file.get_extension().to_lower() in ["mp3","ogg","wav"]:listed[id]=ROOT+file
func read_clip(path):
	if path.begins_with("res://") and ResourceLoader.exists(path):return load(path)
	if not FileAccess.file_exists(path):return
	match path.get_extension().to_lower():
		"wav":return AudioStreamWAV.load_from_file(path)
		"mp3":return AudioStreamMP3.load_from_file(path)
		"ogg":return AudioStreamOggVorbis.load_from_file(path)
func install(path,id):
	if not lines.has(id):return false
	var track=read_clip(path)
	if not track or track.get_length()<=0:return false
	var ext=path.get_extension().to_lower()
	var dest=ROOT+id+"."+ext
	if path==dest:return true
	var dir=DirAccess.open(ROOT)
	if dir.copy(path,dest+".part")!=OK:return false
	if listed.has(id) and listed[id].begins_with(ROOT) and dir.copy(listed[id],listed[id]+".bak")!=OK:return false
	if dir.rename(dest+".part",dest)!=OK:return false
	if listed.has(id) and listed[id].begins_with(ROOT) and listed[id]!=dest:dir.remove(listed[id])
	listed[id]=dest
	return true

func show_text(id):
	if not lines.has(id):return ""
	if lines[id].get("kind","") in ["výrok","esej"]:return lines[id].text
	return edits.get(id,{}).get("text",lines[id].text)
func configure(id,stream):
	var opt=profiles.get(lines[id].actor,{}) if id in lines else {}
	speaker.stream=stream
	speaker.pitch_scale=opt.get("pitch",1.)
	speaker.volume_db=opt.get("gain",0.)
	speaker.play()
	last=id
func audition(id,path=""):
	stop()
	var clip=read_clip(listed.get(id,"") if path=="" else path)
	if not clip:return false
	preview=true
	held=true
	policy=-1
	timer=.2
	waiting=[[id,clip]]
	return true
func reply(text):
	return show_text(index[text]) if text in index else text
func response(text):
	lead=index.get(text,"")
func enqueue(id,external=""):
	if app.options.voice<=0. or (external=="" and not listed.has(id)):return
	var clip=read_clip(external if external!="" else listed[id])
	if not clip:return
	held=true
	if edits.get(id,{}).get("policy",-1)>=0:policy=int(edits[id].policy)
	waiting.append([id,clip])
func subtitle(text,external="",explicit=""):
	speaker.stop()
	preview=false
	waiting.clear()
	if lead!="":enqueue(lead)
	lead=""
	var out=text
	if explicit in lines:
		enqueue(explicit,external)
		out=show_text(explicit)
	elif text in index:
		var id=index[text]
		enqueue(id,external)
		out=show_text(id)
	else:
		if external!="":enqueue("",external)
		for s in text.split("\n",false):
			if s in index:
				if external=="":enqueue(index[s])
				out=out.replace(s,show_text(index[s]))
	if held:timer=.24 if duck>.35 else .035
	return out
func stop():
	held=false
	preview=false
	policy=-1
	waiting.clear()
	speaker.stop()
	lead=""
	if paused:
		paused=false
		app.music.stream_paused=not app.music.active
func _process(dt):
	if app==null:return
	var npc=app.in_village() and app.village.residents.menu.panel.visible
	if held and ((preview and waiting.is_empty() and not speaker.playing) or (not preview and not npc and app.ui.section not in ["chapter","dialog"])):stop()
	var mode=int(app.options.policy) if policy<0 else policy
	var goal=1.
	if held and mode!=2:goal=0. if mode==1 else app.options.duck
	duck=move_toward(duck,goal,dt*(6.7 if duck>goal else 1.77))
	if mode==1 and held and duck==0 and app.music.active:
		paused=true
		app.music.stream_paused=true
	elif paused:
		paused=false
		app.music.stream_paused=not app.music.active
	timer-=dt
	if timer<=0 and waiting and not speaker.playing:
		var next=waiting.pop_front()
		configure(next[0],next[1])

func persist():
	update()
	var out=FileAccess.open("user://ether.json",FileAccess.WRITE)
	if out:out.store_string(JSON.stringify(app.options))
func policy_change(i):
	app.options.policy=i
	persist()
func slider(v,caption,key):
	var line=v.row(caption)
	var s=HSlider.new()
	s.max_value=100
	s.step=1
	s.value=roundi(app.options[key]*100)
	s.custom_minimum_size.x=289
	line.add_child(s)
	var percent=v.label(line,"%d %%"%int(s.value),16,v.gold)
	s.value_changed.connect(func(x):
		percent.text="%d %%"%int(x)
		app.options[key]=x*.01
		persist())
func reset_mix():
	app.options.merge(DEFAULT,true)
	persist()
	menu()
func menu():
	var v=app.ui
	v.panel("sound","Zvuk",742,565)
	for pair in [["Celková hlasitost","master"],["Hudba","music"],["Dabing","voice"],["Efekty","effects"],["Prostředí","ambience"],["Rozhraní","ui_volume"]]:
		slider(v,pair[0],pair[1])
	v.options("Hudba při dabingu",POLICY,int(app.options.policy),policy_change)
	slider(v,"Zbývající podíl hudby","duck")
	v.btn(v.card,"Obnovit výchozí mix",reset_mix)
	v.btn(v.card,"Zpět do nastavení",v.settings)
