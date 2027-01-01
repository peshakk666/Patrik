extends Node3D
const Style = preload("res://assets/v11/house_style.gd")
const Art=preload("res://assets/art.gd")
const V5=preload("res://assets/v5_art.gd")
const V6=preload("res://assets/v6_art.gd")
const V7=preload("res://assets/v7_art.gd")
const Roof=preload("res://roof.gd")
const BATCH_SIZE:=96.0
var tree_proxies:Dictionary={}
var tree_batches:Array[MultiMeshInstance3D]=[]
var tree_centers:=PackedVector3Array()
var tree_detail:=PackedByteArray()
var tree_positions:Dictionary={}
var tree_bodies:Dictionary={}
var last_tree_cell:=Vector2i(-999,-999)
var tree_collision_enabled:=true
var chimney_positions:Array[Vector3]=[]
var lod_timer:=0.0
var palette := {}
var meshes := {}
var groups:={}
var batches:Array[MultiMeshInstance3D]=[]
var quality:=1
var colors := {"cream":"ffe2a0","white":"fff1cd","ochre":"f5b963","timber":"9b6946","foundation":"a39a82","roof":"c65f40","door":"75462d","window":"5daab5","chimney":"b9684e","tree":"71b946","shrub":"9dc94b","trunk":"8d6040","fence":"a67c4e","bridge":"9c9382","roof_moss":"ffffff","roof_slate":"ffffff","trim":"67482f","shutter":"5b7655","sill":"c9b394","step":"b4a58c","garden_bed":"ffffff","lime_green":"ffffff","stonewall":"ffffff","logs":"ffffff","roof_shakes":"ffffff","brickwork":"ffffff","shutter_blue":"678d9a","shutter_red":"a45d49","shutter_cream":"d1be83","fascia":"e4d4a4","iron":"4c4a43","planter":"a16c49","glass_lantern":"f0c16a","birch_trunk":"d6cbb2","dark_trunk":"69503b","copper":"a17e53"}

func vec(a: Array) -> Vector3:
	return Vector3(a[0],a[1],a[2])

func mat(key: String) -> Material:
	if key in Style.SURFACES and not palette.has(key):
		palette[key]=Style.material(key)
	if key.begins_with("v8_roof_") and not palette.has(key):
		var roof_shader:=ShaderMaterial.new()
		roof_shader.shader=preload("res://assets/house.gdshader")
		roof_shader.set_shader_parameter("skin",Art.texture(key))
		roof_shader.set_shader_parameter("snow_collect",key!="v8_roof_fascia")
		palette[key]=roof_shader
	if key in ["plaster_rose","plaster_blue","plaster_gold","storybook_tiles","storybook_slate"] and not palette.has(key):
		var shader:=ShaderMaterial.new()
		shader.shader=preload("res://assets/house.gdshader")
		shader.set_shader_parameter("skin",Art.texture(key))
		shader.set_shader_parameter("snow_collect",key.begins_with("storybook"))
		palette[key]=shader
	if key=="glass_lantern" and not palette.has(key):
		var lamp:=ShaderMaterial.new()
		lamp.shader=preload("res://assets/lantern.gdshader")
		palette[key]=lamp
	if not palette.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(colors[key])
		var skins={"cream":"limewash","white":"limewash","ochre":"limewash","timber":"boards","foundation":"masonry","roof":"tiles","window":"sash","door":"entry","chimney":"masonry","roof_moss":"tiles_moss","roof_slate":"tiles_slate","trim":"boards","shutter":"boards","step":"masonry","garden_bed":"dirt","lime_green":"plaster_green","stonewall":"stonewall","logs":"logs","roof_shakes":"shakes","brickwork":"brickwork","shutter_blue":"boards","shutter_red":"boards","shutter_cream":"boards","fascia":"boards","planter":"boards"}
		if key in skins:
			var tex:=Art.texture(skins[key])
			if key in ["foundation","roof","roof_moss","roof_slate","window","door","timber","garden_bed","lime_green","stonewall","logs","roof_shakes","brickwork"]: m.albedo_color=Color.WHITE
			if key not in ["door","window"]:
				var shader:=ShaderMaterial.new()
				shader.shader=preload("res://assets/house.gdshader")
				shader.set_shader_parameter("skin",tex)
				shader.set_shader_parameter("tint",m.albedo_color)
				shader.set_shader_parameter("snow_collect",key in ["roof","roof_moss","roof_slate","step","foundation","trim","roof_shakes","stonewall"])
				palette[key]=shader
				return shader
			m.albedo_texture=Art.load_texture("res://assets/v11/entry.png") if key=="door" else tex
			m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if key=="glass_lantern":
			m.emission_enabled=true
			m.emission=Color("edb761")
			m.emission_energy_multiplier=.45
		m.roughness=.92
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		palette[key]=m
	return palette[key]

