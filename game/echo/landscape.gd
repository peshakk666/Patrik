extends Node3D
const ROOT="res://echo/map/"
const TILE=96
const STEP=3
var f
var maze
var woods=preload("res://echo/woods.gd").new()
var cfg
var data
var soil
var exclude
var heights
var ground_mat=ShaderMaterial.new()
var tiles={}
var houses={}
var radius=2
var density=1.
var pending=[]
var center=Vector2i(-200,-200)
var width=1729
var roof_mats={}
var route=PackedVector2Array()

func setup(factory,options):
	f=factory
	cfg=options
	data=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"world.json"))
	heights=FileAccess.get_file_as_bytes(ROOT+"dmr.bin")
	soil=load(ROOT+"soil.png").get_image()
	exclude=load(ROOT+"exclude.png").get_image()
	ground_mat.shader=preload("res://echo/ground.gdshader")
	ground_mat.set_shader_parameter("lichen",preload("res://wild/lichen.png"))
	ground_mat.set_shader_parameter("cover",load(ROOT+"soil.png"))
	for pair in [["leaf","dirt"],["rock","rock"]]:
		var m=f.pbr(pair[1])
		ground_mat.set_shader_parameter(pair[0],m.albedo_texture)
		ground_mat.set_shader_parameter("normal_"+pair[0],m.normal_texture)
		ground_mat.set_shader_parameter("rough_"+pair[0],m.roughness_texture)
	woods.setup(f)
	for house in data.houses:
		var k=tile(Vector2(house[1][0][0],house[1][0][1]))
		if not houses.has(k):houses[k]=[]
		houses[k].append(house)
	for pt in data.route:route.append(Vector2(pt[0],pt[1]))

func tile(p):
	return Vector2i(floori(p.x/TILE),floori(p.y/TILE))

func inside(p):
	var rect=cfg.bounds
	return p.x>maxf(rect[0],-1056)+2 and p.x<minf(rect[2],4128)-2 and p.y>maxf(rect[1],-6048)+2 and p.y<minf(rect[3],1056)-2

func pixel(x,z):
	return Vector2i(clampi(roundi((x+1056.)/1.5),0,3455),clampi(roundi((z+6048.)/1.5),0,4735))

func sample_at(i,j):
	return heights.decode_u16(2*(clampi(i,0,1728)+clampi(j,0,2368)*width))*.01-472.

func altitude(x,z):
	var gx=(x+1056.)/3.
	var gz=(z+6048.)/3.
	var i=floori(gx)
	var j=floori(gz)
	var a=gx-i
	var b=gz-j
	var q=sample_at(i+1,j)
	var r=sample_at(i,j+1)
	if a+b<1:return sample_at(i,j)*(1.-a-b)+q*a+r*b
	return sample_at(i+1,j+1)*(a+b-1.)+q*(1.-b)+r*(1.-a)

func ground(x,z):
	return Vector3(x,altitude(x,z),z)

func clear_tiles():
	for n in tiles.values():n.free()
	tiles.clear()
	center=Vector2i(-200,-200)

func edge_distance(t,p):
	var d=(Vector2(t)*TILE+Vector2.ONE*(TILE*.5)-Vector2(p.x,p.z)).abs()-Vector2.ONE*(TILE*.5)
	return d.max(Vector2.ZERO).length_squared()

func update(p,instant=false):
	var k=tile(Vector2(p.x,p.z))
	# Initial loads and long jumps must build the landing area in one frame.
	var crossing=tiles.has(k)
	if center!=k:
		center=k
		pending.clear()
		for t in tiles.keys():
			if maxi(abs(t.x-k.x),abs(t.y-k.y))>radius:
				tiles[t].queue_free()
				tiles.erase(t)
		for i in range(-radius,radius+1):
			for j in range(-radius,radius+1):
				var t=k+Vector2i(i,j)
				if not tiles.has(t) and t.x>=-11 and t.x<43 and t.y>=-63 and t.y<11:pending.append(t)
		pending.sort_custom(func(a,b):
			if crossing:return edge_distance(a,p)<edge_distance(b,p)
			return a.distance_squared_to(k)<b.distance_squared_to(k))
	while not pending.is_empty():
		var t=pending.pop_front()
		build(t)
		if not instant and pending:
			# One complete tile per update unless a collider is needed immediately.
			if crossing and edge_distance(pending[0],p)>24.*24.:break
			if not crossing and pending[0].distance_squared_to(k)>2:break

