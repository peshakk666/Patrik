extends RefCounted
const Art=preload("res://assets/art.gd")
const TREES=["oak","beech","birch","maple","linden","spruce","fir","scots_pine","willow","alder","apple","cherry","rowan"]
const EVERGREEN=["spruce","fir","scots_pine","juniper"]
const FLOWERS={"daisy":"fff4d5","poppy":"ed5040","cornflower":"577de7","lavender":"a08bd6","foxglove":"d879b2","lupin":"7768c8","sunflower":"f4c747","marigold":"f18e30","rose":"df668a","bluebell":"799be5","anemone":"ece1cb","iris":"a66ecb","water_lily":"f9b9d1"}
const SHRUBS={"hazel":"85a747","juniper":"427b62","berry":"56834a","rose_bush":"558b49","heather":"9a6f91","cabbage":"9abf87","pumpkin":"e59a32"}
const TREE_COLORS={"oak":"73a244","beech":"85ac54","birch":"a7c660","maple":"8ab64e","linden":"92bb54","spruce":"396b46","fir":"50805c","scots_pine":"63844a","willow":"9eb962","alder":"5c9258","apple":"86b34a","cherry":"a0ba6c","rowan":"91ac4a"}
static func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,col:Color):
	Art.triangle(st,a,b,c,col)
static func blob(st:SurfaceTool,p:Vector3,r:Vector3,col:Color,seed:int,levels:=4,sides:=7):
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed
	var rings:Array[PackedVector3Array]=[]
	for j in range(levels+1):
		var ring:=PackedVector3Array()
		var t:=float(j)*PI/levels
		for i in sides:
			var a:=(float(i)+float(j%2)*.38)*TAU/sides
			var f:=rng.randf_range(.88,1.10)
			ring.append(p+Vector3(cos(a)*sin(t)*r.x*f,cos(t)*r.y,sin(a)*sin(t)*r.z*f))
		rings.append(ring)
	for j in levels:
		for i in sides:
			var k:=(i+1)%sides
			var c:=col.darkened(float(j)/levels*.23).lightened(rng.randf_range(0,.15))
			tri(st,rings[j][i],rings[j+1][i],rings[j+1][k],c)
			tri(st,rings[j][i],rings[j+1][k],rings[j][k],c.darkened(.04))
static func stalk(st:SurfaceTool,a:Vector3,b:Vector3,width:float,c:Color):
	var dir:=(b-a).normalized()
	var u:=dir.cross(Vector3.RIGHT).normalized()*width
	if u.length_squared()<.00001: u=Vector3.BACK*width
	var v:=dir.cross(u).normalized()*width
	for side in [u,v]:
		tri(st,a-side,a+side,b+side*.4,c)
		tri(st,a-side,b+side*.4,b-side*.4,c.lightened(.1))
static func leaf(st:SurfaceTool,a:Vector3,b:Vector3,w:float,c:Color):
	var mid:=(a+b)*.5
	var side:=(b-a).cross(Vector3.UP).normalized()*w
	if side.length_squared()<.000001:side=Vector3.RIGHT*w
	tri(st,a,mid+side,b,c)
	tri(st,a,b,mid-side,c.darkened(.14))