func primitive(key: String) -> Mesh:
	if not meshes.has(key):
		if key.begins_with("hood_"):
			meshes[key]=Style.porch_roof(mat(key.trim_prefix("hood_")),mat("wood_smoke"))
			return meshes[key]
		if key in V6.PLANTS or key in V6.PROPS:
			meshes[key]=V6.plant(key) if key in V6.PLANTS else V6.prop(key)
			return meshes[key]
		if key in V5.TREES:
			meshes[key]=V5.tree(key)
			return meshes[key]
		if key in V5.FLOWERS or key in V5.SHRUBS or key in ["reeds","cattail","meadow_tall","mushroom","deadwood","barrel","garden_pot"]:
			meshes[key]=V5.plant(key)
			return meshes[key]
		if key in ["tree","shrub","garden_bush","garden_crop"]:
			meshes[key]=Art.crown(key!="tree")
			return meshes[key]
		if key=="pine":
			meshes[key]=Art.pine()
			return meshes[key]
		if key in ["fern","rock","flower","garden_flower"]:
			meshes[key]=Art.undergrowth(key)
			return meshes[key]
		var m: PrimitiveMesh
		if key in ["trunk","birch_trunk","dark_trunk"]:
			var cyl:=CylinderMesh.new()
			cyl.radial_segments=8
			cyl.rings=0
			cyl.top_radius=.10
			cyl.bottom_radius=.27
			cyl.height=3.0
			m=cyl
		elif key in ["door","window"]:
			var quad:=QuadMesh.new()
			quad.size=Vector2(1.0,1.9) if key=="door" else Vector2(1.03,.96)
			if key=="window":
				var material:=ShaderMaterial.new()
				material.shader=preload("res://assets/window.gdshader")
				material.set_shader_parameter("day_tex",Art.load_texture("res://assets/v11/sash.png"))
				material.set_shader_parameter("night_tex",Art.load_texture("res://assets/v11/sash_night.png"))
				quad.material=material
			else: quad.material=mat(key)
			meshes[key]=quad
			return quad
		else:
			var box:=BoxMesh.new()
			box.size=Vector3(.66,1.7,.66) if key=="chimney" else (Vector3(2.4,.16,1.22) if key=="garden_bed" else Vector3.ONE)
			m=box
		m.material=mat(key)
		meshes[key]=m
	return meshes[key]

func place(key:String,t:Transform3D):
	var p:=t.origin
	var cell:=Vector2i(floori(p.x/BATCH_SIZE),floori(p.z/BATCH_SIZE))
	if key in ["trunk","birch_trunk","dark_trunk"]:
		if not tree_positions.has(cell):tree_positions[cell]=[]
		tree_positions[cell].append(t)
	if not groups.has(cell): groups[cell]={}
	if not groups[cell].has(key): groups[cell][key]=[]
	groups[cell][key].append(t)

func flush(parent:Node3D):
	for cell in groups:flush_cell(parent,cell)
	groups.clear()

func flush_cell(parent:Node3D,cell:Vector2i):
	var group:Dictionary=groups[cell]
	for key in group:batch(parent,key,group[key],Vector3(cell.x*BATCH_SIZE,0,cell.y*BATCH_SIZE))
	group.clear()

func box_detail(key:String,p:Vector3,yaw:float,size:Vector3):
	place(key,Transform3D(Basis(Vector3.UP,yaw).scaled_local(size),p))

