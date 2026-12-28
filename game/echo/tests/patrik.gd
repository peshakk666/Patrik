extends SceneTree
var w
var j
var n=0
var bad=0
func _initialize():run.call_deferred()
func check(ok,label):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",label)
func travel(i):
	await j.go(i)
	for k in 6:await physics_frame
	check(j.nearby()==i,"reach "+str(i))
	var player=w.village.player if w.in_village() else w.hero
	if i>=0:
		var s=j.SITES[i]
		var count=0
		for site in get_nodes_in_group("patrik_sites"):
			if site.index==i:count+=1
		check(count==1,"unique site "+str(i))
		var pos=player.position
		var point=Vector2(pos.x,pos.z)
		var dy=pos.y-(w.village.terrain.elevation(pos) if w.in_village() else w.ruins.surface(point))
		print(i," ",s[0]," above ground ",dy," rocks ",get_nodes_in_group("patrik_crags").size())
		if w.in_village():
			# A horizontal test_move touches even walkable uphill terrain.
			# Check the actual capsule under gravity and verify displacement.
			check(absf(dy-.9)<.035 and player.is_on_floor(),"ground contact")
			for step in 6:
				player.velocity=Vector3(0,-.1,-2.4)
				player.move_and_slide()
			print("  slope travel ",pos.z-player.position.z)
			check(pos.z-player.position.z>.17,"free approach")
			player.velocity=Vector3.ZERO
		else:
			check(absf(dy)<.03,"ground")
			check(not player.test_move(player.transform,Vector3(0,0,-.17)),"free approach")
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	j=w.journey
	w.start("hearth")
	await physics_frame
	check(j.nearby()==-1,"start")
	w.chapter.fire.start_walk("pamet")
	for i in [1,3,6,7,0,2,4,5,8,9]:
		await travel(i)
		j.interact()
		check(w.ui.section=="chapter","ritual")
		if i>=4:j.ritual(i)
		else:w.chapter.close()
	check(j.visited.size()==10,"visited")
	w.chapter.fire.advance(.4)
	check(w.chapter.fire.m.walks.pamet==2,"two rituals")
	j.journal()
	j.atlas()
	w.chapter.close()
	for i in 4:
		await travel(-1)
		j.interact()
		j.begin()
		await travel(i)
		j.interact()
		j.resolve(0)
		check(j.phase==1,"probe required")
		for t in 2:
			j.probe(i,t)
			check(w.chapter.fire.m["pero"+str(i)]==t,"different perspective")
		j.resolve(i%2)
		j.resolve(1-i%2)
		check(j.choice==i%2 and j.phase==2,"stable decision")
		w.chapter.close()
		await travel(-1)
		j.interact()
		j.second(i)
		j.accept()
		j.accept()
		check(j.feathers.size()==i+1,"feather")
		w.load_path("pout")
		check(j.feathers.size()==i+1 and j.phase==0,"load")
	j.notes()
	w.chapter.close()
	print("PATRIK checks ",n," failures ",bad)
	await w.drain_audio()
	w.queue_free()
	for k in 4:await process_frame
	quit(bad)