var profiling=false
var timings=[]
func build(k):
	var start=Time.get_ticks_usec() if profiling else 0
	var n=f.group(self)
	tiles[k]=n
	var v=PackedVector3Array()
	var normals=PackedVector3Array()
	var indexes=PackedInt32Array()
	for j in 33:
		for i in 33:
			var x=k.x*32+i
			var z=k.y*32+j
			v.append(Vector3(x*3,sample_at(x+352,z+2016),z*3))
			normals.append(Vector3(sample_at(x+351,z+2016)-sample_at(x+353,z+2016),6,sample_at(x+352,z+2015)-sample_at(x+352,z+2017)).normalized())
			if i<32 and j<32:
				var a=i+j*33
				indexes.append_array(PackedInt32Array([a,a+1,a+33,a+1,a+34,a+33]))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=v
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_INDEX]=indexes
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var land=f.show_mesh(n,mesh,Vector3.ZERO,Vector3.ONE,ground_mat)
	var terrain=Time.get_ticks_usec() if profiling else 0
	land.create_trimesh_collision()
	land.get_child(0).collision_layer=16
	var collision=Time.get_ticks_usec() if profiling else 0
	if maze:maze.build(n,k)
	var rocks=Time.get_ticks_usec() if profiling else 0
	woods.plant(n,self,k,density,true)
	var trees=Time.get_ticks_usec() if profiling else 0
	preload("res://pilgrimage/sites.gd").terrain_tile(self,n,k)
	for h in houses.get(k,[]):build_house(n,h)
	if profiling:timings.append([terrain-start,collision-terrain,rocks-collision,trees-rocks,Time.get_ticks_usec()-trees])

func build_house(parent,h):
	var poly=PackedVector2Array()
	var low=999.
	var high=-999.
	var center_pt=Vector2.ZERO
	for pt in h[1]:
		var a=Vector2(pt[0],pt[1])
		center_pt+=a
		poly.append(a)
		var y=altitude(a.x,a.y)
		low=minf(low,y)
		high=maxf(high,y)
	center_pt/=poly.size()
	var top=high+maxf(2.8,h[4]*2.85)
	var roof=f.surface()
	var c=Vector3(center_pt.x,top+2.25,center_pt.y)
	var hue=["8c5657","594d64","97554a","5b5156"][str(h[0]).hash()%4]
	if not roof_mats.has(hue):
		var material=f.pbr("wall").duplicate()
		material.uv1_scale=Vector3.ONE*.62
		material.albedo_color=Color(hue)
		roof_mats[hue]=material
	var tint=roof_mats[hue]
	tint.cull_mode=BaseMaterial3D.CULL_DISABLED
	for i in poly.size():
		var a=poly[i-1]
		var b=poly[i]
		var d=b-a
		if d.length()<.04:continue
		var mid=(a+b)*.5
		var yaw=-d.angle()
		f.box(parent,Vector3(mid.x,(top+low-1.)*.5,mid.y),Vector3(d.length()+.08,top-low+1.,.26),f.pbr("wall"),true,yaw)
		if d.length()>3:
			for z in [-.63,.63,0.]:
				var c2=mid+d.normalized()*z
				f.box(parent,Vector3(c2.x,high+1.6,c2.y),Vector3(.066,1.33,.36),f.pbr("bark"),false,yaw)
			for y in [-.61,.14,.61]:
				f.box(parent,Vector3(mid.x,high+1.6+y,mid.y),Vector3(1.34,.075,.36),f.pbr("bark"),false,yaw)
			f.box(parent,Vector3(mid.x,high+1.6,mid.y),Vector3(1.,1.16,.31),f.mat("cb955f",.66),false,yaw)
		f.tri(roof,Vector3(a.x,top,a.y),Vector3(b.x,top,b.y),c)
	f.finish(parent,roof,tint)
