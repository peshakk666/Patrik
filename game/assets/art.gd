extends RefCounted

static func texture(key:String)->Texture2D:
	return load_texture("res://assets/materials/%s.png"%key)

static func load_texture(path:String)->Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	var image:=Image.load_from_file(path)
	if image==null or image.is_empty(): return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

static func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,tint:Color):
	if (b-a).cross(c-a).length_squared()<.000001: return
	for v in [a,b,c]:
		st.set_color(tint)
		st.add_vertex(v)

static func foliage(st:SurfaceTool,evergreen:=false,flowering:=false,rigid:=false)->ArrayMesh:
	st.generate_normals()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://assets/foliage.gdshader")
	material.set_shader_parameter("evergreen",evergreen)
	material.set_shader_parameter("flowering",flowering)
	material.set_shader_parameter("rigid",rigid)
	st.set_material(material)
	return st.commit()

static func crown(shrub:bool)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rng:=RandomNumberGenerator.new()
	rng.seed=729 if shrub else 891
	var lobes:=[Vector3(0,.82,0),Vector3(-.84,-.28,.22),Vector3(.80,-.12,.18),Vector3(.12,-.30,-.82),Vector3(.12,-.38,.75)]
	for lobe:Vector3 in lobes:
		var rings:Array=[]
		for level in 5:
			var ring:=PackedVector3Array()
			var angle:=level*PI/4
			for i in 8:
				var azimuth:=(i+.40*(level%2))*TAU/8
				var r:=sin(angle)*rng.randf_range(.85,1.08)
				var v:=Vector3(cos(azimuth)*r*1.30,cos(angle)*1.48,sin(azimuth)*r*1.30)+lobe
				ring.append(v*(Vector3(.51,.43,.51) if shrub else Vector3.ONE))
			rings.append(ring)
		for j in 4:
			for i in 8:
				var k:=(i+1)%8
				var shade:=Color("#a1c757").lerp(Color("#3d7737"),clampf(j*.17+rng.randf_range(0,.21),0,1))
				triangle(st,rings[j][i],rings[j+1][i],rings[j+1][k],shade)
				triangle(st,rings[j][i],rings[j+1][k],rings[j][k],shade.darkened(.05))
	return foliage(st)

static func pine()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for layer in 4:
		var y:=float(layer)*1.07-1.6
		var radius:=1.78-float(layer)*.34
		var top:=Vector3(0,y+2.35,0)
		for i in 9:
			var a:=(float(i)+float(layer)*.35)*TAU/9
			var b:=a+TAU/9
			var p:=Vector3(cos(a)*radius,y+sin(a*3.)*.09,sin(a)*radius)
			var q:=Vector3(cos(b)*radius,y+sin(b*3.)*.09,sin(b)*radius)
			var mid:=(p+q)*.5+Vector3.UP*.47
			var c:=Color("#37673d").lerp(Color("#789b4b"),float(layer)*.15+.15*sin(a))
			triangle(st,p,mid,top,c.lightened(.10))
			triangle(st,mid,q,top,c)
			triangle(st,p,q,mid,c.darkened(.17))
			triangle(st,p,Vector3(0,y+.04,0),q,c.darkened(.34))
	return foliage(st,true)

static func meadow_mesh()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in 12:
		var angle:=float(i)*2.39996
		var d:=Vector3(cos(angle),0,sin(angle))
		var side:=Vector3(-d.z,0,d.x)
		var root:=d*.16
		var height:=.25+float(i%5)*.09
		var mid:=root+Vector3.UP*height*.65+d*.08
		var tip:=root+Vector3.UP*height+d*.22
		var col:=Color(["578238","719b45","8cae49","739b3e"][i%4])
		triangle(st,root-side*.036,root+side*.036,mid+side*.023,col.darkened(.17))
		triangle(st,root-side*.036,mid+side*.023,mid-side*.023,col)
		triangle(st,mid-side*.023,mid+side*.023,tip,col.lightened(.20))
	st.generate_normals()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://assets/grass.gdshader")
	st.set_material(material)
	return st.commit()

static func undergrowth(kind:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	if kind=="fern":
		for i in 7:
			var angle:=float(i)*TAU/7
			var f:=Vector3(cos(angle),0,sin(angle))
			var side:=f.cross(Vector3.UP)
			for j in range(1,5):
				var t:=float(j)/5.
				var p:=f*t*.60+Vector3.UP*(sin(t*PI)*.33+.10)
				var q:=p+f*.14+Vector3.UP*.035
				triangle(st,p,p+side*(1.-t)*.24+f*.12,q,Color("#7da74a"))
				triangle(st,q,p-side*(1.-t)*.24+f*.12,p,Color("#4a873e"))
	elif kind=="rock":
		var base:=[Vector3(-.35,0,-.29),Vector3(.35,0,-.27),Vector3(.43,0,.24),Vector3(-.25,0,.37)]
		var top:=[Vector3(-.23,.29,-.18),Vector3(.15,.43,-.14),Vector3(.23,.27,.15),Vector3(-.16,.33,.21)]
		for i in 4:
			var j:=(i+1)%4
			triangle(st,base[i],top[j],top[i],Color("#8d8c77").lightened(float(i)*.055))
			triangle(st,base[i],base[j],top[j],Color("#777c68"))
		triangle(st,top[0],top[2],top[3],Color("#b7b49b"))
		triangle(st,top[0],top[1],top[2],Color("#a5a58d"))
		st.generate_normals()
		var m:=StandardMaterial3D.new()
		m.vertex_color_use_as_albedo=true
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
		st.set_material(m)
		return st.commit()
	else:
		for i in 5:
			var a:=float(i)*2.4
			var root:=Vector3(cos(a)*.23,0,sin(a)*.23)
			var top:=root+Vector3.UP*(.33+float(i%3)*.10)
			triangle(st,root-Vector3.RIGHT*.02,root+Vector3.RIGHT*.02,top,Color("#568742"))
			triangle(st,root-Vector3.BACK*.02,root+Vector3.BACK*.02,top,Color("#568742"))
			var c:=Color("#e9b64d") if i%2==0 else Color("#d58379")
			if kind=="garden_flower": c=Color("#d4779a") if i%2==0 else Color("#e9d088")
			for k in 5:
				var b:=float(k)*TAU/5.
				var d:=b+.55
				triangle(st,top,top+Vector3(cos(b)*.09,.025,sin(b)*.09),top+Vector3(cos(d)*.10,.025,sin(d)*.10),c)
				triangle(st,top,top+Vector3(cos(b)*.09,-.025,sin(b)*.09),top+Vector3(cos(d)*.10,-.025,sin(d)*.10),c)
	return foliage(st)