func building(row: Dictionary, parent: Node3D):
	var house:=Node3D.new()
	house.name=str(row.id).replace(".","_")
	house.set_meta("geo_id",row.id)
	parent.add_child(house)
	if str(row.replacement).begins_with("res://custom/") and ResourceLoader.exists(row.replacement):
		var replacement=load(row.replacement).instantiate()
		house.add_child(replacement)
		var anchor:=vec(row.anchor)
		replacement.position=anchor
		return
	var variant:=posmod(str(row.id).hash(),12)
	var kind:=str(row.attributes.get("building",""))
	var cottage:=kind in ["individualresidence","residential","collectiveresidence","yes","publicservices","commerceandservices"]
	var farm:=kind in ["farm_auxiliary","barn","agriculture"]
	var style:=Style.profile(row,cottage,farm)
	house.set_meta("finish",style)
	# A wall quad in the cadastral mesh touches the top of the foundation.
	# Infill between the eaves and ridge does not. This also handles split gables.
	var gable_triangles:Dictionary={}
	var base_by_xy:Dictionary={}
	for vertex in row.mesh.foundation:
		var v:=vec(vertex)
		var xy:=Vector2i(roundi(v.x*1000),roundi(v.z*1000))
		base_by_xy[xy]=maxf(float(base_by_xy.get(xy,-INF)),v.y)
	var shutter_key:String=["shutter","shutter_blue","shutter_red","shutter_cream"][variant%4]
	for key in ["foundation","walls"]:
		var points:Array=row.mesh[key]
		if points.is_empty(): continue
		var faces:={}
		for start in range(0,points.size(),3):
			var a:=vec(points[start])
			var b:=vec(points[start+1])
			var c:=vec(points[start+2])
			var normal:=(b-a).cross(c-a).normalized()
			var horizontal:=Vector3(-normal.z,0,normal.x).normalized()
			if horizontal.length_squared()<.1: horizontal=Vector3.RIGHT
			# Keep individual wall planks vertical and tile rows parallel to eaves.
			if horizontal.x<0 or (absf(horizontal.x)<.001 and horizontal.z<0): horizontal=-horizontal
			var surface_up:=normal.cross(horizontal).normalized()
			if surface_up.y<0: surface_up=-surface_up
			var skin:String=style.wall if key=="walls" else "fieldstone"
			if key=="walls" and row.roof!="flat" and (cottage or farm) and not base_by_xy.is_empty():
				var gable:=true
				for corner in [a,b,c]:
					var xy:=Vector2i(roundi(corner.x*1000),roundi(corner.z*1000))
					if absf(corner.y-float(base_by_xy.get(xy,-INF)))<.025:gable=false;break
				if gable:
					skin=style.gable
					if cottage and style.gable in ["wood_pine","wood_smoke"]:
						var plane:=Vector3i(roundi(normal.x*100),roundi(normal.z*100),roundi(normal.dot(a)*10))
						if not gable_triangles.has(plane):gable_triangles[plane]=[]
						gable_triangles[plane].append([a,b,c])
			if not faces.has(skin):
				var surface:=SurfaceTool.new()
				surface.begin(Mesh.PRIMITIVE_TRIANGLES);surface.set_smooth_group(-1)
				surface.set_material(mat(skin));faces[skin]=surface
			var st:SurfaceTool=faces[skin]
			for v in [a,b,c]:
				st.set_uv(Vector2(horizontal.dot(v),-surface_up.dot(v)) / 3.0)
				st.add_vertex(v)
		var mesh:=ArrayMesh.new()
		for st:SurfaceTool in faces.values():
			st.generate_normals();st.generate_tangents();st.commit(mesh)
		var node:=MeshInstance3D.new()
		node.name=key.capitalize()
		node.mesh=mesh
		house.add_child(node)
		node.create_trimesh_collision()
		var shape=node.get_child(0).get_child(0).shape
		shape.backface_collision=true
	for triangles in gable_triangles.values():
		gable_vent(triangles,vec(row.anchor))
	var interior:=Node3D.new()
	interior.name="Interior"
	house.add_child(interior)
	# A single continuous solid roof, with no exposed seam beams or detached eaves.
	var roof_points:Array=row.mesh.roof
	if not roof_points.is_empty():
		var roof_skin:String=style.cover
		var roof:=MeshInstance3D.new()
		roof.name="Roof"
		var roof_origin:=vec(row.anchor)
		roof.mesh=Roof.build(roof_points,roof_origin,mat(roof_skin),mat("v8_roof_fascia"))
		house.add_child(roof)
		roof.position=roof_origin
		roof.create_trimesh_collision()
		var roof_shape:=roof.get_child(0).get_child(0).shape as ConcavePolygonShape3D
		roof_shape.backface_collision=true
		var ridge:=Roof.ridge(roof_points,roof_origin,mat("v8_roof_fascia") if style.cover=="shakes" else mat(style.cover))
		if ridge:
			var cap:=MeshInstance3D.new();cap.name="Hreben";cap.mesh=ridge;roof.add_child(cap)
	# Real footprint-based half-timber frames, plinth and corner uprights.
	# Walls have triangulated quads, with a flat base and eave at the lower wall.
	var walls:Array=row.mesh.walls
	var done:={}
	# The foundation top is the real base of a facade; gable infill triangles
	# must never be treated as full walls (otherwise trim floats up in the roof).
	var anchor:=vec(row.anchor)
	for i in range(0,walls.size(),3):
		var a:=vec(walls[i])
		var b:=vec(walls[i+1])
		var c:=vec(walls[i+2])
		if absf(a.y-b.y)>.025 or c.y-a.y<1.6:continue
		var ka:=Vector2i(roundi(a.x*1000),roundi(a.z*1000))
		var kb:=Vector2i(roundi(b.x*1000),roundi(b.z*1000))
		if not base_by_xy.is_empty() and (absf(a.y-float(base_by_xy.get(ka,-INF)))>.025 or absf(b.y-float(base_by_xy.get(kb,-INF)))>.025):continue
		var d:=b-a
		var length:=d.length()
		if length<1.4:continue
		var face_yaw:=atan2(-d.z,d.x)
		var outward:=d.cross(Vector3.UP).normalized()
		if outward.dot((a+b)*.5-anchor)<0:outward=-outward
		var k:=str(a)+str(b)
		if done.has(k):continue
		done[k]=true
		var h:=c.y-a.y
		var off:=outward*.08
		place("fieldstone",beam(a+off+Vector3.UP*.21,b+off+Vector3.UP*.21,.19,.37))
		place("fascia",beam(a+off+Vector3.UP*(h-.17),b+off+Vector3.UP*(h-.17),.16,.19))
		if cottage or farm:
			for point in [a,b]:
				box_detail("trim",point+off+Vector3.UP*h*.5,face_yaw,Vector3(.20,h,.24))
			if style.frame:
				for j in range(1,clampi(int(length/2.5),1,12)):
					var p:=a.lerp(b,float(j)/clampi(int(length/2.5),1,12))
					var open:=false
					for detail in row.details:
						if detail[0]=="chimney":continue
						var q:=vec(detail[1]);q.y=p.y
						if p.distance_to(q)<.95:open=true
					if not open:
						box_detail("trim",p+off+Vector3.UP*h*.5,face_yaw,Vector3(.16,h,.19))
			if h>4.5:place("trim",beam(a+off+Vector3.UP*2.85,b+off+Vector3.UP*2.85,.22,.19))
			if style.frame and length>3.0 and h>2.65:
				for end in [0,1]:
					var corner:=a if end==0 else b
					var direction:=(b-a).normalized() if end==0 else (a-b).normalized()
					var u:=corner+off+Vector3.UP*(h-.25)+direction*.64
					var v:=corner+off+Vector3.UP*(h-.91)+direction*.05
					var available:=true
					for detail in row.details:
						if detail[0]!="chimney" and vec(detail[1]).distance_to((u+v)*.5)<.90:available=false
					if available:place("trim",beam(u,v,.16,.17))
	for detail in row.details:
		var p:=vec(detail[1])
		var angle:=float(detail[2])
		var side:=Basis(Vector3.UP,angle)
		var key:String=detail[0]
		if key=="chimney":
			place(key,Transform3D(side,p))
			chimney_positions.append(p+Vector3.UP*.98)
			box_detail("stonewall",p+Vector3.UP*.88,angle,Vector3(.78,.13,.78))
			continue
		# Both wall faces have the same decorated frame; the exterior is visible.
		for sign_value:float in [-1.0,1.0]:
			var face:=p+side*Vector3(0,0,.17*sign_value)
			var rot:=angle if sign_value>0 else angle+PI
			place(key,Transform3D(Basis(Vector3.UP,rot),face))
			var external:=((face-p).dot(p-anchor)>0)
			if key=="window":
				for x:float in ([-.67,.67] if style.shutters else []):
					box_detail(shutter_key,face+side*Vector3(x,0,0),angle,Vector3(.32,1.05,.14))
					for yy in [-.30,.30]:
						box_detail("iron",face+side*Vector3(x,yy,.08*sign_value),angle,Vector3(.31,.045,.045))
				box_detail("sill",face+side*Vector3(0,-.52,0),angle,Vector3(1.35,.13,.28))
				box_detail("trim",face+side*Vector3(0,.52,0),angle,Vector3(1.30,.12,.17))
				for x in [-.52,.52]:
					box_detail("fascia",face+side*Vector3(x,0,.03*sign_value),angle,Vector3(.08,1.10,.10))
				if cottage and external:
					box_detail("fascia",face+side*Vector3(0,.63,.03*sign_value),angle,Vector3(1.48,.10,.24))
					box_detail("trim",face+side*Vector3(0,.03,.10*sign_value),angle,Vector3(1.0,.045,.05))
					box_detail("trim",face+side*Vector3(0,.0,.10*sign_value),angle,Vector3(.045,.94,.05))
					var pot:=face+side*Vector3(0,-.64,.20*sign_value)
					box_detail("planter",pot,angle,Vector3(1.24,.25,.30))
					var flower:String=["rose","marigold","lavender","daisy"][variant%4]
					for x in [-.36,0.,.36]:
						place(flower,Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*.55),pot+side*Vector3(x,.13,0)))
			else:
				for x:float in [-.55,.55]:
					box_detail("trim",face+side*Vector3(x,0,0),angle,Vector3(.13,2.1,.15))
				box_detail("trim",face+Vector3.UP*.99,angle,Vector3(1.22,.16,.17))
				box_detail("step",face-Vector3.UP*.95,angle,Vector3(1.2,.17,.50))
				if cottage and external:
					box_detail("iron",face+side*Vector3(.31,-.02,.10*sign_value),angle,Vector3(.08,.20,.09))
					box_detail("sill",face+side*Vector3(0,-1.03,.36*sign_value),angle,Vector3(1.42,.16,.51))
					if style.hood:
						place("hood_"+str(style.cover),Transform3D(Basis(Vector3.UP,rot),face+Vector3.UP*1.12))
					else:
						var canopy:=face+side*Vector3(0,1.22,.30*sign_value)
						var slope_basis:=Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,.20*sign_value)
						place("roof_shakes",Transform3D(slope_basis.scaled_local(Vector3(1.65,.16,.85)),canopy))
					for x in [-.69,.69]:
						box_detail("trim",face+side*Vector3(x,.91,.19*sign_value),angle,Vector3(.13,.63,.40))
					var lamp:=face+side*Vector3(.84,.40,.22*sign_value)
					box_detail("iron",lamp+Vector3.UP*.18,angle,Vector3(.23,.08,.23))
					box_detail("glass_lantern",lamp,angle,Vector3(.14,.28,.14))
					box_detail("iron",lamp-Vector3.UP*.18,angle,Vector3(.20,.07,.20))

