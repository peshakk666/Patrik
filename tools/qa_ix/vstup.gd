extends SceneTree
func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":
		quit(2)
		return
	run.call_deferred()
func run():
	var start=Time.get_ticks_msec()
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	if OS.get_environment("BENCH_WARM")=="yes":
		for i in 3000:
			if w.warming.far_tiles.size()==330:break
			await process_frame
		print("READY ",w.warming.far_tiles.size())
	var begin=Time.get_ticks_msec()
	w.old_world(w.ORIGIN+Vector2(310,-435))
	print("TIMES ",begin-start," ",Time.get_ticks_msec()-begin," ",Time.get_ticks_msec()-start," ",OS.get_static_memory_usage())
	var v=w.village
	var t=v.terrain
	var digest=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for k in t.far_tiles:
		var tile=t.far_tiles[k]
		digest.update(var_to_bytes(k))
		digest.update(var_to_bytes(tile.mesh.surface_get_arrays(0)))
		for n in tile.get_children():
			if n is MultiMeshInstance3D:
				digest.update(var_to_bytes([n.get_meta("crop","grass"),n.multimesh.instance_count]))
	print("DIGEST ",t.far_tiles.size()," ",digest.finish().hex_encode())
	w.new_world()
	w.home()
	w.queue_free()
	for i in 4:await process_frame
	quit()
