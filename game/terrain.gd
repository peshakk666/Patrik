extends Node3D
var channel=preload("res://lany/channel.gd").new()
var meta: Dictionary
var columns: int
var rows_total: int
var spacing: float
var lowest:=INF
var grid_center: Vector2
var heights: PackedFloat32Array
var material := ShaderMaterial.new()
var sectors := {}
var last := Vector2i(-999,-999)
var radius := 1
var grass_mask: Image
var road_mask:Image
var water_mask:Image
var far_tiles:={}
var grass_mesh: ArrayMesh
var quality:=1
var crop_mask:Image
var crop_meshes:Dictionary={}
var near_crop_meshes:Dictionary={}
var proxy_grass:Mesh
var crop_nodes:Dictionary={}
var grass_nodes:Dictionary={}
var last_actor:=Vector2i(-999,-999)
const V7=preload("res://assets/v7_art.gd")
const V6=preload("res://assets/v6_art.gd")

# Worker owns only CPU arrays and private mask images. Mesh creation, resources
# and all changes to the node tree stay on the main thread.
var baking:=Thread.new()
var stop_lock:=Mutex.new()
var cancelled:=false
var prepared:Array=[]
var cursor:=0
var loaded_grid:=""

func begin(config:Dictionary,directory:String):
	prepare(config,directory)
	if baking.start(build_far_terrain,Thread.PRIORITY_LOW)!=OK:
		prepared=build_far_terrain()

func commit_budget(budget_us:int):
	if baking.is_started():
		if budget_us>0 and baking.is_alive():return
		prepared=baking.wait_to_finish()
	var end:=Time.get_ticks_usec()+budget_us
	while cursor<prepared.size():
		var pair:Array=prepared[cursor]
		attach_sector(pair[0],pair[1])
		prepared[cursor]=null
		cursor+=1
		if budget_us>0 and Time.get_ticks_usec()>=end:return
	prepared.clear()
	cursor=0

func stop_baking():
	if baking.is_started():
		stop_lock.lock()
		cancelled=true
		stop_lock.unlock()
		baking.wait_to_finish()

func setup(config: Dictionary, directory: String):
	if loaded_grid=="":
		prepare(config,directory)
		prepared=build_far_terrain()
	commit_budget(0)

func prepare(config: Dictionary, directory: String):
	loaded_grid=config.grid_id
	meta = config
	columns = int(config.nx)
	rows_total = int(config.nz)
	spacing = float(config.step)
	grid_center = Vector2((columns-1)*.5,(rows_total-1)*.5)
	channel.setup(config,directory)
	heights = FileAccess.get_file_as_bytes(directory+"height.f32").to_float32_array()
	for height:float in heights:lowest=minf(lowest,height)
	# Include the carved stream bed as well as the original elevation grid.
	for i in range(0,channel.values.size(),channel.STRIDE):
		for j in range(1,channel.STRIDE,2):lowest=minf(lowest,channel.values[i+j])
	material.shader = preload("res://assets/ground.gdshader")
	material.set_shader_parameter("orchards",preload("res://lany/parcely.png"))
	material.set_shader_parameter("lichen",preload("res://wild/lichen.png"))
	material.set_shader_parameter("grass_detail",preload("res://assets/art.gd").texture("meadow"))
	material.set_shader_parameter("grit",preload("res://assets/art.gd").texture("gravel"))
	for key in ["forest_floor","asphalt","dirt","rock","cobbles"]:
		material.set_shader_parameter(key,preload("res://assets/art.gd").texture(key))
	for key in ["trails","shoulder"]:
		material.set_shader_parameter(key,preload("res://assets/art.gd").load_texture("res://assets/v4/"+key+".png"))
	for layer in ["land","roads","water"]:
		var path: String = "res://assets/v5/water.png" if layer=="water" else directory+layer+".png"
		var texture: Texture2D
		if ResourceLoader.exists(path):
			texture = load(path)
		else:
			texture = ImageTexture.create_from_image(Image.load_from_file(path))
		material.set_shader_parameter(layer,texture)
		if layer=="roads" or layer=="water":
			var image:=texture.get_image()
			if image.is_compressed():image.decompress()
			if layer=="roads":road_mask=image
			else:water_mask=image
	var mask:Texture2D=preload("res://assets/art.gd").load_texture("res://assets/v6/grass_mask.png")
	if mask==null:mask=preload("res://assets/art.gd").load_texture("res://assets/v5/grass_mask.png")
	grass_mask=mask.get_image()
	if grass_mask.is_compressed(): grass_mask.decompress()
	grass_mesh=preload("res://assets/art.gd").meadow_mesh()
	proxy_grass=V7.grass()
	var crop_texture:Texture2D=preload("res://assets/art.gd").load_texture("res://assets/v6/crops.png")
	if crop_texture!=null:
		crop_mask=crop_texture.get_image()
		if crop_mask.is_compressed():crop_mask.decompress()
		material.set_shader_parameter("crop_mask",crop_texture)
		near_crop_meshes={"wheat":V6.crop("wheat"),"corn":V6.crop("corn")}
		crop_meshes={"wheat":V7.crop("wheat"),"corn":V7.crop("corn")}

