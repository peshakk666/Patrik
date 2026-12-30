extends SceneTree
# Run only through migrate.sh. Both packs use the same disposable XDG_DATA_HOME.
const History=preload("res://echo/tests/veil.gd")
var w
var failed=0
var checks=0
const SLOTS=["oheň","schody","skály","obec","jeskyně"]
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or not OS.get_environment("MODE") in ["write7","read8"]:
		quit(2)
		return
	run.call_deferred()

func check(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)

func pin(i):
	w.wild.selected=i
	await w.wild.go_to_pin()
	w.wild.stream()
	await process_frame

func write_samples():
	w.memory[w.byti.KEY]=History.progress(5)
	check(w.byti.reset(w.memory),"fixture")
	w.byti.navigation=2
	w.tracker.select_goal("")
	w.rpg.gain("water",2)
	for slot in SLOTS:
		match slot:
			"schody":
				w.arrive(Vector2(-25.9,-3))
			"skály":
				w.arrive(w.ruins.maze.P[1])
			"obec":
				await pin(2)
				w.wild.interact(2)
				w.wild.resolve(2,0)
				w.play()
				w.rpg.data.log.spring=1
			"jeskyně":
				await pin(28)
				w.rpg.enter()
				check(w.rpg.inside(),"gate")
				w.rpg.data.log.spring=2
				w.rpg.gain("seed",1)
		await physics_frame
		check(w.save_path(slot),"write "+slot)

func read_samples():
	for slot in SLOTS:
		var old=w.read_save(slot)
		check(not old.is_empty(),"read "+slot)
		if old.is_empty():continue
		w.load_path(slot)
		await physics_frame
		await process_frame
		var distance=w.point().distance_to(Vector2(old.point[0],old.point[1]))
		print(slot," diff ",distance," phase ",w.rpg.phase("spring"))
		check(distance<1.,slot+" position")
		check(w.byti.s.count()==5 and w.byti.navigation==2 and w.tracker.stopped,slot+" progression")
		check(w.rpg.count_item("water")==old.memory.rpg.bag.water,slot+" water")
		check(w.rpg.inside()==(slot=="jeskyně") and w.in_village()==(slot=="obec"),slot+" area")
		var n=2 if slot=="obec" else 3 if slot=="jeskyně" else 0
		check(w.rpg.phase("spring")==n and w.rpg.count_item("fox_drop")==int(n==2) and w.rpg.count_item("seed")==int(n==3),slot+" quest")
		check(w.save_path("converted"),"save VIII "+slot)
		w.load_path("converted")
		await physics_frame
		check(w.rpg.phase("spring")==n and w.rpg.count_item("seed")==int(n==3),slot+" reload")

func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await physics_frame
	if OS.get_environment("MODE")=="write7":await write_samples()
	else:await read_samples()
	await w.drain_audio()
	w.queue_free()
	for i in 5:await process_frame
	print("MIGRATION ",checks," checks, ",failed," errors")
	quit(failed)