# Place one louvred opening in a verified band of timber gable infill.
func gable_vent(triangles:Array,anchor:Vector3):
	var low:=INF;var high:=-INF
	for tri in triangles:
		for v:Vector3 in tri:
			low=minf(low,v.y);high=maxf(high,v.y)
	if high-low<1.38:return
	var y:=lerpf(low,high,.43)
	var widest:=0.;var centre:=Vector3.ZERO
	var tangent:=Vector3.ZERO
	for tri in triangles:
		var cut:Array[Vector3]=[]
		for i in 3:
			var a:Vector3=tri[i];var b:Vector3=tri[(i+1)%3]
			if (a.y<=y and b.y>y) or (b.y<=y and a.y>y):
				cut.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
		if cut.size()!=2:continue
		var span:=cut[0].distance_to(cut[1])
		if span>widest:
			widest=span;centre=(cut[0]+cut[1])*.5;tangent=cut[0].direction_to(cut[1])
	if widest<2.1:return
	var normal:=tangent.cross(Vector3.UP).normalized()
	if normal.dot(centre-anchor)<0:normal=-normal
	var yaw:=atan2(normal.x,normal.z)
	centre+=normal*.044
	box_detail("iron",centre,yaw,Vector3(.58,.46,.075))
	for side in [-1,1]:
		box_detail("fascia",centre+tangent*side*.31,yaw,Vector3(.055,.54,.13))
	for bar in 4:
		box_detail("trim",centre+normal*.057+Vector3.UP*(-.16+.10*bar),yaw,Vector3(.58,.044,.075))
	box_detail("sill",centre-Vector3.UP*.25,yaw,Vector3(.72,.067,.19))

