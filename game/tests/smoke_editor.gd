extends SceneTree
# Use a fresh XDG_DATA_HOME / isolated project user directory for this test.
var failures:=0
var checks:=0
var w
var e
var s
func expect(ok:bool,what:String):
	checks+=1
	if not ok:failures+=1;printerr("FAIL: ",what)
func push_button(parent,text:String)->bool:
	for b in parent.find_children("*","Button",true,false):
		if b.text==text:b.pressed.emit();return true
	return false
func press_f8():
	var ev:=InputEventKey.new();ev.keycode=KEY_F8;ev.pressed=true
	Input.parse_input_event(ev);await process_frame;await process_frame
func _initialize():run.call_deferred()
func run():
	w=load("res://world.tscn").instantiate();root.add_child(w)
	for i in 6:await physics_frame
	s=w.residents;e=s.editor
	if not OS.get_cmdline_user_args().has("--npc-editor"):
		expect(e==null,"normal gameplay starts without an editor")
		await press_f8();e=s.editor;expect(e!=null and e.panel.visible,"F8 without launcher flag")
		await press_f8();expect(not e.panel.visible,"F8 returns to play")
		s.editor_entry.launch.pressed.emit();expect(e.panel.visible,"visible developer button")
		e.close()
		var alternate:=InputEventKey.new();alternate.physical_keycode=KEY_I;alternate.pressed=true;alternate.shift_pressed=true;alternate.ctrl_pressed=true
		Input.parse_input_event(alternate);await process_frame;await process_frame
		expect(e.panel.visible,"embedded-game alternate shortcut");done();return
	expect(e!=null,"developer switch")
	await press_f8();expect(e.panel.visible,"F8 opens")
	expect(e.roster.item_count==s.people.size(),"unfiltered roster")
	e.search.text="xyz-nikdo";e.search.text_changed.emit(e.search.text);expect(e.roster.item_count==0,"search excludes non-matches")
	e.search.text="";e.search.text_changed.emit("");expect(e.roster.item_count==s.people.size(),"clear search")
	s.set_physics_process(false)
	var id:String=e.draft.id;var base:Dictionary=e.draft.duplicate(true)
	var old_count:int=s.people.size()
	for i in e.TABS.size():e.tabs.current_tab=i;await process_frame;expect(e.body.get_child_count()>0,"tab "+str(i))
	e.tabs.current_tab=8
	push_button(e.body,"Sledovat kamerou do dalšího F8");expect(s.following==id and not e.panel.visible,"follow view activated")
	w.move_camera(.1);expect(s.position_at(s.people[id].xy).distance_to(w.camera.position)<20,"camera tracks resident coordinate")
	await press_f8();expect(s.following=="" and e.panel.visible,"return from follow")
	e.tabs.current_tab=0
	var edit:LineEdit=e.body.find_children("*","LineEdit",true,false)[0]
	edit.text="Zkouška";edit.text_changed.emit(edit.text)
	expect(e.draft.first=="Zkouška" and s.people[id].first==base.first,"draft isolated")
	push_button(e.panel,"Vrátit změny");expect(e.draft.first==base.first,"cancel edits")
	e.tabs.current_tab=1;await process_frame
	var drag:=InputEventMouseMotion.new();drag.relative=Vector2(12,0);drag.button_mask=MOUSE_BUTTON_MASK_LEFT
	var old_angle:float=e.portrait.yaw;e.portrait._gui_input(drag);expect(e.portrait.yaw!=old_angle,"portrait rotation")
	var wheel:=InputEventMouseButton.new();wheel.pressed=true;wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	var old_size:float=e.portrait.camera.size;e.portrait._gui_input(wheel);expect(e.portrait.camera.size<old_size,"portrait zoom")
	e.portrait.animation="RUNNING";e.portrait._process(.1);expect(e.portrait.subject.phase>0,"pose animation")
	var old_model=e.portrait.subject;e.random_look();expect(is_instance_valid(e.portrait.subject) and old_model!=e.portrait.subject,"live model rebuilt")
	e.draft.clothing="bunda";e.draft.hairstyle="culík";e.draft.skin="ba8f71";e.draft.outfit="465989"
	e.tabs.current_tab=2;var homes:=[]
	for h in s.doors:
		if s.doors[h].kind in s.Definitions.HOME_TYPES and h!=base.home and s.points[s.target_node(h)].distance_to(s.points[int(s.doors[h].road)])<10 and s.points[s.target_node(h)].distance_to(s.points[int(s.doors[h].road)])>3 and not s.graph.get_id_path(s.target_node(base.home),s.target_node(h)).is_empty():homes.append(h)
	var target:String=homes[0];var ch=e.body.find_children("*","Button",true,false)
	ch[0].pressed.emit();expect(is_instance_valid(e.picker) and e.picker.camera.current,"world picker")
	var mesh=e.picker.roofs[target][0];var tri:PackedVector3Array=mesh.mesh.get_faces()
	var center:Vector3=mesh.to_global((tri[0]+tri[1]+tri[2])/3.0)
	e.picker.update_pick(e.picker.camera.unproject_position(center));expect(e.picker.picked==target,"roof under cursor matches building ID")
	e.picker.finish(target);expect(e.draft.home==target and w.camera.current,"assign home")
	e.tabs.current_tab=3;push_button(e.body,"Upravit rozvrh tohoto dne")
	expect(e.draft.week.has("0"),"editable inherited timetable")
	push_button(e.body,"Přidat aktivitu");var issue:String=s.definitions.validate(e.draft,s.definitions.records)
	expect(issue.contains("překrývají"),"overlap rejected")
	e.draft.week["0"]=[{"start":0,"end":1440,"action":"PHOTO","target":target,"fallback":"READ","chance":100,"jitter":0,"priority":90}]
	e.tabs.current_tab=4;var slider:HSlider=e.body.find_children("*","HSlider",true,false)[0];slider.value=5
	expect(is_equal_approx(e.draft.traits["přátelskost"],.05),"trait slider")
	var other:String=s.people.keys()[1];e.draft.relations[other]="partnerství"
	e.tabs.current_tab=6;e.set_meta("speech_page","Větvený rozhovor");e.render()
	push_button(e.body,"Přidat uzel");var n:Dictionary=e.draft.nodes[0];n.title="Testovací otázka";n.text="Vítejte";push_button(e.body,"Přidat odpověď")
	push_button(e.body,"Přidat uzel")
	var graph:GraphEdit=e.body.find_children("*","GraphEdit",true,false)[0]
	var second:Dictionary=e.draft.nodes[1];second.title="Další otázka"
	graph.connection_request.emit(n.key,0,second.key,0)
	expect(n.answers[0].next==second.key,"graph port edits runtime link")
	await process_frame
	e.tabs.current_tab=7;push_button(e.body,"Přidat úkol");e.draft.tasks[0].target=other;e.draft.tasks[0].name="Návštěva souseda";e.draft.tasks[0].min_affinity=-100
	e.draft.lines.greeting={"text":"Vítejte ve vsi.","audio":""}
	e.save();expect(e.note.text=="Postava uložena.","save via UI: "+e.note.text)
	expect(s.people[id].home==target and s.people[id].outfit=="465989" and s.people[other].relations[id]=="partnerství","world fields and mutual relationship")
	expect(s.schedule(s.people[id],13,1)=="PHOTO","edited schedule in runtime")
	e.draft.week["0"][0].chance=0;expect(s.schedule(e.draft,13,1)=="READ","fallback")
	e.select_id(id);e.new_person(true);var new_id:String=e.draft.id
	e.save();expect(s.people.size()==old_count+1 and s.people.has(new_id),"duplicate with unique ID: "+e.note.text)
	var fpath:String="user://editor-test-export.json"
	expect(s.definitions.write_json(fpath,{"version":1,"npc":e.draft}),"JSON export")
	var data=s.definitions.read_json(fpath);expect(s.definitions.validate(data.npc,s.definitions.records)=="","JSON reimport")
	e.import_file()
	var file_dialog=e.get_child(-1);expect(file_dialog is FileDialog,"import file selector opens")
	file_dialog.file_selected.emit(ProjectSettings.globalize_path(fpath));expect(e.draft.id==new_id,"import via picker")
	var invalid:Dictionary=e.draft.duplicate(true);invalid.tasks[0].location="@-12";invalid.tasks[0].action="visit"
	expect(s.definitions.validate(invalid,s.definitions.records)!="","unreachable quest location")
	invalid=e.draft.duplicate(true);invalid.work="unknown";expect(s.definitions.validate(invalid,s.definitions.records)!="","unknown workplace")
	e.remove_record();var confirmation=e.get_child(-1);expect(confirmation is ConfirmationDialog and s.people.has(new_id),"deletion confirmation")
	confirmation.confirmed.emit();expect(not s.people.has(new_id),"delete")
	expect(s.definitions.restore()=="" and s.people.has(new_id),"restore backup")
	s.wallet=117;s.save_game();s.wallet=0;expect(s.load_game() and s.wallet==117,"runtime save")
	e.select_id(id);e.close()
	var p:Dictionary=s.people[id]
	w.teleport_local(s.points[s.target_node(target)]+Vector2(1.7,0))
	for i in 4:await physics_frame
	for resident in s.people.values():s.remove_actor(resident.id);resident.place="exit"
	var road:int=s.doors[target].road
	p.xy=s.points[road];p.node=road;p.place="";p.state="READ";p.hold=0.;p.goal="READ";p.route=[]
	w.weather.day=2;w.weather.hours=19;s.cooldown.clear()
	var before:Vector2=p.xy;s.knock(target,false)
	expect(p.get("called",false) and not p.route.is_empty() and p.xy==before,"outside resident walks to knock")
	s.materialize(p)
	for i in 1500:
		s._physics_process(1.0/60)
		await physics_frame
		if s.speaker==id:break
	expect(s.speaker==id,"resident reached door and opened dialogue")
	if s.speaker==id:
		expect(push_button(s.menu.box,"Testovací otázka"),"custom dialogue available")
		expect(push_button(s.menu.box,n.answers[0].label) and s.speaker==id,"answer follows authored link")
		expect(push_button(s.menu.box,"Jiné téma"),"return from custom node")
		expect(push_button(s.menu.box,"Návštěva souseda") and s.quests.has(id),"authored quest accepted")
		s.finish()
	# Exercise each authored objective via the production dialogue, targeting and payout paths.
	for kind in s.Definitions.TASKS:
		var resident:Dictionary=s.people[id];var deliver_to:Dictionary=s.people[other]
		var item:="pohlednice";resident.inventory[item]=4;deliver_to.inventory[item]=4
		var reward_before:int=s.wallet
		resident.place="";resident.xy=s.points[s.target_node(target)];s.materialize(resident);s.talk(id)
		var objective:Dictionary={"key":"qa-"+kind,"name":"Zkouška","request":"Úkol","action":kind,"target":other,"item":item,"reward":2,"min_affinity":0,"requires":"","location":target}
		s.menu.take_task(resident,objective);s.finish()
		var accepted:Dictionary=s.quests[id]
		if kind=="visit":
			w.teleport_local(s.points[s.target_node(target)]);s.tick=1.;s._physics_process(.01)
		else:
			var recipient:Dictionary=resident if kind=="return" else deliver_to
			recipient.place="";s.materialize(recipient);s.talk(recipient.id);s.finish()
		expect(accepted.stage=="return","objective event "+kind)
		resident.place="";s.materialize(resident);s.talk(id);push_button(s.menu.box,"Předat a převzít 2 Kč")
		expect(accepted.stage=="done" and s.wallet==reward_before+2,"payout "+kind);s.finish()
	s.wallet=117;s.save_game();w.queue_free();await process_frame
	w=load("res://world.tscn").instantiate();root.add_child(w);await physics_frame
	expect(w.residents.people.has(new_id) and w.residents.people[id].home==target and w.residents.wallet==117,"restart authored and runtime state")
	await press_f8();await press_f8();expect(not w.residents.editor.panel.visible,"F8 closes")
	done()
func done():
	print("EDITOR ",checks," checks, ",failures," failures");quit(1 if failures else 0)
