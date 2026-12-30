extends RefCounted

const ART = "res://echo/art/"
var mats = {}
var textures = {}
var unit_box = BoxMesh.new()
var unit_ball = SphereMesh.new()
var unit_cyl = CylinderMesh.new()
var unit_cone = CylinderMesh.new()
var resources = {"wall":"mossy_stone_wall","stone":"mossy_sandstone","rock":"rocky_terrain_02","bark":"pine_bark","dirt":"forrest_ground_01"}

func _init():
	unit_ball.radial_segments=12
	unit_ball.rings=6
	unit_cyl.radial_segments=10
	unit_cone.radial_segments=12
	unit_cyl.height=1.0
	unit_cone.height=1.0
	unit_cone.top_radius=0

func group(parent, pos=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=pos
	return n

func texture(path):
	if not textures.has(path):
		textures[path]=load(path)
	return textures[path]

func mat(color, emission=0.0):
	var key=str(color,"_",emission)
	if mats.has(key):return mats[key]
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(color)
	m.roughness=.86
	if emission>0:
		m.emission_enabled=true
		m.emission=Color(color)
		m.emission_energy_multiplier=emission
	mats[key]=m
	return m

func pbr(key):
	if mats.has(key):return mats[key]
	var m=StandardMaterial3D.new()
	var path=ART+resources[key]+"_"
	m.albedo_texture=texture(path+"Diffuse.jpg")
	m.normal_enabled=true
	m.normal_texture=texture(path+"nor_gl.jpg")
	m.normal_scale=.82
	m.roughness_texture=texture(path+"Rough.jpg")
	m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE*{"wall":.354,"rock":.18,"stone":.23,"bark":.45,"dirt":.33}[key]
	m.albedo_color=Color({"wall":"efe0ca","stone":"c0c3ca","rock":"9192a4","bark":"978780","dirt":"b3babc"}[key])
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	mats[key]=m
	return m

func show_mesh(parent,mesh,pos,scale,m):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	parent.add_child(n)
	n.position=pos
	n.scale=scale
	if m!=null:n.material_override=m
	return n

func solid(parent,pos,size,angle=0.0,round_shape=false):
	var b=StaticBody3D.new()
	parent.add_child(b)
	b.position=pos
	b.rotation.y=angle
	var c=CollisionShape3D.new()
	if round_shape:
		c.shape=CylinderShape3D.new()
		c.shape.height=size.y
		c.shape.radius=size.x*.5
	else:
		c.shape=BoxShape3D.new()
		c.shape.size=size
	b.add_child(c)
	return b

func box(parent,pos,size,m,collision=false,angle=0.0):
	var n=show_mesh(parent,unit_box,pos,size,m)
	n.rotation.y=angle
	if collision:solid(parent,pos,size,angle)
	return n

func ball(parent,pos,size,m):
	return show_mesh(parent,unit_ball,pos,size,m)

func cyl(parent,pos,r,h,m,collision=false):
	if collision:solid(parent,pos,Vector3(2*r,h,2*r),0,true)
	return show_mesh(parent,unit_cyl,pos,Vector3(2*r,h,2*r),m)

func stem(parent,a,b,r,m):
	var n=cyl(parent,(a+b)*.5,r,a.distance_to(b),m)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

func light(parent,pos,color,energy,radius):
	var n=OmniLight3D.new()
	parent.add_child(n)
	n.position=pos
	n.light_color=Color(color)
	n.light_energy=energy
	n.omni_range=radius
	n.omni_attenuation=1.25
	return n

func ring(parent,pos,r,thickness,m):
	var tor=TorusMesh.new()
	tor.inner_radius=r-thickness
	tor.outer_radius=r+thickness
	tor.rings=48
	tor.ring_segments=6
	return show_mesh(parent,tor,pos,Vector3.ONE,m)

func batch(parent,mesh,transforms,m,far=0):
	if transforms.is_empty():return null
	var batch_node=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=transforms.size()
	for i in transforms.size():mm.set_instance_transform(i,transforms[i])
	batch_node.multimesh=mm
	batch_node.material_override=m
	parent.add_child(batch_node)
	batch_node.visibility_range_end=far
	return batch_node

func tri(st,a,b,c,color=Color.WHITE):
	var normal=(c-a).cross(b-a).normalized()
	for pt in [a,b,c]:
		st.set_normal(normal)
		st.set_color(color)
		st.add_vertex(pt)

func surface():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

func finish(parent,st,m,collision=false):
	var n=show_mesh(parent,st.commit(),Vector3.ZERO,Vector3.ONE,m)
	if collision:n.create_trimesh_collision()
	return n
