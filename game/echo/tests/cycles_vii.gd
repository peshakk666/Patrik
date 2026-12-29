extends SceneTree

# Snapshot and restore the same campaign in an empty QA profile. Traversal by
# stone and relocation here exercise streaming, not the walking test.
var w
var failures=0
var counts=[]
const History=preload("res://echo/tests/veil.gd")
func _initialize():run.call_deferred()
func expect(ok,label):
	if not ok:
		printerr("FAIL ",label)
		failures+=1
func settle(n=4):
	for i in n:await process_frame
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await settle()
	var b=w.byti
	var stones=b.ways
	w.memory[b.KEY]=History.progress(5)
	expect(b.reset(w.memory),"fixture")
	var last=stones.stones.size()-1
	for cycle in 12:
		var i=cycle%4
		w.preset(i)
		w.options.weather=cycle+1
		w.apply(false)
		await settle()
		expect(await stones.depart(0,last),"vesnice")
		await settle()
		expect(await stones.depart(last,0),"hrad")
		await settle()
		var p=w.ruins.maze.P[5]+Vector2(.6,0)
		w.arrive(p)
		await settle()
		w.ruins.maze.explore(5)
		w.veil.vision_requested=true
		for j in 12:w.veil.spirit._process(.08)
		expect(w.veil.spirit.effect>.5,"zrak")
		w.veil.release()
		w.book.open(cycle%7)
		await settle(2)
		w.play()
		expect(w.save_path("pokus"),"zápis")
		w.arrive(w.START)
		w.load_path("pokus")
		await settle()
		expect(w.point().distance_to(p)<1. and b.record.get("stone_5",false) and b.s.count()==5,"obnova")
		w.preset(0)
		w.options.weather=0
		w.apply(false)
		w.arrive(w.START)
		w.geo.update(w.hero.position,true)
		await settle(10)
		expect(w.geo.tiles.size()==9 and not paused and stones.current()==0,"návrat")
		counts.append(get_node_count())
		print("CYCLE ",cycle+1," nodes ",counts[-1]," mem ",OS.get_static_memory_usage()," orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	expect(counts[-1]<=counts[3]+30,"růst počtu uzlů")
	print("CYCLES VII failures ",failures)
	await w.drain_audio()
	w.queue_free()
	await settle()
	quit(failures)
