extends Node3D
const Art=preload("res://assets/v5_art.gd")
const CELL=36.
const FRUIT=["cf3027","d6df4a","ffbd47","ea4532"]
var paint=ShaderMaterial.new()
var types=[]
var patches={}
var nearby:Dictionary={}
var local_batches:Array[MultiMeshInstance3D]=[]
const FULL_RADIUS=[12.,17.,26.]
const MID_RADIUS=[29.,36.,56.]
const UPDATE_STEP=3.
var trunks={}
var village
var last=Vector2i(-200,-200)
var previous_quality=-1

static func twig(st,a,b,r,tip,tint,sides=6):
	var axis=a.direction_to(b)
	var x=axis.cross(Vector3.FORWARD).normalized()
	var y=axis.cross(x)
	for i in sides:
		var u=x*cos(TAU*i/sides)+y*sin(TAU*i/sides)
		var v=x*cos(TAU*(i+1)/sides)+y*sin(TAU*(i+1)/sides)
		var c=tint.darkened(.13*sin(3.*i))
		Art.tri(st,a+u*r,b+u*tip,b+v*tip,c)
		Art.tri(st,a+u*r,b+v*tip,a+v*r,c)
		Art.tri(st,b,b+v*tip,b+u*tip,c.lightened(.21))

static func tree(kind,low,middle:=false):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var old=kind>=2
	var bark=Color("694032") if old else Color("865437")
	var leaves=Color(["8cbd44","6b9f38","759339","638942"][kind])
	var radius=[.105,.157,.21,.23][kind]
	var spread=[.68,.93,1.16,1.08][kind]
	var neck=Vector3(-.14 if old else 0.,1.24,0.)
	var fork=Vector3(.19 if old else .035,1.77,0.)
	var base=Vector3(0,-.38,0)
	if low:
		twig(st,base,fork,radius,radius*.65,bark,4)
		Art.blob(st,Vector3(0,2.52,0),Vector3(spread*1.71,1.32,spread*1.58),leaves,kind,3,6)
	else:
		twig(st,base,neck,radius*1.15,radius,bark)
		twig(st,neck,fork,radius,radius*.76,bark)
		if old:
			Art.blob(st,neck+Vector3(0,0,radius*.95),Vector3(.085,.18,.04),Color("2a1e16"),3)
		twig(st,neck,neck+Vector3(-.43,.2,0),.11,.085,bark)
		for j in 6:
			var a=j*2.4+kind
			var out=Vector3(cos(a),0,sin(a))
			var elbow=fork+out*spread*.75+Vector3.UP*(.15+.12*(j%3))
			var tip=elbow+out*spread*.32+Vector3.UP*(.15 if old and j%2==0 else .46)
			if middle:
				twig(st,fork,tip,radius*.57,.038,bark,3)
				Art.blob(st,tip,Vector3(.88*spread,.76,.87*spread),leaves.lightened(.05*(j%3)),j+kind,3,6)
				Art.blob(st,tip+out*.82*spread+Vector3.UP*.29,Vector3.ONE*.15,Color("ff5128" if j%3 else "ffcf38"),j,2,4)
				Art.blob(st,tip+out*.79*spread-Vector3.UP*.36,Vector3.ONE*.14,Color(FRUIT[kind]),j,2,4)
				continue
			twig(st,fork,elbow,radius*.57,.069,bark,4)
			twig(st,elbow,tip,.071,.032,bark,4)
			Art.blob(st,tip,Vector3(.85*spread,.71,.83*spread),leaves.lightened(.05*(j%3)),j+kind,3,7)
			Art.blob(st,tip+out*.52+Vector3.UP*.1,Vector3(.4,.42,.49),leaves,j*4,3,6)
			var fruit=tip+out*.82*spread+Vector3.UP*.29
			Art.blob(st,fruit,Vector3(.126,.128,.132),Color("ff5128" if j%3 else "ffcf38"),j,3,5)
			for k in 3:
				var p=tip+out*spread*.79+out.cross(Vector3.UP)*(.26*(k-1))-Vector3.UP*(.34+.16*(k%2))
				var c=Color(FRUIT[(kind+int(j/3))%4])
				if kind==2 and k!=0:c=Color("dd5130")
				Art.blob(st,p,Vector3(.126,.13,.129),c,k+j*5,3,5)
				Art.leaf(st,p+Vector3.UP*.1,p+out*.175+Vector3.UP*.175,.06,leaves)
			Art.blob(st,out*(.66+.23*j)+Vector3.UP*.06,Vector3(.1,.085,.098),Color(FRUIT[kind]),j,2,5)
			for k in 5:
				var patch=tip+Vector3(cos(1.6*k+j)*.58,.44+.1*cos(k+j),sin(1.6*k+j)*.57)
				Art.blob(st,patch,Vector3(.32,.33,.32),leaves.lightened(.11),k+2,2,5)
			for k in 4:
				var foot=out*(.29+k*.2)
				if k==2 and j%2==0:
					Art.blob(st,foot+Vector3.UP*.18,Vector3(.046,.036,.047),Color("fff3dc"),j,2,4)
				Art.leaf(st,foot,foot+Vector3(.06,.17+.12*sin(j*k),.054),.043,leaves)
		Art.blob(st,Vector3(0,3.16,0),Vector3(1.05*spread,.78,1.05*spread),leaves.lightened(.095),kind,4,8)
	st.generate_normals()
	return st.commit()

