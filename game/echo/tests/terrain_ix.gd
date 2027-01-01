extends SceneTree
# Cast against the actual PhysicsServer bodies, without bridges/buildings
# masking the bed. The surface oracle is independent of the collision cache.
var land
var count:=0
var bad:=0
var worst:=0.
var banks:=0

func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()

func ray(x,z):
	var at=Vector3(x,0,z)
	var expected=land.bed(at)
	var r=root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP*(expected+5.),at+Vector3.UP*(expected-5.)))
	var err=absf(r.position.y-expected) if r else INF
	if err>.002:
		bad+=1
		if bad<6:printerr("FAIL ground ",at," expected ",expected," actual ",r.get("position"))
	worst=maxf(worst,err)
	count+=1

func run():
	var path="res://generated/"
	var cfg=JSON.parse_string(FileAccess.get_file_as_string(path+"world.json"))
	land=preload("res://terrain.gd").new()
	root.add_child(land)
	land.setup(cfg,path)
	var width=land.columns-1
	var cells=int(cfg.cells)
	var fine={}
	for idx:int in land.channel.quads:
		var col=idx%width
		var row=idx/width
		var key=Vector2i(col/cells,row/cells)
		if not fine.has(key):fine[key]=[]
		fine[key].append(Vector2(col,row))
	for key in land.far_tiles:
		var a=Vector2(key*cells)
		var b=(a+Vector2.ONE*cells).min(land.grid_center*2.)
		var mid=((a+b)*.5-land.grid_center)*land.spacing
		var p=Vector3(mid.x,0,mid.y)
		land.update_at(p,p)
		await physics_frame
		if not key in land.sectors or land.sectors.size()>9 or land.ground.recent.size()>land.ground.LIMIT:bad+=1
		for u in [.0001,.292,.50,.708,.9999]:
			for v in [.0001,.375,.625,.9999]:
				var point=(a+(b-a)*Vector2(u,v)-land.grid_center)*land.spacing
				ray(point.x,point.y)
		for q in fine.get(key,[]):
			banks+=1
			for dx in [.041,.478,.877]:
				var point=(q+Vector2(dx,dx)-land.grid_center)*land.spacing
				ray(point.x,point.y)
	for level in [0,2,1,0]:
		land.set_quality(level)
		land.update_at(Vector3(-550,0,950),Vector3.ZERO,true)
		if land.sectors.size()!=18:bad+=1
		land.update_at(Vector3.ZERO,Vector3.ZERO)
		if land.sectors.size()!=9:bad+=1
		for k in land.grass_nodes:
			if (land.grass_nodes[k].multimesh.mesh==land.grass_mesh)!=(k in land.detailed_grass):bad+=1
	print("TERRAIN IX tiles ",land.far_tiles.size()," river quads ",banks," rays ",count," worst m ",worst," failures ",bad)
	land.queue_free()
	await process_frame
	quit(1 if bad else 0)