# Localised render batches with exact bounds, including shader-driven wind displacement.
# Camera frustum and far plane determine visibility, not player distance or a whole cell radius.
func batch(parent: Node3D,key: String,transforms: Array,origin:=Vector3.ZERO):
	if transforms.is_empty(): return
	var multi:=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.mesh=primitive(key)
	multi.instance_count=transforms.size()
	var local_box:=multi.mesh.get_aabb()
	var bounds:=AABB()
	for i in transforms.size():
		var local:Transform3D=transforms[i]
		local.origin-=origin
		multi.set_instance_transform(i,local)
		var box:AABB=local*local_box
		bounds=box if i==0 else bounds.merge(box)
	multi.custom_aabb=bounds.grow(1.0)
	var node:=MultiMeshInstance3D.new()
	node.position=origin
	node.multimesh=multi
	node.set_meta("kind",key)
	parent.add_child(node)
	batches.append(node)
	if key in V5.TREES:
		tree_batches.append(node)
		tree_centers.append(origin+multi.custom_aabb.get_center())
		tree_detail.append(1)
	adjust_batch(node)

func adjust_batch(node:MultiMeshInstance3D):
	var key:String=node.get_meta("kind")
	var small:=key in ["fern","rock","flower","garden_flower","garden_bush","shrub","garden_crop","garden_bed","reeds","cattail","meadow_tall","mushroom","deadwood","barrel","garden_pot"] or key in V5.FLOWERS or key in V5.SHRUBS or key in V6.PLANTS or key in V6.PROPS
	# Structural details, crops and props are never dropped by a quality preset.
	node.visibility_range_begin=0.0
	node.visibility_range_end=0.0
	node.multimesh.visible_instance_count=-1
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if small or quality==0 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func set_quality(value:int):
	if quality==clampi(value,0,2):return
	quality=clampi(value,0,2)
	lod_timer=0.
	for node in batches:
		if is_instance_valid(node): adjust_batch(node)