func setup(host):
	village=host
	paint.shader=preload("res://lany/orchard.gdshader")
	paint.set_shader_parameter("dapples",preload("res://wild/lichen.png"))
	# Reuse twelve draw buffers while crossing rows. No per-tree scene nodes.
	for i in 4:
		types.append([tree(i,false),tree(i,false,true),tree(i,true)])
		for mesh in types[i]:
			var node:=MultiMeshInstance3D.new()
			node.multimesh=MultiMesh.new()
			node.multimesh.transform_format=MultiMesh.TRANSFORM_3D
			node.multimesh.mesh=mesh
			node.material_override=paint
			node.extra_cull_margin=.2
			node.hide()
			add_child(node)
			local_batches.append(node)
	var data=FileAccess.get_file_as_bytes("res://lany/trees.bin").decompress_dynamic(8000000,FileAccess.COMPRESSION_DEFLATE).to_float32_array()
	var grouped={}
	var obj=village.objects
	for i in range(0,data.size(),5):
		var p=Vector3(data[i],0,data[i+1])
		p.y=village.terrain.elevation(p)
		var kind=int(data[i+2])
		var scale_factor=data[i+3]
		var radius=[.105,.157,.21,.23][kind]*scale_factor
		var cell=Vector2i(floori(p.x/CELL),floori(p.z/CELL))
		if not grouped.has(cell):grouped[cell]=[[],[],[],[]]
		grouped[cell][kind].append(Transform3D(Basis(Vector3.UP,data[i+4]).scaled(Vector3.ONE*scale_factor),p))
		var key=Vector2i(floori(p.x/obj.BATCH_SIZE),floori(p.z/obj.BATCH_SIZE))
		if not obj.tree_positions.has(key):obj.tree_positions[key]=[]
		obj.tree_positions[key].append(Transform3D(Basis.IDENTITY.scaled(Vector3(radius/.23,.71,radius/.23)),p+Vector3.UP*.86))
		if not trunks.has(cell):trunks[cell]=[]
		trunks[cell].append(Vector3(p.x,radius,p.z))
	for cell in grouped:
		var origin=Vector3(cell.x*CELL,0,cell.y*CELL)
		var batch=[]
		for kind in 4:
			var rows=grouped[cell][kind]
			if rows.is_empty():continue
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=types[kind][2]
			mm.instance_count=rows.size()
			for i in rows.size():
				var t=rows[i]
				t.origin-=origin
				mm.set_instance_transform(i,t)
			var node=MultiMeshInstance3D.new()
			node.multimesh=mm
			node.material_override=paint
			node.position=origin
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(node)
			batch.append([node,kind,rows])
		patches[cell]=batch
	refresh(village.player.position)

func clear_at(p):
	var cell=Vector2i(floori(p.x/CELL),floori(p.y/CELL))
	for x in range(-1,2):
		for z in range(-1,2):
			for t in trunks.get(cell+Vector2i(x,z),[]):
				if p.distance_to(Vector2(t.x,t.z))<t.y+.42:return false
	return true

func refresh(p:Vector3):
	paint.set_shader_parameter("patrik",village.player.position-Vector3.UP*.35)
	var point:=Vector2(p.x,p.z)
	var step:=Vector2i((point/UPDATE_STEP).floor())
	var quality:int=village.quality
	if step==last and quality==previous_quality:return
	var mode=village.pilgrimage and village.get_parent().has_method("in_village")
	paint.set_shader_parameter("wind_gain",0. if mode and village.get_parent().veil.reduced() else 1.)
	if previous_quality!=quality:
		for batch in patches.values():
			for item in batch:item[0].visibility_range_end=245.+quality*140.
	previous_quality=quality
	last=step
	var center:=(Vector2(step)+Vector2(.5,.5))*UPDATE_STEP
	var full:float=FULL_RADIUS[quality]
	var mid:float=MID_RADIUS[quality]
	# Only visit cells intersecting the circle. The hidden static batch and
	# its temporary replacement are mutually exclusive, including on teleports.
	var next:={}
	var first:=Vector2i(((center-Vector2.ONE*mid)/CELL).floor())
	var end:=Vector2i(((center+Vector2.ONE*mid)/CELL).floor())
	for x in range(first.x,end.x+1):
		for z in range(first.y,end.y+1):
			var key:=Vector2i(x,z)
			if not patches.has(key):continue
			var corner:=Vector2(key)*CELL
			if center.distance_squared_to(center.clamp(corner,corner+Vector2.ONE*CELL))<=mid*mid:
				next[key]=true
	for key in nearby:
		if not next.has(key):
			for item in patches[key]:item[0].show()
	var groups:=[[],[],[],[],[],[],[],[],[],[],[],[]]
	for key in next:
		for item in patches[key]:
			item[0].hide()
			for tr:Transform3D in item[2]:
				var d:=Vector2(tr.origin.x,tr.origin.z).distance_squared_to(center)
				var level:=0 if d<=full*full else (1 if d<=mid*mid else 2)
				groups[item[1]*3+level].append(tr)
	nearby=next
	for i in local_batches.size():
		var node:=local_batches[i]
		var count:int=groups[i].size()
		node.visible=count>0
		if count==0:continue
		var mm:=node.multimesh
		if mm.instance_count<count:mm.instance_count=nearest_po2(count)
		mm.visible_instance_count=count
		var bounds:=mm.mesh.get_aabb()
		var box:=AABB()
		for j in count:
			var tr:Transform3D=groups[i][j]
			mm.set_instance_transform(j,tr)
			box=tr*bounds if j==0 else box.merge(tr*bounds)
		mm.custom_aabb=box.grow(.2)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if quality>0 and i%3!=2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