func grid_x(x: float) -> float:
	return x/spacing+grid_center.x

func grid_z(z: float) -> float:
	return z/spacing+grid_center.y

func inside(p: Vector3) -> bool:
	return grid_x(p.x)>=0 and grid_z(p.z)>=0 and grid_x(p.x)<=meta.nx-1 and grid_z(p.z)<=meta.nz-1

func h(x: int,z: int) -> float:
	return heights[clampi(z,0,rows_total-1)*columns+clampi(x,0,columns-1)]

func elevation(p: Vector3) -> float:
	if channel.in_bridge_area(p.x,p.z):
		var deck=channel.deck(Vector2(p.x,p.z))
		if deck:return deck[1]
	return bed(p)

func bed(p:Vector3)->float:
	var x := clampf(p.x/spacing+grid_center.x,0,columns-1)
	var z := clampf(p.z/spacing+grid_center.y,0,rows_total-1)
	var i := mini(floori(x),columns-2)
	var j := mini(floori(z),rows_total-2)
	x-=i
	z-=j
	var at=channel.quads.get(j*(columns-1)+i)
	if at!=null:return channel.patch_y(at,x,z)
	var k:=j*columns+i
	if x+z<=1:
		return heights[k]*(1-x-z)+heights[k+1]*x+heights[k+columns]*z
	return heights[k+columns+1]*(x+z-1)+heights[k+1]*(1-z)+heights[k+columns]*(1-x)

# Every surface and every vegetation placement exists across the entire map. Stream only
# collision shapes; vehicle physics gets a 3x3 collision safety ring.
var ground=preload("res://lany/ground_shapes.gd").new()
var detailed_grass:Dictionary={}
var detailed_crop:=Vector2i(-999,-999)
var watching_last:=false
func update_at(p: Vector3, actor: Vector3, watching:=false):
	var center:=Vector2i(floori(grid_x(p.x)/meta.cells),floori(grid_z(p.z)/meta.cells))
	var player_cell:=Vector2i(floori(grid_x(actor.x)/meta.cells),floori(grid_z(actor.z)/meta.cells))
	if center==last and player_cell==last_actor and watching_last==watching:return
	watching_last=watching
	last=center
	last_actor=player_cell
	var wanted:Dictionary={}
	for dz in range(-1,2):
		for dx in range(-1,2):
			var key:=player_cell+Vector2i(dx,dz)
			if far_tiles.has(key):wanted[key]=true
			if watching:
				var watched_cell:=center+Vector2i(dx,dz)
				if far_tiles.has(watched_cell):wanted[watched_cell]=true
	for key in sectors.keys():
		if not wanted.has(key):
			var body:StaticBody3D=sectors[key]
			body.get_parent().remove_child(body)
			body.queue_free()
			sectors.erase(key)
	for key in wanted:
		if not sectors.has(key):
			var tile:MeshInstance3D=far_tiles[key]
			sectors[key]=ground.attach(tile,key,self)
	# Only the old and new neighbourhood can have changed their LOD.
	var next_crop:=center if quality>0 else Vector2i(-999,-999)
	if next_crop!=detailed_crop:
		for key in [detailed_crop,next_crop]:
			if not crop_nodes.has(key):continue
			for node in crop_nodes[key]:
				var kind:String=node.get_meta("crop")
				node.multimesh.mesh=near_crop_meshes[kind] if key==next_crop else crop_meshes[kind]
		detailed_crop=next_crop
	var next:={}
	for z in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			var key:=center+Vector2i(x,z)
			if not grass_nodes.has(key):continue
			next[key]=true
			if not detailed_grass.has(key):grass_nodes[key].multimesh.mesh=grass_mesh
	for key in detailed_grass:
		if not next.has(key):grass_nodes[key].multimesh.mesh=proxy_grass
	detailed_grass=next

