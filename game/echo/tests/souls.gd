extends SceneTree
var w
var failed=0
func _initialize():run.call_deferred()
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("forest")
	var t=w.tracker
	var c=w.chapter
	for k in [2,3,8,9,0,1,4,5,6,7]:
		t.roster()
		t.visit_soul(k)
		t.track("voice")
		await t.travel()
		for a in 20:await physics_frame
		c._process(.01)
		var soul=c.s.book.trials[k>>1].voices[k%2]
		print(k,"   ",soul.name,"   ",c.nearby(),"   ",t.quest("voice")[1])
		if c.nearby()!=soul.id:
			failed+=1
			continue
		c.interact()
		c.close()
		if not c.s.heard.has(soul.id):failed+=1
	w.load_path("pout")
	if t.selected_voice!=7 or t.focus!="voice" or c.s.heard.size()!=10:failed+=1
	print("SOULS ",c.s.heard.size()," failed ",failed)
	await w.drain_audio()
	w.queue_free()
	await create_timer(.48).timeout
	quit(failed)
