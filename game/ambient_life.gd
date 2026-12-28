extends Node3D
const Art=preload("res://assets/art.gd")
var groups:Dictionary={}
var clock:=0.0
var terrain
var chimneys:Array[Vector3]=[]
var smoke:MultiMesh

func mesh_for(kind:String)->ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(-1)
	var bird:=kind=="bird"
	var c:=Color("b8b2a1" if bird else "e1a34b")
	for sign_value in [-1.,1.]:
		var side:float=sign_value
		var a:=Vector3(0,0,-.12)
		var b:=Vector3(side*.43,0,-.18 if bird else -.34)
		var d:=Vector3(side*.57,0,.10 if bird else .12)
		var e:=Vector3(side*.18,0,.20)
		Art.triangle(st,a,b,d,c)
		Art.triangle(st,a,d,e,c.lightened(.20))
		Art.triangle(st,e,d,Vector3(side*.22,0,.35),c.darkened(.24))
		Art.triangle(st,a,Vector3(side*.16,.008,-.15),Vector3(side*.29,.008,.04),Color("494d4b" if bird else "72503c"))
	Art.triangle(st,Vector3(0,.05,-.28),Vector3(-.06,0,.27),Vector3(.06,0,.27),Color("343a37"))
	st.generate_normals()
	var mat:=ShaderMaterial.new();mat.shader=preload("res://assets/flight.gdshader");mat.set_shader_parameter("bird",bird);st.set_material(mat)
	return st.commit()

func setup(rows:Array,ground:Node3D):
	terrain=ground
	for kind in ["bird","butterfly"]:
		var entries:Array=[]
		for row in rows:
			if row.kind==kind:entries.append(row)
		if entries.is_empty():continue
		var multi:=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=mesh_for(kind);multi.instance_count=entries.size()
		var node:=MultiMeshInstance3D.new();node.multimesh=multi;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node)
		multi.custom_aabb=AABB(Vector3(-920,275,-1370),Vector3(1840,190,2740))
		groups[kind]={"rows":entries,"multi":multi}
	update_flight(0.,1.0,1)

func update_flight(dt:float,daylight:float,season:int):
	clock+=dt
	for kind in groups:
		var bird:bool=kind=="bird"
		var group:Dictionary=groups[kind]
		var multi:MultiMesh=group.multi
		for i in group.rows.size():
			var row:Dictionary=group.rows[i];var anchor:Array=row.position
			var phase:=float(row.phase)+clock*(.25 if bird else .85)
			var rad:=22.0 if bird else 2.4
			var p:=Vector3(anchor[0]+cos(phase)*rad,anchor[1],anchor[2]+sin(phase)*rad*.73)
			p.y=terrain.elevation(p)+(17.+sin(phase*2.)*3.0 if bird else .90+sin(phase*2.7)*.4)
			var scale_factor:=1.0 if bird else .24
			if not bird and (daylight<.16 or season==3):scale_factor=0.001
			multi.set_instance_transform(i,Transform3D(Basis(Vector3.UP,phase-PI/2).scaled(Vector3.ONE*scale_factor),p))

func setup_smoke(positions:Array[Vector3]):
	for i in range(0,positions.size(),3):chimneys.append(positions[i])
	if chimneys.is_empty():return
	var sphere:=SphereMesh.new();sphere.radius=.5;sphere.height=1.;sphere.radial_segments=7;sphere.rings=3
	var material:=StandardMaterial3D.new();material.albedo_color=Color.WHITE;material.vertex_color_use_as_albedo=true
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	sphere.material=material
	smoke=MultiMesh.new();smoke.transform_format=MultiMesh.TRANSFORM_3D;smoke.use_colors=true;smoke.mesh=sphere;smoke.instance_count=chimneys.size()*4
	smoke.custom_aabb=AABB(Vector3(-920,275,-1370),Vector3(1840,190,2740))
	var node:=MultiMeshInstance3D.new();node.multimesh=smoke;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node)
	update_smoke(1.0)

func update_smoke(wind:float):
	if smoke==null:return
	for i in chimneys.size():
		for j in 4:
			var t:=fposmod(clock*.12+float(j)*.25+float(i)*.391,1.0)
			var size_value:=.19+t*.64
			var p:=chimneys[i]+Vector3(t*t*2.7*wind, t*3.4, sin(t*2.8+float(i))*.7*t)
			var index:=i*4+j
			smoke.set_instance_transform(index,Transform3D(Basis.IDENTITY.scaled(Vector3(size_value,size_value*.72,size_value)),p))
			smoke.set_instance_color(index,Color(.78,.83,.80,(1.0-t)*.24))
