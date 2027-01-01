extends "res://echo/tests/playability.gd"
# Invalid snapshots and editor-only fixtures live in a disposable profile.
func reject(src,label):
	var text=JSON.stringify(src)
	write_slot("bad",text)
	expect(w.read_save("bad").is_empty(),label)
	expect(not w.save_path("bad") and FileAccess.get_file_as_string(w.Saves.filename("bad"))==text,"retain "+label)

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	var r=w.rpg
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	expect(w.save_path("sample"),"write sample")
	var src=w.read_save("sample")
	if src.is_empty():printerr("FAIL cannot read valid sample");quit(1);return
	for pair in [["feathers",[1,0,4]],["feathers",[.5]],["phase",3],["choice",-1]]:
		var bad=src.duplicate(true)
		bad.memory.pilgrimage[pair[0]]=pair[1]
		reject(bad,"pilgrimage "+str(pair))
	for pair in [["bag",{"dust":-1}],["log",{"spring":1.5}],["log",{"spring":11}],["choices",{"spring":"unknown"}],["underground",true]]:
		var bad=src.duplicate(true)
		bad.memory.rpg[pair[0]]=pair[1]
		reject(bad,"rpg "+str(pair))
	var q="own-isolated"
	var doc=r.workshop.content.duplicate(true)
	doc.quests[q]={"name":"Test","category":"Sběr","story":"","steps":[["place0","A",23,{},""],["place1","B",24,{"dust":2},""]],"reward":{"dust":1}}
	expect(r.workshop.validate(doc)=="","fixture")
	for n in [.5,1.5,"2",10000]:
		var broken=doc.duplicate(true)
		broken.quests[q].steps[1][3].dust=n
		expect(r.workshop.validate(broken)!="","bad quantity "+str(n))
	r.workshop.content=doc
	r.workshop.apply_data()
	expect(not r.event(q,"place0") and r.phase(q)==0,"wrong area")
	r.data.log.erase(q)
	w.wild.selected=23
	await w.wild.go_to_pin()
	w.wild.stream()
	expect(r.event(q,"place0") and r.phase(q)==1,"start")
	r.gain("dust",2)
	expect(not r.event(q,"place1") and r.count_item("dust")==2,"stale at site 23")
	r.data.bag.dust=1
	r.data.log[q]=1
	w.wild.selected=24
	await w.wild.go_to_pin()
	w.wild.stream()
	expect(not r.event(q,"place1") and r.count_item("dust")==1,"one too few")
	r.gain("dust",1)
	expect(r.event(q,"place1") and r.count_item("dust")==1,"deliver exactly once")
	expect(not r.event(q,"place1") and r.count_item("dust")==1,"no duplicate")
	expect(w.save_path("done"),"write done")
	w.load_path("done")
	expect(r.phase(q)==2 and r.count_item("dust")==1,"restored hand-in")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	print("CONSISTENCY ",checks," checks, ",errors," errors")
	quit(1 if errors else 0)
