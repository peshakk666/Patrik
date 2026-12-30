extends SceneTree
# Move the actual character without repositioning it. On a stall report both points.
var w
var err=0
var length=0.
var steps=0
var maze
var castle
var b
func _initialize():run.call_deferred()
func expect(ok,msg):
	if not ok:
		printerr("FAIL ",msg)
		err+=1
func pt():return w.flat(w.hero.position)
func line(goal):
	var stuck=0
	for k in 3200:
		var v=goal-pt()
		if v.length()<.025:return true
		var amount=w.move_to(v.limit_length(.105))
		length+=amount
		steps+=1
		if amount<.001:stuck+=1
		else:stuck=0
		if stuck>=3:break
		if steps%60==0:
			w.geo.update(w.hero.position,true)
			maze.tick(pt(),.1)
			w.follow(.1)
			await physics_frame
	printerr("BLOCKED ",w.hero.position," => ",goal," ground ",w.ruins.surface(pt()))
	err+=1
	return false
func trace(points,back=false):
	var path=points.duplicate()
	if back:path.reverse()
	for p in path:
		if not await line(w.flat(p) if p is Vector3 else p):return false
	return true
func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	w._input(e)
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.options.density=1.
	w.apply(false)
	w.start("chapter")
	maze=w.ruins.maze
	castle=w.ruins.castle
	b=w.byti
	await physics_frame
	w.set_physics_process(false)
	print("STACKS ",maze.total)
	var hub=Vector2(-11,-3)
	var entry=[Vector2(-5,2.38),Vector2(-11,1),hub]
	if await trace(entry):
		for sky in [1,4]:
			w.options.atmosphere=sky
			w.env.apply(w.options)
			for i in 2:
				var path=[hub]
				if i:path.append_array([Vector2(-5,-3),Vector2(-4,-3.6),Vector2(7,-3.6),Vector2(13,-2)])
				path.append_array(castle.BABA if not i else castle.EAST)
				if not await trace(path):break
				print("DECK ",sky," ",i," ",w.hero.position)
				expect(w.hero.position.distance_to(castle.viewpoints[i])<.06,"altitude")
				key(KEY_E)
				expect(w.ui.section=="vista","deck E")
				key(KEY_ESCAPE)
				if not await trace(path,true):break
			if err:break
	if not err:
		var outer=[hub,Vector2(-11,-12.4),Vector2(15,-15.7),Vector2(29,-16.5)]
		if await trace(outer):await trace(outer,true)
	var forest=[hub,Vector2(-11,-16),Vector2(-6,-55),Vector2(-21,-74),maze.P[0]]
	if not err and await trace(forest):
		for j in [0,-11, # return by opened shortcut
			12,-12,2,13,-13,3,8,-8,4,10,7,-7,-10,5,-5,6,9,-9,-1]:
			var ok=await trace(maze.TRACKS[absi(j)],j<0)
			maze.tick(pt(),.1)
			print("TRAIL ",j," ",pt()," landmark ",maze.last)
			if not ok:break
			if j==0:
				expect(b.record.get("ribbon",false),"shortcut")
				await physics_frame
			if j>=12:
				var opts=[]
				maze.actions(opts)
				expect(opts.size()>0,"spur "+str(j))
				if opts:opts[0][1].call()
				expect(b.record.get("spur_"+str(j-12),false),"memory")
			if j==7:
				maze.explore(7)
				maze.answer(2)
				expect(b.record.get("cadence",false),"melody")
			if j==5:expect(w.hero.position.distance_to(castle.viewpoints[2])<.05,"rock outlook")
		if not err:await trace(forest,true)
	if not err:await trace(entry,true)
	print("LABYRINTH ",steps," steps ",length,"m, ",err," failures")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(err)