# All ordinary tiles of the same dimensions share one triangle layout.
# River tiles replace only the affected quads, in row-major order.
func topology(nx:int,nz:int,x0:int,z0:int,patches:Array,has_banks:bool)->PackedInt32Array:
	var indices:=PackedInt32Array()
	indices.resize((nx-1)*(nz-1)*6)
	var cursor:=0
	for row in nz-1:
		for col in nx-1:
			if has_banks:
				var address=channel.quads.get((z0+row)*(columns-1)+x0+col)
				if address!=null:
					patches.append([address,x0+col,z0+row])
					continue
			var i:=row*nx+col
			indices[cursor]=i
			indices[cursor+1]=i+1
			indices[cursor+2]=i+nx
			indices[cursor+3]=i+1
			indices[cursor+4]=i+nx+1
			indices[cursor+5]=i+nx
			cursor+=6
	indices.resize(cursor)
	return indices

func sector(key: Vector2i, layouts:Dictionary={}, has_banks:=true) -> Array:
	var x0 := key.x*int(meta.cells)
	var z0 := key.y*int(meta.cells)
	var nx := mini(columns-1-x0,meta.cells)+1
	var nz := mini(rows_total-1-z0,meta.cells)+1
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	var detail:=PackedVector2Array()
	vertices.resize(nx*nz)
	normals.resize(nx*nz)
	uv.resize(nx*nz)
	detail.resize(nx*nz)
	var patches:=[]
	var size:=Vector2i(nx,nz)
	var indices:PackedInt32Array
	if has_banks:
		indices=topology(nx,nz,x0,z0,patches,true)
	else:
		if not layouts.has(size):layouts[size]=topology(nx,nz,x0,z0,patches,false)
		indices=layouts[size]
	for row in nz:
		var z:=z0+row
		var up:=maxi(z-1,0)*columns
		var down:=mini(z+1,rows_total-1)*columns
		var y:=(z-grid_center.y)*spacing
		var v:=float(z)/(rows_total-1)
		for col in nx:
			var x:=x0+col
			var i:=row*nx+col
			var k:=z*columns+x
			vertices[i]=Vector3((x-grid_center.x)*spacing,heights[k],y)
			var dx:=heights[k-1 if x>0 else k]-heights[k+1 if x<columns-1 else k]
			normals[i]=Vector3(dx,2*spacing,heights[up+x]-heights[down+x]).normalized()
			uv[i]=Vector2(float(x)/(columns-1),v)
	for patch in patches:channel.append_patch(patch[0],patch[1],patch[2],vertices,normals,uv,detail,indices)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_TEX_UV2]=detail
	arrays[Mesh.ARRAY_INDEX]=indices
	var grass=decorate(key,x0,z0,nx,nz) if grass_mask!=null else []
	var crops=decorate_fields(key,x0,z0,nx,nz) if crop_mask!=null else {}
	return [arrays,grass,crops]

func attach_sector(key:Vector2i,payload:Array):
	var arrays:Array=payload[0]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var tile := MeshInstance3D.new()
	tile.mesh=mesh
	tile.material_override=material
	add_child(tile)
	far_tiles[key]=tile
	if not payload[1].is_empty():grass_batch(tile,key,payload[1])
	crop_batch(tile,key,payload[2])


func mask_pixel(image: Image, uv: Vector2) -> Color:
	return image.get_pixel(clampi(int(uv.x*image.get_width()),0,image.get_width()-1),clampi(int(uv.y*image.get_height()),0,image.get_height()-1))

func grass_batch(tile:MeshInstance3D,key:Vector2i,placements:Array[Transform3D]):
	if placements.is_empty():return
	var multi:=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.mesh=proxy_grass
	multi.instance_count=placements.size()
	for i in placements.size():multi.set_instance_transform(i,placements[i])
	var node:=MultiMeshInstance3D.new()
	node.name="PermanentGrass"
	node.multimesh=multi
	node.extra_cull_margin=1.0
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tile.add_child(node)
	grass_nodes[key]=node

func decorate(key: Vector2i,x0:int,z0:int,nx:int,nz:int):
	var rng:=RandomNumberGenerator.new()
	rng.seed=123456+key.x*92821+key.y*68917
	var placements:Array[Transform3D]=[]
	var gw:=grass_mask.get_width()
	var gh:=grass_mask.get_height()
	var same:=crop_mask!=null and crop_mask.get_size()==grass_mask.get_size()
	for i in range(3900):
		var gx:=float(x0)+rng.randf()*float(nx-1)
		var gz:=float(z0)+rng.randf()*float(nz-1)
		var uv:=Vector2(gx/float(columns-1),gz/float(rows_total-1))
		var x:=mini(int(uv.x*gw),gw-1)
		var y:=mini(int(uv.y*gh),gh-1)
		var cover:=grass_mask.get_pixel(x,y).r
		if cover<.15:continue
		if same:
			if crop_mask.get_pixel(x,y).r>.1:continue
		elif crop_mask!=null and mask_pixel(crop_mask,uv).r>.1:continue
		if cover<.7 and rng.randf()<.65:continue
		var pos:=Vector3((gx-grid_center.x)*spacing,0,(gz-grid_center.y)*spacing)
		pos.y=elevation(pos)
		var scale_factor:=rng.randf_range(.65,1.35)
		var t:=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale_factor),pos)
		placements.append(t)
	return placements

