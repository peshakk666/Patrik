extends SceneTree
# Synthetic camera/actor sampling, not movement or GPU FPS.
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or FileAccess.file_exists("user://byti2-stabilita.json"):
		quit(2)
		return
	run.call_deferred()

func report(label,values):
	values.sort()
	print(label," us n/median/p95/max/sum ",[values.size(),values[values.size()/2],values[ceili(.95*values.size())-1],values.back(),values.reduce(func(a,b):return a+b)])

func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(1)
	w.apply(false)
	w.start("chapter")
	var pos=Vector2(310,-435)
	w.old_world(w.ORIGIN+pos)
	var v=w.village
	var totals=[[],[],[],[],[]]
	var digest=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	var saves=[]
	var ok=true
	var start_memory=OS.get_static_memory_usage()
	for lap in 4:
		for i in 121:
			var d=(i if lap%2==0 else 120-i)*5.
			var p=Vector3(pos.x-d,0.,pos.y+d*.87)
			p.y=v.terrain.elevation(p)
			var t=Time.get_ticks_usec()
			v.terrain.update_at(p,p)
			var a=Time.get_ticks_usec()
			v.objects.update_tree_collisions(p)
			var b=Time.get_ticks_usec()
			v.grove.refresh(p)
			var c=Time.get_ticks_usec()
			v.objects.update_lod(1.,p,p+Vector3(10,14,10))
			var e=Time.get_ticks_usec()
			for j in 5:totals[j].append([a-t,b-a,c-b,e-c,e-t][j])
			var tiles=v.terrain.sectors.keys()
			tiles.sort()
			var trees=v.objects.tree_bodies.keys()
			trees.sort()
			var counts=[]
			for key in trees:
				var count=v.objects.tree_positions[key].size()
				counts.append(count)
				if v.objects.tree_bodies[key].get_shape_owners().size()!=count:ok=false
			digest.update(var_to_bytes([p,tiles,trees,counts]))
			if tiles.size()!=9:ok=false
			if i%30==0:
				t=Time.get_ticks_usec()
				if not w.save_path("stabilita"):ok=false
				saves.append(Time.get_ticks_usec()-t)
				await process_frame
		print("LAP ",lap," delta bytes ",OS.get_static_memory_usage()-start_memory)
	for j in 5:report(["tiles","trees","apples","lod","total"][j],totals[j])
	report("save",saves)
	print("TRACE ",digest.finish().hex_encode()," OK ",ok)
	w.new_world()
	w.home()
	w.queue_free()
	for i in 4:await process_frame
	quit(0 if ok else 1)