func plant(row:Array):
	var p:=vec(row[1])
	var size:float=row[2]
	var angle:float=row[3] if row.size()>3 else fmod(absf(p.x*7.31+p.z*2.73),TAU)
	var basis:=Basis(Vector3.UP,angle).scaled(Vector3.ONE*size)
	var kind:String=row[0]
	if kind=="garden_bed":
		place(kind,Transform3D(basis,p+Vector3.UP*.075))
		for q:float in [-1.,1.]:
			box_detail("trim",p+basis*Vector3(0,.13,q*.64),angle,Vector3(2.55,.19,.12))
			box_detail("trim",p+basis*Vector3(q*1.25,.13,0),angle,Vector3(.12,.19,1.35))
	elif kind in V5.TREES:
		var tall:=1.18 if kind in ["birch","spruce","fir","alder"] else (.85 if kind in ["apple","cherry","willow"] else 1.0)
		var trunk_key:="birch_trunk" if kind=="birch" else ("dark_trunk" if kind in V5.EVERGREEN else "trunk")
		var trunk_basis:=basis.scaled_local(Vector3(.76 if kind=="birch" else 1.0,tall,1.0))
		place(trunk_key,Transform3D(trunk_basis,p+Vector3.UP*1.5*size*tall))
		place(kind,Transform3D(basis.scaled_local(Vector3(1.0,tall,1.0)),p+Vector3.UP*(3.25 if kind in ["spruce","fir"] else 3.75)*size*tall))
	elif kind in ["tree","oak","pine"]:
		if kind=="tree": kind="pine" if fmod(absf(p.x*5.7+p.z),10.)<3.6 else "oak"
		place("trunk",Transform3D(basis,p+Vector3.UP*1.5*size))
		place("pine" if kind=="pine" else "tree",Transform3D(basis,p+Vector3.UP*(3.25 if kind=="pine" else 4.1)*size))
	else:
		place(kind,Transform3D(basis,p+Vector3.UP*(.60 if kind in ["garden_bush","shrub"] else (.29 if kind=="garden_crop" else .0))*size))

func beam(a: Vector3,b: Vector3,width: float,height: float) -> Transform3D:
	var basis:=Basis.looking_at((b-a).normalized()).scaled_local(Vector3(width,height,a.distance_to(b)+.02))
	return Transform3D(basis,(a+b)*.5)

func lines(fences: Array,bridges: Array,fence_layer: Node3D,road_layer: Node3D):
	var rails:=[]
	for pair in fences:
		var a:=vec(pair[0])
		var b:=vec(pair[1])
		if a.distance_to(b)<.01: continue
		rails.append(beam(a+Vector3.UP*.8,b+Vector3.UP*.8,.12,.19))
		fence_collision(a,b,fence_layer)
		rails.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.15,1.15,.15)),a+Vector3.UP*.55))
	batch(fence_layer,"fence",rails)
	for deck in bridges:
		crossing(road_layer,deck[1],deck[0])