static func tree(kind:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var c:=Color(TREE_COLORS[kind])
	if kind in ["spruce","fir","scots_pine"]:
		var count:=5 if kind=="fir" else 6
		if kind=="scots_pine":
			for i in 5:
				var a:=i*TAU/5.0
				blob(st,Vector3(cos(a)*.95,.65+sin(a*3.0)*.35,sin(a)*.95),Vector3(1.05,.82,1.0),c,82+i)
			blob(st,Vector3.UP*1.35,Vector3(1.3,1.0,1.25),c.lightened(.08),92)
		else:
			for j in count:
				var y:=float(j)*.76-1.6
				var radius:=(1.87 if kind=="spruce" else 1.64)*(1.0-float(j)/float(count+1))
				var top:=Vector3(0,y+1.9,0)
				for i in 9:
					var a:=(float(i)+float(j)*.38)*TAU/9.0
					var b:=a+TAU/9.0
					var p:=Vector3(cos(a)*radius,y+sin(a*3.0)*.16,sin(a)*radius)
					var q:=Vector3(cos(b)*radius,y+sin(b*3.0)*.16,sin(b)*radius)
					var mid:=(p+q)*.54+Vector3.UP*.38
					tri(st,p,mid,top,c.lightened(j*.035))
					tri(st,mid,q,top,c.lightened(.06+j*.03))
					tri(st,p,q,mid,c.darkened(.22))
					tri(st,p,Vector3(0,y-.06,0),q,c.darkened(.34))
	else:
		var profile:=Vector3(1.25,1.23,1.25)
		if kind in ["birch","alder","rowan"]:profile=Vector3(.80,1.65,.80)
		if kind in ["apple","cherry","willow"]:profile=Vector3(1.45,.90,1.45)
		if kind=="linden":profile=Vector3(1.0,1.5,1.0)
		for i in 6:
			var a:=float(i)*TAU/5.0
			var p:=Vector3(cos(a)*.88,-.25+sin(a*3.0)*.23,sin(a)*.88) if i<5 else Vector3.UP*.92
			blob(st,p*profile,profile*(.83 if i<5 else 1.0),c.lightened(.035*float(i%3)),int(kind.hash())+i)
			if kind=="willow" and i<5:
				blob(st,p*profile-Vector3.UP*.75,Vector3(.47,1.4,.51),c.darkened(.14),530+i,4,6)
			if kind in ["apple","cherry","rowan"] and i<5:
				for j in 3:
					var fruit:=p*profile+Vector3(cos(a+j)*.58,-.64+j*.29,sin(a+j)*.59)
					blob(st,fruit,Vector3.ONE*.15,Color("d76645") if kind!="cherry" else Color("bd435e"),i*5+j,3,5)
	var result:=Art.foliage(st,kind in EVERGREEN)
	var material:ShaderMaterial=result.surface_get_material(0)
	material.set_shader_parameter("tree_crown",true)
	return result
static func flower_head(st:SurfaceTool,p:Vector3,r:float,c:Color,n:int):
	for i in n:
		var a:=float(i)*TAU/n
		var f:=Vector3(cos(a),0,sin(a))
		var v:=Vector3(-f.z,0,f.x)
		var a0:=p+f*r*.22
		var b:=p+f*r*.65+v*r*.36+Vector3.UP*r*.18
		var d:=p+f*r*.65-v*r*.36+Vector3.UP*r*.18
		var tip:=p+f*r+Vector3.UP*r*.28
		tri(st,a0,b,tip,c)
		tri(st,a0,tip,d,c.lightened(.1))
	blob(st,p+Vector3.UP*.015,Vector3(r*.29,r*.13,r*.29),Color("5d492b") if n>=10 else Color("e8b844"),8,3,6)
static func plant(kind:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var green:=Color("668d42")
	if kind in FLOWERS:
		var c:=Color(FLOWERS[kind])
		if kind=="water_lily":
			for i in 3:
				var a:=i*TAU/3.0
				blob(st,Vector3(cos(a)*.25,.04,sin(a)*.25),Vector3(.30,.025,.25),Color("537f50"),i,3,8)
			flower_head(st,Vector3.UP*.12,.25,c,10)
		else:
			var tall:=kind in ["lavender","foxglove","lupin","sunflower","iris"]
			for i in (3 if tall else 4):
				var a:=i*2.39996
				var root:=Vector3(cos(a)*.18,0,sin(a)*.18)
				var top:=root+Vector3.UP*((.73 if tall else .30)+float(i%3)*.10)
				if kind=="sunflower":top.y+=.53
				stalk(st,root,top,.019,green)
				for j in 2:
					var p:=root.lerp(top,.22+j*.21)
					leaf(st,p,p+Vector3(cos(a+j*PI)*.22,.11,sin(a+j*PI)*.22),.075,green.lightened(.12))
				if kind in ["lavender","foxglove","lupin"]:
					for j in 5:
						blob(st,top-Vector3.UP*j*.072+Vector3(cos(j*2.4)*.045,0,sin(j*2.4)*.045),Vector3(.075,.055,.075)*(1.0+j*.08),c.lightened(.028*j),i+j,3,5)
				else:flower_head(st,top,.23 if kind=="sunflower" else (.14 if kind in ["rose","poppy","iris"] else .105),c,12 if kind in ["sunflower","daisy"] else 6)
	elif kind in SHRUBS:
		var c:=Color(SHRUBS[kind])
		for i in 5:
			var a:=i*TAU/5.0
			var p:=Vector3(cos(a)*.27,.30+float(i%2)*.16,sin(a)*.27)
			if kind=="pumpkin":p.y=.21
			blob(st,p,Vector3(.32,.33 if kind!="pumpkin" else .22,.31),c,i+80,3,7)
			if kind in ["berry","rose_bush","heather"]:
				flower_head(st,p+Vector3.UP*.28,.08,Color("e76f91") if kind=="rose_bush" else Color("b66caa"),5)
	elif kind in ["reeds","cattail","meadow_tall"]:
		for i in 7:
			var a:=i*2.39996
			var p:=Vector3(cos(a)*.23,0,sin(a)*.23)
			var q:=p+Vector3(cos(a)*.18,.85+float(i%3)*.22,sin(a)*.18)
			stalk(st,p,q,.028,green)
			leaf(st,p+Vector3.UP*.23,q*.8,.065,green.lightened(.12))
			if kind=="cattail":blob(st,q,Vector3(.045,.15,.045),Color("78503a"),i,3,6)
			if kind=="meadow_tall":blob(st,q,Vector3(.05,.13,.05),Color("d0bf79"),i,3,5)
	elif kind=="mushroom":
		for i in 3:
			var p:=Vector3(cos(i*2.4)*.19,0,sin(i*2.4)*.19)
			var q:=p+Vector3.UP*(.20+i*.08)
			stalk(st,p,q,.047,Color("e3d6b1"))
			blob(st,q,Vector3(.16,.095,.16),Color("a7653f") if i!=1 else Color("d69252"),i,3,7)
	elif kind=="deadwood":
		blob(st,Vector3.UP*.17,Vector3(.78,.20,.27),Color("896846"),9,3,7)
		blob(st,Vector3(.21,.30,.05),Vector3(.34,.08,.23),Color("718a44"),18,3,6)
	else:
		# garden container with contrasting rim, not a rescaled bush.
		var c:=Color("a66a42") if kind=="garden_pot" else Color("997044")
		for i in 10:
			var a:=i*TAU/10.0
			var b:=a+TAU/10.0
			var p:=Vector3(cos(a)*.24,.0,sin(a)*.24)
			var q:=Vector3(cos(b)*.24,.0,sin(b)*.24)
			var t:=Vector3(cos(a)*.32,.61,sin(a)*.32)
			var u:=Vector3(cos(b)*.32,.61,sin(b)*.32)
			tri(st,p,q,t,c.lightened(float(i%3)*.09));tri(st,q,u,t,c)
			tri(st,t,u,Vector3.UP*.61,Color("61513a"))
			for y in [.12,.51]:
				var r:float=.26+float(y)*.13
				var v:=Vector3(cos(a)*r,y,sin(a)*r)
				var w:=Vector3(cos(b)*r,y,sin(b)*r)
				tri(st,v,w,v+Vector3.UP*.055,Color("574e43"));tri(st,w,w+Vector3.UP*.055,v+Vector3.UP*.055,Color("574e43"))
		if kind=="garden_pot":flower_head(st,Vector3.UP*.76,.20,Color("e88b64"),7)
	return Art.foliage(st,kind in EVERGREEN,kind in FLOWERS or kind in ["heather","rose_bush"],kind in ["barrel","garden_pot","deadwood","mushroom"])
