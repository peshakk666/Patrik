extends SceneTree
var w
var failed=0
func _initialize():run.call_deferred()
func expect(b,s):
	if not b:failed+=1
	print("PASS " if b else "FAIL ",s)
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	var r=w.rpg
	var u=r.workshop
	u.open()
	u.switch("items")
	u.edit("")
	u.draft.name="Testovací list"
	var id=u.uid
	u.commit()
	expect(id in r.items,"item")
	u.switch("pins")
	u.edit("")
	u.draft.name="U vyhlídky"
	u.commit()
	expect(u.uid in u.markers,"map pin")
	u.switch("quests")
	u.edit("")
	u.draft.name="Zkouška"
	u.draft.steps[0][1]="Přijít"
	u.draft.steps[0][2]=23
	u.add_step()
	u.draft.steps[1][1]="Vrátit se"
	u.draft.steps[1][2]=24
	u.draft.steps[1][4]="coop.meet.0"
	u.draft.reward[id]=1
	var quest=u.uid
	u.commit()
	expect(quest in r.defs,"quest")
	if quest in r.defs:
		var tmp=u.content.duplicate(true)
		tmp.quests[quest].after=quest
		expect(u.validate(tmp)!="","cycle")
		tmp.quests[quest].erase("after")
		tmp.quests[quest].steps[0][4]="unknown-id"
		expect(u.validate(tmp)!="","missing line")
		tmp.quests[quest].steps[0][4]=""
		tmp.quests[quest].reward["empty-id"]=1
		expect(u.validate(tmp)!="","missing item")
		u.hide()
		for place in [23,24]:
			w.wild.selected=place
			await w.wild.go_to_pin()
			w.wild.stream()
			w.wild.interact(place)
			for b in w.chapter.ui.get_children():
				if b is Button and b.text.contains("Zkouška"):b.pressed.emit();break
			w.play()
		expect(r.count_item(id)==1 and r.phase(quest)==2,"quest reward")
		w.save_path("pout")
		w.load_path("pout")
		expect(r.count_item(id)==1 and r.phase(quest)==2,"restore")
	print("Workshop failed ",failed)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(failed)