func set_quality(value:int):
	quality=clampi(value,0,2)
	radius=[0,1,1][quality]
	last=Vector2i(-999,-999)

# Full-resolution visual sectors remove visible terrain seams and keep vegetation grounded.
# Physics remains local. Frustum culling works per 128 m tile.
func build_far_terrain()->Array:
	var result:=[]
	var layouts:={}
	var banks:={}
	var cells:=int(meta.cells)
	for index:int in channel.quads:
		banks[Vector2i((index%(columns-1))/cells,index/(columns-1)/cells)]=true
	for z in range(0,int(meta.nz)-1,int(meta.cells)):
		for x in range(0,int(meta.nx)-1,int(meta.cells)):
			var key:=Vector2i(x/int(meta.cells),z/int(meta.cells))
			stop_lock.lock()
			var stop:=cancelled
			stop_lock.unlock()
			if stop:return []
			result.append([key,sector(key,layouts,banks.has(key))])
	return result

# Field row clusters exist permanently as lightweight MultiMeshes; detail swaps only geometry.
func decorate_fields(key:Vector2i,x0:int,z0:int,nx:int,nz:int):
	var rng:=RandomNumberGenerator.new()
	rng.seed=6667+key.x*11213+key.y*19991
	var rows:Dictionary={"wheat":[],"corn":[]}
	var cw:=crop_mask.get_width()
	var ch:=crop_mask.get_height()
	var start_x:float=float(x0)*spacing
	var end_x:float=float(x0+nx-1)*spacing
	var start_z:float=float(z0)*spacing
	var end_z:float=float(z0+nz-1)*spacing
	for zi in range(ceili(start_z/2.1),ceili(end_z/2.1)):
		for xi in range(ceili(start_x/2.2),ceili(end_x/2.2)):
			var gx:=float(xi)*2.2+.65+rng.randf_range(-.12,.12)
			var gz:=float(zi)*2.1+.60+rng.randf_range(-.10,.10)
			if gx>=end_x or gz>=end_z:continue
			var uv:=Vector2(gx/(spacing*(columns-1)),gz/(spacing*(rows_total-1)))
			var code:=crop_mask.get_pixel(mini(int(uv.x*cw),cw-1),mini(int(uv.y*ch),ch-1)).r
			if code<.2:continue
			var kind:="corn" if code>.6 else "wheat"
			var p:=Vector3(gx-grid_center.x*spacing,0,gz-grid_center.y*spacing)
			p.y=elevation(p)
			var scale_factor:=rng.randf_range(.85,1.17)
			rows[kind].append(Transform3D(Basis(Vector3.UP,rng.randf_range(-.12,.12)).scaled_local(Vector3(1.7,scale_factor,1.6)),p))
	for kind in rows:
		var transforms:Array=rows[kind]
		if transforms.is_empty():continue
		# deterministic pseudo-shuffle to avoid quality settings removing entire rows
		for i in range(transforms.size()-1,0,-1):
			var j:=rng.randi_range(0,i)
			var tmp:Transform3D=transforms[i];transforms[i]=transforms[j];transforms[j]=tmp
	return rows

func crop_batch(tile:MeshInstance3D,key:Vector2i,rows:Dictionary):
	for kind in rows:
		var transforms:Array=rows[kind]
		if transforms.is_empty():continue
		var multi:=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=crop_meshes[kind];multi.instance_count=transforms.size()
		for i in transforms.size():multi.set_instance_transform(i,transforms[i])
		multi.visible_instance_count=-1
		var node:=MultiMeshInstance3D.new();node.multimesh=multi;node.set_meta("crop",kind);node.extra_cull_margin=1.0;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tile.add_child(node)
		if not crop_nodes.has(key):crop_nodes[key]=[]
		crop_nodes[key].append(node)

func map_uv(p:Vector3)->Vector2:
	return Vector2(grid_x(p.x)/float(columns-1),grid_z(p.z)/float(rows_total-1))

func is_road(p:Vector3)->bool:
	return road_mask!=null and mask_pixel(road_mask,map_uv(p)).a>.15

func vehicle_allowed(p:Vector3)->bool:
	if not inside(p):return false
	var xy=Vector2(p.x,p.z)
	var deck=channel.deck(xy)
	if deck:return deck[0]==1
	var stream=channel.near(xy,6.)
	if stream:return stream[4]>stream[2]+.45
	return water_mask==null or mask_pixel(water_mask,map_uv(p)).a<.2 or is_road(p)
