extends SceneTree
var bad=0
func _initialize():run.call_deferred()
func expect(b):
	if not b:bad+=1
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("chapter")
	var c=w.byti
	# These three fixtures exist only in this test process.
	var test=c.s.db
	test.side[0]={"id":"S01","enabled":true,"mode":"anytime","name":"Zkouška","after":[],"steps":[{"target":"rock.crack","place":"skaly.kruh","text":"Prohlédni si skálu"}],"place":"trosky.fire","giver":"npc.jan"}
	var q=test.side[0]
	var q2=q.duplicate(true)
	q2.id="S02"
	q2.mode="after"
	q2.after=["S01","Q2"]
	test.side[1]=q2
	var q3=q2.duplicate(true)
	q3.id="S03"
	q3.after=["S01"]
	test.side[2]=q3
	expect(c.side_state(q)==-1 and c.side_state(q2)==-2 and c.side_state(q3)==-2)
	c.side_page(q)
	var first=c.side_step.bind(q,-1,c.token,c.s.revision,"npc.jan")
	first.call()
	c.side_page(q)
	first.call()
	expect(c.side_state(q)==0)
	c.side_step(q,0,c.token,c.s.revision,"npc.jan")
	c.side_step(q,0,c.token,c.s.revision,"rock.crack")
	expect(c.side_state(q)==0)
	await c.travel("rock.crack")
	c.side_page(q)
	c.side_step(q,0,c.token,c.s.revision,"rock.crack")
	expect(c.side_state(q)==1)
	await c.travel("npc.jan")
	c.side_page(q)
	c.side_step(q,1,c.token,c.s.revision,"npc.jan")
	expect(c.side_state(q)==2 and c.s.completed==["S01"] and c.side_state(q3)==-1)
	w.load_path("pout")
	expect(c.side_state(q)==2 and c.side_state(q2)==-2 and c.s.history.is_empty() and not c.s.completed)
	expect(w.memory.fragments.get("S01")==q.name)
	var frozen=c.s.snapshot()
	q.steps[0].target="rock.quartz"
	expect(not c.State.new().restore(frozen))
	q.steps[0].target="rock.crack"
	var old_record=w.read_save("pout")
	old_record.memory[c.KEY]={"version":1,"history":["talk"],"visiting":false}
	var old_text=JSON.stringify(old_record)
	var iv=FileAccess.open("user://byti-legacy.json",FileAccess.WRITE)
	iv.store_string(old_text)
	iv.close()
	w.load_path("legacy")
	expect(c.s.node=="ohen.ask" and c.s.steps.is_empty())
	expect(w.save_path("legacy") and w.read_save("legacy").memory[c.KEY].version==2)
	expect(FileAccess.get_file_as_string("user://byti-legacy.json")==old_text)
	var old=FileAccess.open("user://pout.json", FileAccess.WRITE)
	old.store_string("old-unsuitable")
	old.close()
	var broken=FileAccess.open("user://byti2-damaged.json",FileAccess.WRITE)
	broken.store_string("broken")
	broken.close()
	expect(not w.save_path("damaged"))
	expect(w.read_save("damaged").is_empty())
	expect(FileAccess.get_file_as_string("user://byti2-damaged.json")=="broken")
	expect(FileAccess.get_file_as_string("user://pout.json")=="old-unsuitable")
	print("S01, S02 and saves errors = ",bad)
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(bad)
