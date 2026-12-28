extends RefCounted
const A=preload("res://assets/art.gd")
const B=preload("res://assets/v5_art.gd")
const PLANTS=["wood_fern","moss_tuft","wild_garlic","bramble","toadstool","fallen_branch","forest_grass","wild_grass","clover","buttercup","chamomile","yarrow","tomato","carrot","lettuce","hydrangea","hollyhock"]
const PROPS=["vegetable_bed","watering_can","crate","basket","woodpile","bench","cart","well","birdhouse","beehive","laundry","bicycle"]
static func box(st:SurfaceTool,p:Vector3,s:Vector3,c:Color):
	var a:=p-s*.5
	var b:=p+s*.5
	var v:=[Vector3(a.x,a.y,a.z),Vector3(b.x,a.y,a.z),Vector3(b.x,b.y,a.z),Vector3(a.x,b.y,a.z),Vector3(a.x,a.y,b.z),Vector3(b.x,a.y,b.z),Vector3(b.x,b.y,b.z),Vector3(a.x,b.y,b.z)]
	for f in [[0,1,2,3],[5,4,7,6],[4,0,3,7],[1,5,6,2],[3,2,6,7],[4,5,1,0]]:
		A.triangle(st,v[f[0]],v[f[1]],v[f[2]],c)
		A.triangle(st,v[f[0]],v[f[2]],v[f[3]],c.lightened(.07))
static func cylinder(st:SurfaceTool,a:Vector3,b:Vector3,r:float,c:Color,sides:=8):
	var axis:=(b-a).normalized()
	var u:=axis.cross(Vector3.RIGHT).normalized()
	if u.length_squared()<.01:u=axis.cross(Vector3.UP).normalized()
	var v:=axis.cross(u)
	for i in sides:
		var p:=(u*cos(i*TAU/sides)+v*sin(i*TAU/sides))*r
		var q:=(u*cos((i+1)*TAU/sides)+v*sin((i+1)*TAU/sides))*r
		A.triangle(st,a+p,a+q,b+q,c.lightened(.025*(i%3)))
		A.triangle(st,a+p,b+q,b+p,c)
		A.triangle(st,a,a+q,a+p,c.darkened(.13))
		A.triangle(st,b,b+p,b+q,c.lightened(.12))
