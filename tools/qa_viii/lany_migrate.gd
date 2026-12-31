extends "res://echo/tests/codex.gd"
# Write with v8.0.2 and read with v8.1.0, always under a disposable XDG profile.
const SAMPLES={
	"kmen":Vector2(291.115,-465.304),
	"naplav":Vector2(-130.242,187.935),
	"most":Vector2(-675.492,975.967),
	"lavka":Vector2(-519.647,1289.599)}
func run():
	var mode=OS.get_environment("MODE")
	if OS.get_environment("VI_ISOLATED")!="yes" or mode not in ["write8","read81"]:quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	if mode=="write8":
		w.memory[b.KEY]=History.progress(5)
		expect(b.reset(w.memory),"fixture")
		b.navigation=2
		w.tracker.select_goal("")
		w.rpg.gain("water",2)
		w.old_world(w.ORIGIN+SAMPLES.kmen)
	for label in SAMPLES:
		var pos=SAMPLES[label]
		if mode=="write8":
			w.village.teleport_local(pos)
			w.village.yaw=.716
			expect(w.save_path(label),"write "+label)
			continue
		w.load_path(label)
		for j in 59:await physics_frame
		var v=w.village
		var channel=v.terrain.channel
		var actual=w.flat(v.player.position)
		print("RESTORE ",label," ",pos," -> ",actual)
		expect(b.s.count()==5 and w.rpg.count_item("water")==2 and w.tracker.stopped and b.navigation==2,"progress")
		expect(v.player.is_on_floor() and abs(v.yaw-.716)<.005 and actual.distance_to(pos)<2.21,"ground and camera")
		expect(not channel.wet(actual) and v.grove.clear_at(actual),"dry")
		if label=="kmen":expect(not v.grove.clear_at(pos),"old point under tree")
		if label=="naplav":
			var row=channel.near(pos)
			expect(channel.wet(pos) and (pos-row[0]).dot(row[1])*(actual-row[0]).dot(row[1])>0.,"same bank")
		if label in ["most","lavka"]:expect(not channel.deck(actual).is_empty(),"on bridge")
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	print("MIGRATION ",checks," checks, ",errors," errors")
	quit(errors)
