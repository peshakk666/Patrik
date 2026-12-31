extends SceneTree
# Search is QA-only. All movement goes through the actual capsule; no warp on failure.
const Route=preload("res://echo/tests/veil.gd")
var w
var b
var err=0
var length=0.
var reached={}
var scanned=0
var village=false
var steps=0
const GRID=.52
func _initialize():run.call_deferred()
func here():return b.here()
func grid_path(goal,radius,attempt):
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=CylinderShape3D.new()
	q.shape.height=.84
	q.shape.radius=.42+.045*(attempt%4)
	q.collision_mask=1|4|8
	var space=w.get_world_3d().direct_space_state
	var start=here()
	var base=start.min(goal)-Vector2.ONE*(9.+.17*attempt)
	var size=Vector2i(((start-goal).abs()+Vector2.ONE*18.)/GRID)
	var grid=AStarGrid2D.new()
	grid.region=Rect2i(Vector2i.ZERO,size)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var first=Vector2i(((start-base)/GRID).round())
	var finish=Vector2i(((goal-base)/GRID).round())
	var best=INF
	for x in size.x:
		for y in size.y:
			var id=Vector2i(x,y)
			var p=base+Vector2(id)*GRID
			var foot=w.chapter.ground(p)
			q.transform.origin=foot+Vector3.UP*.76
			if (village and w.village.terrain.channel.wet(p,.36)) or space.intersect_shape(q,1):
				if id!=first:grid.set_point_solid(id)
				continue
			var cost=p.distance_to(start)+p.distance_to(goal)*.34
			if cost<best and p.distance_to(goal)<radius*.77:
				best=cost
				finish=id
	var path=grid.get_id_path(first,finish)
	var pts=[]
	for i in path:pts.append(base+Vector2(i)*GRID)
	return pts
func step(dir,d):
	var p=here()
	if village:
		var actor=w.village.player
		actor.velocity=Vector3(dir.x*minf(4.,d*60.),-.74,dir.y*minf(4.,d*60.))
		var previous=actor.position
		actor.move_and_slide()
		w.village.river.move(previous,1./60.)
	else:w.move_to(dir*minf(.109,d))
	length+=here().distance_to(p)
	steps+=1
	if steps%30==0:
		if village:
			var v=w.village
			v.terrain.update_at(v.player.position,v.player.position)
			v.objects.update_tree_collisions(v.player.position)
		else:w.geo.update(w.hero.position)
		await physics_frame
func check_goal(p,radius):
	if here().distance_to(p)<radius:return true
	for attempt in 9:
		var route=grid_path(p,radius,attempt)
		if route.is_empty():continue
		for dest in route.slice(0,68):
			var n=0
			while here().distance_to(dest)>.21 and n<17:
				n+=1
				await step(here().direction_to(dest),here().distance_to(dest))
				if here().distance_to(p)<radius:return true
			if n==17:break
		if here().distance_to(p)<radius:return true
	return false
func visit(ids):
	for id in ids:
		var goal=b.point(id)
		var good=await check_goal(goal,2.1)
		if good and b.near(id):reached[id]=true
		else:
			err+=1
			printerr("BLOCKED ",id," from ",here()," goal ",goal)
		print("FOOT ",id," ",here()," ",int(length),"m")
func cave_walk():
	if not b.s.restore(Route.progress(4)) or not b.s.has("gate"):
		err+=1
		return
	b.project()
	w.rpg.enter()
	await physics_frame
	var cave=w.rpg.cave
	for id in ["coop.threshold","coop.lamp","coop.wheel","coop.bowl","npc.ornithus","coop.exit"]:
		var goal=b.point(id)
		for j in 1600:
			if b.near(id):break
			var start=cave.pt
			var dy=clampf(goal.y-start.y,-1.,1.)
			var offset=goal.x if abs(goal.y-start.y)<3. else 0.
			var dx=cave.mid(start.y+dy)+offset-start.x
			cave.move(Vector3(dx,0,-dy).normalized(),1./60.,false)
			length+=start.distance_to(cave.pt)
			steps+=1
			if steps%30==0:await physics_frame
		if b.near(id):reached[id]=true
		else:
			err+=1
			printerr("BLOCKED ",id," from ",here()," goal ",goal)
		print("FOOT ",id," ",here()," ",int(length),"m")
	w.rpg.exit_cave()
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.options.density=1.
	w.apply(false)
	w.start("chapter")
	b=w.byti
	await physics_frame
	w.set_physics_process(false)
	await visit(["npc.jan","fire.seat","fire.echo","fire.embers","fire.soil","fire.hen","fire.courier"])
	for p in [Vector2(-11,-9),Vector2(-11,-16),Vector2(-6,-55),Vector2(-21,-74),Vector2(-39,-80),Vector2(-52,-94),Vector2(-63,-97)]:
		if not await check_goal(p,1.52):
			printerr("Passage blocked ",p," from ",here())
			err+=1
		print("WALK ",here())
	await visit(["npc.martin","rock.crack","rock.olivine","rock.quartz","rock.spiral","rock.amethyst"])
	print("Continuous Trosky to Martin ",length,"m")
	# Reset the test case between independent journeys. The only fast travel is via stones.
	for pair in [[5,["coop.latch"]],[13,["npc.binah","pond.willow","pond.water","pond.ford","pond.stone","npc.chochma"]],[11,["npc.necach","garden.stones","garden.fence","garden.feeder","garden.shelter","garden.path","garden.drain","garden.bridge","garden.sill","npc.malchut","npc.chick"]]]:
		w.start("chapter")
		if not await b.ways.depart(0,pair[0]):err+=1;continue
		village=w.in_village()
		if village:
			for i in 45:await physics_frame
			w.village.set_physics_process(false)
		await visit(pair[1])
		if pair[0]==5:await cave_walk()
		if village:w.village.set_physics_process(true)
	for id in b.s.db.objects:
		if not reached.has(id):printerr("Missing ",id);err+=1
	print("FOOTPATHS ",reached.size()," objects, ",steps," steps, ",length,"m, ",err," failures")
	w.home()
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(err)