static func plant(k:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var green:=Color("658d43")
	if k in ["forest_grass","wild_grass","wood_fern"]:
		for i in 12:
			var a:=i*2.39996
			var d:=Vector3(cos(a),0,sin(a))
			var s:=Vector3(-d.z,0,d.x)
			var h:=.28+.07*(i%5)
			var root:=d*.12
			var mid:=root+d*.14+Vector3.UP*h*.65
			var tip:=root+d*.35+Vector3.UP*h
			if k=="wood_fern":
				B.stalk(st,root,mid,.012,green)
				B.stalk(st,mid,tip,.009,green)
				for j in range(1,7):
					var t:=float(j)/7.0
					var p:=root.lerp(tip,t)+Vector3.UP*sin(t*PI)*.10
					for sign_value in [-1.,1.]:B.leaf(st,p,p+s*sign_value*(.20*(1.-t)+.03)+d*.10,.038,green.lightened(.05*(j%3)))
			else:
				A.triangle(st,root-s*.034,root+s*.034,mid+s*.024,green.darkened(.16))
				A.triangle(st,root-s*.034,mid+s*.024,mid-s*.024,green)
				A.triangle(st,mid-s*.024,mid+s*.024,tip,green.lightened(.19))
	elif k in ["tomato","carrot","lettuce"]:
		if k=="tomato":
			for i in 3:
				var a:=i*TAU/3.
				var r:=Vector3(cos(a)*.12,0,sin(a)*.12)
				B.stalk(st,r,r+Vector3.UP*.95,.023,green)
				for j in 4:
					var p:=r+Vector3.UP*(.20+j*.17)
					var q:=p+Vector3(cos(a+j)*.22,.045,sin(a+j)*.22)
					B.leaf(st,p,q,.10,green.lightened(.07))
					if j>0:B.blob(st,q-Vector3.UP*.08,Vector3.ONE*.083,Color("d94b32"),i*7+j,3,6)
			cylinder(st,Vector3(.06,0,.03),Vector3(.06,1.22,.03),.022,Color("a38b5c"),5)
		elif k=="carrot":
			B.blob(st,Vector3.UP*.06,Vector3(.08,.09,.08),Color("e18b38"),3,3,6)
			for i in 7:
				var a:=i*2.4
				B.leaf(st,Vector3.UP*.06,Vector3(cos(a)*.19,.28+i%3*.045,sin(a)*.19),.035,green)
		else:
			for i in 12:
				var a:=i*2.4
				B.leaf(st,Vector3.UP*.07,Vector3(cos(a)*.32,.16+i%3*.07,sin(a)*.32),.14,green.lightened(.04*(i%4)))
			B.blob(st,Vector3.UP*.20,Vector3(.16,.15,.16),Color("b0c97a"),6,3,7)
	elif k in ["moss_tuft","fallen_branch","toadstool","bramble"]:
		if k=="fallen_branch":
			cylinder(st,Vector3(-.55,.12,-.22),Vector3(.52,.19,.23),.10,Color("795333"))
			cylinder(st,Vector3(.0,.15,0),Vector3(.24,.45,-.36),.045,Color("876448"))
		elif k=="toadstool":
			for i in 3:
				var p:=Vector3(cos(i*2.4)*.23,0,sin(i*2.4)*.23)
				var q:=p+Vector3.UP*(.18+i*.06)
				cylinder(st,p,q,.042,Color("e7d8b8"),6)
				B.blob(st,q,Vector3(.15,.085,.15),Color("c74c34"),i,3,8)
				for j in 4:B.blob(st,q+Vector3(cos(j*1.6)*.07,.06,sin(j*1.6)*.07),Vector3.ONE*.025,Color("f9e9c9"),j,2,4)
		else:
			for i in 6:
				var p:=Vector3(cos(i*2.4)*.23,.08 if k=="moss_tuft" else .22,sin(i*2.4)*.23)
				B.blob(st,p,Vector3(.22,.10 if k=="moss_tuft" else .25,.22),green.darkened(.07*(i%3)),i,3,6)
				if k=="bramble":B.blob(st,p+Vector3.UP*.19,Vector3.ONE*.046,Color("493752"),i,3,5)
	else:
		var c:=Color({"wild_garlic":"fff3d3","clover":"e0a1c4","buttercup":"f5ce42","chamomile":"fff7dc","yarrow":"e9ddc0","hydrangea":"9c9bd7","hollyhock":"dc7497"}.get(k,"fff0ce"))
		for i in (7 if k=="hydrangea" else 5):
			var a:=i*2.4
			var p:=Vector3(cos(a)*.18,0,sin(a)*.18)
			var q:=p+Vector3.UP*((.85 if k=="hollyhock" else .26)+.10*(i%3))
			B.stalk(st,p,q,.017,green)
			B.leaf(st,p+Vector3.UP*.07,p+Vector3(cos(a)*.23,.16,sin(a)*.23),.075,green)
			for j in (3 if k in ["hydrangea","hollyhock","yarrow"] else 1):B.flower_head(st,q+Vector3(cos(j*2.4)*.09,j*.045,sin(j*2.4)*.09),.095,c.lightened(j*.07),6)
	return A.foliage(st,false,k in ["clover","buttercup","chamomile","yarrow","hydrangea","hollyhock","wild_garlic","tomato"],k in ["fallen_branch","toadstool"])
static func crop(k:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in (6 if k=="corn" else 10):
		var p:=Vector3((i%3-1)*.32,0,(i/3.0-1.)*.32)
		var h:=(1.68 if k=="corn" else .77)+.12*sin(i*2.4)
		var q:=p+Vector3.UP*h
		var c:=Color("769843") if k=="corn" else Color("c4a34e")
		B.stalk(st,p,q,.026 if k=="corn" else .012,c)
		for j in (4 if k=="corn" else 2):
			var a:=i*2.4+j*PI
			var root:=p+Vector3.UP*h*(.24+j*.15)
			B.leaf(st,root,root+Vector3(cos(a)*(.46 if k=="corn" else .17),.20,sin(a)*(.46 if k=="corn" else .17)),.10 if k=="corn" else .028,c.lightened(.12))
		if k=="corn":B.blob(st,p+Vector3(.07,h*.65,0),Vector3(.065,.19,.075),Color("d8b843"),i,3,5)
		else:B.blob(st,q,Vector3(.043,.13,.043),Color("e1c477"),i,3,5)
	var result:=A.foliage(st,false,true)
	var mat:ShaderMaterial=result.surface_get_material(0)
	mat.set_shader_parameter("crop_kind",2 if k=="corn" else 1)
	return result
static func prop(k:String)->ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(-1)
	var wood:=Color("986d42");var dark:=Color("5b4735");var metal:=Color("657776")
	match k:
		"vegetable_bed":
			box(st,Vector3.UP*.035,Vector3(1.02,.07,3.8),Color("735439"))
			for x in [-.53,.53]:box(st,Vector3(x,.08,0),Vector3(.09,.16,3.88),wood)
			for z in [-1.90,1.90]:box(st,Vector3(0,.08,z),Vector3(1.06,.16,.09),wood)
			for z in range(12):box(st,Vector3(0,.08,-1.65+z*.30),Vector3(.89,.035,.15),Color("886343"))
		"crate","basket":
			box(st,Vector3.UP*.08,Vector3(.70,.16,.55),wood)
			for z in [-.25,.25]:
				for y in [.17,.31,.45]:box(st,Vector3(0,y,z),Vector3(.70,.11,.06),wood.lightened(y*.2))
			for x in [-.32,.32]:box(st,Vector3(x,.26,0),Vector3(.07,.45,.55),dark)
			if k=="basket":
				for i in 8:B.blob(st,Vector3(cos(i*2.4)*.22,.52,sin(i*2.4)*.16),Vector3.ONE*.09,Color("d6a245"),i,3,5)
		"woodpile":
			for y in range(3):
				for x in range(4-y):cylinder(st,Vector3((x-(3-y)*.5)*.24,.12+y*.21,-.37),Vector3((x-(3-y)*.5)*.24,.12+y*.21,.37),.125,wood.darkened(y*.05))
		"bench":
			for x in [-.59,.59]:box(st,Vector3(x,.24,0),Vector3(.12,.48,.40),dark)
			box(st,Vector3.UP*.49,Vector3(1.48,.13,.48),wood)
			box(st,Vector3(0,.82,.22),Vector3(1.48,.26,.09),wood)
		"cart":
			for x in [-.55,.55]:
				cylinder(st,Vector3(x-.045,.38,0),Vector3(x+.045,.38,0),.36,dark,12)
				cylinder(st,Vector3(x-.052,.38,0),Vector3(x+.052,.38,0),.10,metal,8)
			box(st,Vector3.UP*.57,Vector3(1.12,.18,.77),wood)
			for z in [-.35,.35]:box(st,Vector3(0,.79,z),Vector3(1.15,.35,.07),wood)
			for x in [-.34,.34]:box(st,Vector3(x,.53,-.90),Vector3(.09,.09,1.0),dark)
		"bicycle":
			var frame:=Color("527e76")
			for z in [-.53,.53]:
				var p:=Vector3(0,.35,z)
				for i in 12:
					var a:=i*TAU/12.
					var b:=(i+1)*TAU/12.
					var u:=p+Vector3(0,cos(a)*.33,sin(a)*.33)
					var v:=p+Vector3(0,cos(b)*.33,sin(b)*.33)
					cylinder(st,u,v,.033,dark,5)
					if i%2==0:cylinder(st,p,u,.009,metal,4)
			var pedal:=Vector3(0,.36,0)
			var seat:=Vector3(0,.86,.24)
			var bar:=Vector3(0,.90,-.35)
			for pair in [[pedal,seat],[pedal,bar],[seat,bar],[pedal,Vector3(0,.35,.53)],[seat,Vector3(0,.35,.53)],[bar,Vector3(0,.35,-.53)]]:cylinder(st,pair[0],pair[1],.028,frame,6)
			box(st,seat+Vector3.UP*.04,Vector3(.17,.065,.22),dark)
			cylinder(st,bar+Vector3(-.20,.12,0),bar+Vector3(.20,.12,0),.025,metal)
		"well":
			for i in 10:
				var a:=i*TAU/10.
				B.blob(st,Vector3(cos(a)*.46,.22,sin(a)*.46),Vector3(.19,.28,.19),Color("a59e87"),i,3,6)
			for x in [-.49,.49]:box(st,Vector3(x,.93,0),Vector3(.13,1.86,.13),wood)
			box(st,Vector3.UP*1.80,Vector3(1.26,.15,.89),Color("b36b48"))
		"beehive":
			for x in [-.23,.23]:box(st,Vector3(x,.18,0),Vector3(.08,.36,.48),dark)
			for j in 3:
				box(st,Vector3(0,.47+j*.21,0),Vector3(.61,.20,.53),Color("d5b66b").lightened(j*.035))
				box(st,Vector3(0,.47+j*.21,-.276),Vector3(.20,.045,.02),dark)
			box(st,Vector3.UP*1.03,Vector3(.71,.14,.62),Color("aa6e42"))
		"birdhouse":
			box(st,Vector3.UP*.55,Vector3(.13,1.1,.13),dark)
			box(st,Vector3.UP*1.15,Vector3(.44,.48,.40),Color("d7ac62"))
			box(st,Vector3.UP*1.43,Vector3(.56,.13,.52),wood)
			box(st,Vector3(0,1.18,-.21),Vector3(.15,.14,.02),dark)
		"laundry":
			for x in [-.65,.65]:box(st,Vector3(x,.84,0),Vector3(.08,1.68,.08),wood)
			B.stalk(st,Vector3(-.65,1.48,0),Vector3(.65,1.48,0),.018,dark)
			for i in 3:box(st,Vector3(-.42+i*.42,1.24,0),Vector3(.32,.43,.035),Color(["e6d9bb","9dbdc3","d9a09a"][i]))
		_:
			B.blob(st,Vector3.UP*.22,Vector3(.26,.26,.20),metal,3,3,8)
			cylinder(st,Vector3(.19,.23,0),Vector3(.48,.43,0),.045,metal)
			cylinder(st,Vector3(-.22,.25,0),Vector3(-.27,.48,0),.035,metal)
			cylinder(st,Vector3(-.27,.48,0),Vector3(0,.49,0),.035,metal)
	var result:=A.foliage(st,false,false,true)
	if k=="laundry":
		var mat:ShaderMaterial=result.surface_get_material(0)
		mat.set_shader_parameter("cloth",true)
	return result