# One continuous surface. Consecutive spans share a transverse edge at bends.
func crossing(parent,rows,width):
	var road=width>4.
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sections=[]
	for i in rows.size():
		var p=vec(rows[i])+Vector3.UP*.1
		var forward=(vec(rows[mini(i+1,rows.size()-1)])-vec(rows[maxi(0,i-1)])).slide(Vector3.UP).normalized()
		var side=forward.cross(Vector3.UP)
		sections.append([p,side])
		for sign_side in [-1,1]:
			var post=p+side*(width*.5-.09)*sign_side
			box_detail("iron",post+Vector3.UP*.48,0,Vector3(.1,1.,.1))
			box_detail("bridge",post+Vector3.UP*.11,0,Vector3(.2,.22,.2))
			box_detail("cream",post+Vector3.UP*.9,0,Vector3(.115,.12,.115))
		if i==0 or i==rows.size()-1:
			var end=p+forward*(.28 if i==0 else -.28)
			var depth=3.85 if road else 1.65
			place("stonewall",beam(end-side*width*.5-Vector3.UP*depth*.5,end+side*width*.5-Vector3.UP*depth*.5,.48,depth))
		if not i:continue
		var start=sections[i-1][0]
		var normal=sections[i-1][1]
		var l=start-normal*width*.5
		var r=start+normal*width*.5
		var a=p-side*width*.5
		var b=p+side*width*.5
		# Clockwise in Godot when viewed from above.
		Art.triangle(mesh,l,a,r,Color.WHITE)
		Art.triangle(mesh,a,b,r,Color.WHITE)
		if road and i%3==2:
			place("white",beam(start+Vector3.UP*.012,p+Vector3.UP*.012,.082,.016))
		for sign_side in [-1,1]:
			var u=start+normal*(width*.5-.09)*sign_side
			var v=p+side*(width*.5-.09)*sign_side
			place("bridge",beam(u-Vector3.UP*.18,v-Vector3.UP*.18,.29,.48))
			place("iron",beam(u-Vector3.UP*.39,v-Vector3.UP*.39,.22,.14))
			fence_collision(u,v,parent)
			for height in [.42,.96]:
				place("shutter_blue" if road else "shutter",beam(u+Vector3.UP*height,v+Vector3.UP*height,.1,.092))
			if road:
				var inward=sign_side*.24
				place("white",beam(u-normal*inward+Vector3.UP*.012,v-side*inward+Vector3.UP*.012,.087,.015))
		place("bridge",beam(start-Vector3.UP*.18,p-Vector3.UP*.18,width-.12,.283))
	mesh.generate_normals()
	var obj=MeshInstance3D.new()
	obj.mesh=mesh.commit()
	obj.material_override=mat("iron" if road else "bridge")
	parent.add_child(obj)
	obj.create_trimesh_collision()
	flush(parent)

func drains(rows: Array,parent: Node3D):
	for row in rows:
		var culvert:=Node3D.new()
		culvert.set_meta("geo_id",row.id)
		parent.add_child(culvert)
		for pair in row.ends:
			var a:=vec(pair[0])
			var b:=vec(pair[1])
			var dir:=(b-a).slide(Vector3.UP).normalized()
			if dir.length_squared()<.5: continue
			var side:=dir.cross(Vector3.UP)
			if row.id in ["w195420740","w195420741"]:
				var levels=[332.64,332.5] if row.id=="w195420740" else [317.1935,317.12]
				a.y=levels[row.ends.find(pair)]
				place("iron",beam(a-side*.97+Vector3.UP*.43,a+side*.97+Vector3.UP*.43,.14,1.08))
				for k in [-1,1]:
					var wall=a+side*k*1.08
					place("stonewall",beam(wall-dir*.82+side*k*.23,wall+dir*.48,.44,1.88))
					place("bridge",beam(wall-dir*.82+side*k*.23+Vector3.UP*.96,wall+dir*.48+Vector3.UP*.96,.49,.18))
				place("stonewall",beam(a-side*1.43+Vector3.UP*1.14,a+side*1.43+Vector3.UP*1.14,.91,.53))
				flush(culvert)
				continue
			# Three concrete pieces leave the water opening visible.
			for offset in [-.63,.63,0.0]:
				var piece:=MeshInstance3D.new()
				piece.mesh=primitive("bridge")
				var top:bool=offset==0.0
				piece.transform=beam(a+side*offset+Vector3.UP*(.72 if top else .29),a+side*offset+dir*.6+Vector3.UP*(.72 if top else .29),1.48 if top else .22,.2 if top else .86)
				culvert.add_child(piece)

func garden_fences(rows:Array,parent:Node3D):
	for row in rows:
		var a:=vec(row[0]);var b:=vec(row[1]);var style:int=row[2]
		var key:String=["trim","shutter_cream","shutter_blue"][style]
		var length:=a.distance_to(b)
		if length<.1:continue
		fence_collision(a,b,parent)
		for y in [.34,.75]:place(key,beam(a+Vector3.UP*y,b+Vector3.UP*y,.09,.11))
		var count:=maxi(2,ceili(length/.48))
		for i in range(count+1):
			var p:=a.lerp(b,float(i)/count)
			var thick:=i==0 or i==count
			box_detail(key,p+Vector3.UP*(.53 if thick else .47),0.,Vector3(.16 if thick else .10,1.06 if thick else .94,.16 if thick else .10))
	flush(parent)

