extends SceneTree
var w
var ch
var bad=0
var count=0
func _initialize():run.call_deferred()
func expect(b,title):
	count+=1
	if not b:
		bad+=1
		printerr("FAIL ",title)
func visible_text(text):
	for n in ch.ui.get_children():
		if (n is Label or n is Button) and n.text.contains(text):return true
	return false
func click(text):
	for n in ch.ui.get_children():
		if n is Button and n.text.contains(text):
			n.pressed.emit()
			return
	expect(false,"control "+text)
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("chapter")
	ch=w.chapter
	var f=ch.fire
	await physics_frame
	f.hub()
	for k in f.book.topics:
		var t=f.book.topics[k]
		f.category(int(t.group))
		click(t.title)
		expect(visible_text(w.voice.show_text(t.open)),k)
		for parent in t.edges:
			for pair in t.edges[parent]:
				f.branch(parent)
				click(w.voice.show_text(pair[0]))
				expect(f.m.topics[k]==pair[1] and visible_text(w.voice.show_text(pair[1])),pair[1])
				click("Z Janova zápisníku")
				expect(visible_text(f.refs[t.ref].text),"ref "+k)
				click("Zpět k otázce")
				expect(f.active==pair[1],"back")
		f.revisit(k)
		await process_frame
	for i in 4:
		for j in 2:
			w.journey.feathers.resize(i+1)
			w.journey.feathers[i]=j
			f.feather(i)
			click("Strážce")
			click("Jane?")
			expect(visible_text(w.voice.show_text("hlas.jan.j"+str(i)+str(j))),"song")
	f.alive()
	f.alive_reply("B")
	f.past()
	ch.close()
	w.save_path("pout")
	w.load_path("pout")
	await physics_frame
	expect(f.m.topics.size()==27 and f.m.today=="B" and f.m.log.size()==80,"memory")
	expect(w.journey.feathers.size()==4,"peregrinatio")
	f.greet()
	f.walks()
	for row in f.book.walks:f.start_walk(row[0])
	w.zoom=8.
	f.advance(.31)
	w.zoom=20.
	f.advance(.31)
	expect(f.m.walks.velikost==2,"distance")
	w.meditate()
	w.reflect()
	f.advance(6.)
	expect(f.m.walks.svetlo==2 and f.m.get("quiet",false),"meditation")
	ch.close()
	w.arrive(Vector2(50,53))
	f.walks()
	expect(not visible_text("Zpět k ohni"),"remote")
	w.arrive(Vector2(-.83,2.1))
	f.walk(f.book.walks[0])
	expect(f.m.walks.velikost==3,"report")
	for k in f.refs:
		f.leaf(k,"")
		expect(visible_text(f.refs[k].text),k)
	ch.close()
	await process_frame
	print("FIRE checks=",count," failures=",bad)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(bad)