# Segment-by-segment barrier; preserves the two genuine gaps at each garden entrance.
# Subdivision follows elevation rather than using a single floating box across a slope.
func fence_collision(a:Vector3,b:Vector3,parent:Node3D):
	var flat:=Vector3(b.x-a.x,0,b.z-a.z)
	var length:=flat.length()
	if length<.05:return
	var ground_delta:=b.y-a.y
	var body:=StaticBody3D.new()
	body.name="FenceBarrier"
	body.set_meta("fence_collision",true)
	body.collision_layer=1
	body.collision_mask=0
	parent.add_child(body)
	var count:=maxi(1,ceili(length/1.5))
	for i in count:
		var p:=a.lerp(b,float(i)/count)
		var q:=a.lerp(b,float(i+1)/count)
		var shape:=CollisionShape3D.new()
		var box:=BoxShape3D.new()
		box.size=Vector3(.22,1.12+absf(ground_delta)/count,length/count+.03)
		shape.shape=box
		shape.position=(p+q)*.5+Vector3.UP*.53
		shape.rotation.y=atan2(flat.x,flat.z)
		body.add_child(shape)

func village_lanterns(rows:Array,parent:Node3D):
	for row in rows:
		var p:=vec(row[1])
		box_detail("stonewall",p+Vector3.UP*.09,0,Vector3(.36,.18,.36))
		box_detail("trim",p+Vector3.UP*.62,0,Vector3(.12,1.14,.12))
		box_detail("iron",p+Vector3.UP*1.14,0,Vector3(.30,.09,.30))
		box_detail("glass_lantern",p+Vector3.UP*1.33,0,Vector3(.20,.29,.20))
		box_detail("iron",p+Vector3.UP*1.52,0,Vector3(.32,.09,.32))
	flush(parent)

# Keep silhouettes at every distance; detail mesh swaps with hysteresis instead of hiding.
func update_lod(dt:float,focus:Vector3,camera_position:Vector3):
	lod_timer-=dt
	if lod_timer>0.0:return
	lod_timer=.6
	var threshold:float=[130.,220.,340.][quality]
	var outer:=pow(threshold+35.,2)
	var inner:=pow(threshold-20.,2)
	var eye:=to_local(camera_position)
	var player_at:=to_local(focus)
	# Static groups never move within this parent. Query mesh resources only
	# for batches actually crossing a threshold, not every distant tree.
	for i in tree_centers.size():
		var p:=tree_centers[i]
		var d:=minf(p.distance_squared_to(player_at),p.distance_squared_to(eye))
		var full:=tree_detail[i]==1
		if (full and d<=outer) or (not full and d>=inner):continue
		var node:=tree_batches[i]
		var key:String=node.get_meta("kind")
		if full:
			if not tree_proxies.has(key):tree_proxies[key]=V7.tree_proxy(key,node.multimesh.mesh.get_aabb())
			node.multimesh.mesh=tree_proxies[key]
		else:node.multimesh.mesh=primitive(key)
		tree_detail[i]=0 if full else 1

func update_tree_collisions(actor:Vector3):
	var cell:=Vector2i(floori(actor.x/BATCH_SIZE),floori(actor.z/BATCH_SIZE))
	if cell==last_tree_cell:return
	last_tree_cell=cell
	var wanted:Dictionary={}
	if tree_collision_enabled:
		for z in range(-1,2):
			for x in range(-1,2):
				var key:=cell+Vector2i(x,z)
				if tree_positions.has(key):wanted[key]=true
	for key in tree_bodies.keys():
		if not wanted.has(key):
			var body:StaticBody3D=tree_bodies[key]
			remove_child(body);body.queue_free();tree_bodies.erase(key)
	for key in wanted:
		if tree_bodies.has(key):continue
		var body:=StaticBody3D.new();body.name="TreeColliders";body.collision_layer=1;body.collision_mask=0
		for t:Transform3D in tree_positions[key]:
			var cyl:=CylinderShape3D.new();var scale_factor:=t.basis.get_scale()
			cyl.radius=.23*maxf(scale_factor.x,scale_factor.z);cyl.height=3.0*scale_factor.y
			var part:=body.create_shape_owner(body)
			body.shape_owner_set_transform(part,Transform3D(Basis.IDENTITY,t.origin))
			body.shape_owner_add_shape(part,cyl)
		add_child(body)
		tree_bodies[key]=body

func set_tree_collision_enabled(value:bool):
	tree_collision_enabled=value;last_tree_cell=Vector2i(-999,-999)
