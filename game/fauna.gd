extends Node3D
# Bounded local simulation. Routes are baked and checked against the map.
var routes:Array=[]
var active:Dictionary={}
var terrain
var quality:=1
var timer:=0.0
var materials:Dictionary={}
var shapes:Dictionary={}
var phases:Array[float]=[]
var distant:Dictionary={}
var proxy_index:Dictionary={}
var proxy_timer:=0.0
const Flora=preload("res://assets/v5_art.gd")
const Art=preload("res://assets/art.gd")
const SPEED={"roe_deer":1.35,"stag":1.2,"fox":1.5,"hare":1.55,"boar":.95,"cat":.65,"dog":1.25,"chicken":.48}
func setup(rows:Array,ground:Node3D):
	routes=rows
	terrain=ground
	for row in rows:phases.append(float(row.phase)*6.0)
	for kind in SPEED:
		var ids:Array=[]
		for i in rows.size():
			if rows[i].kind==kind:ids.append(i)
		if ids.is_empty():continue
		var multi:=MultiMesh.new();multi.transform_format=MultiMesh.TRANSFORM_3D;multi.mesh=proxy_model(kind);multi.instance_count=ids.size()
		multi.custom_aabb=AABB(Vector3(-905,285,-1355),Vector3(1810,150,2710))
		var node:=MultiMeshInstance3D.new();node.multimesh=multi;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node)
		distant[kind]=multi
		for j in ids.size():proxy_index[ids[j]]=j
		for j in ids.size():
			var i:int=ids[j];multi.set_instance_transform(j,Transform3D(Basis.IDENTITY,route_point(i)))
func material(c:Color)->StandardMaterial3D:
	if not materials.has(c):
		var m:=StandardMaterial3D.new()
		m.albedo_color=c;m.roughness=.91
		materials[c]=m
	return materials[c]
func part(parent:Node3D,p:Vector3,s:Vector3,c:Color,shape:="sphere")->MeshInstance3D:
	if not shapes.has(shape):
		if shape=="sphere":
			var mesh:=SphereMesh.new();mesh.radial_segments=9;mesh.rings=5;mesh.radius=.5;mesh.height=1.;shapes[shape]=mesh
		else:
			var cyl:=CylinderMesh.new();cyl.radial_segments=6;cyl.rings=0;cyl.top_radius=.0 if shape=="cone" else .5;cyl.bottom_radius=.5;cyl.height=1.;shapes[shape]=cyl
	var node:=MeshInstance3D.new();node.mesh=shapes[shape];node.material_override=material(c);node.position=p;node.scale=s;parent.add_child(node);return node
func rod(parent:Node3D,a:Vector3,b:Vector3,r:float,c:Color):
	var n:=part(parent,(a+b)*.5,Vector3(r,(b-a).length(),r),c,"cylinder")
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
func model(k:String)->Dictionary:
	var root:=Node3D.new();add_child(root)
	var body:=Node3D.new();root.add_child(body)
	var colors={"roe_deer":"a57549","stag":"946039","fox":"c46c33","hare":"a08d71","boar":"645045","cat":"c9a078","dog":"b38859","chicken":"dbb18b"}
	var c:=Color(colors[k]);var cream:=Color("e9d8b5");var dark:=Color("49372b")
	var deer:=k in ["roe_deer","stag"]
	var chicken:=k=="chicken"
	var small:=k in ["cat","hare","fox"]
	var h:=1.0 if deer else (.47 if small else (.40 if chicken else .67))
	var length:=1.05 if deer else (.55 if small else (.40 if chicken else .86))
	var width:=.38 if deer else (.24 if small else (.30 if chicken else .46))
	if k=="stag":h=1.30;length=1.43;width=.50
	if k=="hare":h=.30;length=.36;width=.23
	if k=="dog":h=.56;length=.68;width=.29
	part(body,Vector3(0,h,0),Vector3(width,h*.50,length),c)
	part(body,Vector3(0,h-.08,-length*.12),Vector3(width*.79,h*.28,length*.63),cream if k in ["fox","hare","cat"] else c.lightened(.13))
	var head:=Node3D.new();body.add_child(head);head.position=Vector3(0,h+(h*.37 if deer else .12),-length*.44)
	if deer:rod(body,Vector3(0,h,-length*.26),head.position,.26,c)
	part(head,Vector3.ZERO,Vector3(width*.70,.33 if deer else .23,.39 if deer else .26),c)
	part(head,Vector3(0,-.045,-.18 if deer else -.115),Vector3(width*.47,.15,.25 if deer else .16),cream if k!="boar" else Color("aa8170"))
	part(head,Vector3(0,-.035,-.285 if deer else -.20),Vector3(.09,.07,.07),dark)
	for sign_value in [-1.,1.]:
		part(head,Vector3(sign_value*width*.29,.035,-.105),Vector3(.043,.047,.044),Color("241f20"))
		part(head,Vector3(sign_value*width*.30,.047,-.117),Vector3(.015,.016,.015),Color("fff2d6"))
		if not chicken:
			var ear:=part(head,Vector3(sign_value*width*.30,.18 if k!="hare" else .24,.06),Vector3(.11,.23 if deer else (.40 if k=="hare" else .17),.10),c.lightened(.12),"sphere" if deer or k=="hare" else "cone")
			ear.rotation.z=-sign_value*.40
			if k=="stag":
				var a:=Vector3(sign_value*.13,.13,.04);var b:=Vector3(sign_value*.32,.52,.09);var d:=Vector3(sign_value*.43,.78,.13)
				rod(head,a,b,.052,cream);rod(head,b,d,.042,cream);rod(head,b,Vector3(sign_value*.39,.64,-.13),.04,cream);rod(head,b.lerp(d,.55),Vector3(sign_value*.62,.76,.14),.036,cream)
			if k=="boar":rod(head,Vector3(sign_value*.08,-.13,-.13),Vector3(sign_value*.17,-.015,-.20),.034,cream)
	if k=="cat":
		for i in 3:part(body,Vector3(0,h*1.19,-length*.24+i*.15),Vector3(width*.79,.036,.055),c.darkened(.24))
	if k=="boar":
		for i in 4:part(body,Vector3(0,h*1.25,-length*.26+i*.13),Vector3(.08,.13,.12),dark,"cone")
	if k=="roe_deer":part(body,Vector3(0,h,length*.42),Vector3(width*.55,.20,.13),cream)
	if chicken:
		part(head,Vector3(0,.15,0),Vector3(.08,.15,.20),Color("c64136"))
		var beak:=part(head,Vector3(0,-.02,-.20),Vector3(.10,.18,.10),Color("e0a137"),"cone");beak.rotation.x=-PI/2
		for x in [-.12,.12]:part(body,Vector3(x,h,.025),Vector3(.11,.23,.33),c.darkened(.13))
	var tail:=Node3D.new();body.add_child(tail);tail.position=Vector3(0,h,length*.45)
	var tl:=.58 if k in ["fox","cat","dog"] else (.24 if chicken else .15)
	var tail_mesh:=part(tail,Vector3(0,tl*.25,tl*.38),Vector3(width*.52,tl*.65,tl),c.darkened(.10));tail_mesh.rotation.x=-.40
	if k=="fox":part(tail,Vector3(0,tl*.48,tl*.76),Vector3(.12,.14,.18),cream)
	var legs:Array=[]
	for z in ([0.] if chicken else [-length*.31,length*.31]):
		for x in [-width*.32,width*.32]:
			var joint:=Node3D.new();body.add_child(joint);joint.position=Vector3(x,h*.83,z);legs.append(joint)
			var lh:=h*.83
			part(joint,Vector3(0,-lh*.47,0),Vector3(.09 if deer else .075,lh,.09 if deer else .08),Color("be9251") if chicken else c.darkened(.12),"cylinder")
			part(joint,Vector3(0,-lh+.035,-.025),Vector3(.10,.07,.14),Color("d4a045") if chicken else dark)
	return {"node":root,"body":body,"head":head,"tail":tail,"legs":legs,"phase":0.0}
# Distant animals retain a small silhouette and continuous route state, even beyond the
# local animation budget. The detailed model replaces that silhouette near the camera.
func proxy_model(k:String)->ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(-1)
	var c:=Color({"roe_deer":"a57549","stag":"946039","fox":"c46c33","hare":"a08d71","boar":"645045","cat":"c9a078","dog":"b38859","chicken":"dbb18b"}[k])
	var deer:=k in ["roe_deer","stag"]
	var h:=1.0 if deer else (.30 if k=="hare" else (.40 if k=="chicken" else .55))
	var length:=1.15 if deer else .55
	if k=="stag":h=1.30;length=1.43
	var width:=.39 if deer else .25
	Flora.blob(st,Vector3(0,h,0),Vector3(width*.54,h*.27,length*.55),c,12,3,5)
	Flora.blob(st,Vector3(0,h+(h*.32 if deer else .10),-length*.44),Vector3(width*.40,.17 if deer else .12,.20),c.lightened(.10),13,3,5)
	for z in [-length*.31,length*.31]:
		for x in [-width*.32,width*.32]:Flora.stalk(st,Vector3(x,.02,z),Vector3(x,h*.87,z),.035,c.darkened(.22))
	if k=="stag":
		for x in [-.18,.18]:Flora.stalk(st,Vector3(x*.5,h+.35,-length*.44),Vector3(x*1.9,h+.89,-length*.44),.025,Color("e9d8b5"))
	return Art.foliage(st,true,false,true)

func route_point(id:int)->Vector3:
	var points:Array=routes[id].points
	var phase:=phases[id]
	var i:=posmod(floori(phase),points.size());var j:=(i+1)%points.size()
	var a:Array=points[i];var b:Array=points[j]
	var p:=Vector3(a[0],a[1],a[2]).lerp(Vector3(b[0],b[1],b[2]),fposmod(phase,1.0))
	p.y=terrain.elevation(p)
	return p

func tick(dt:float,center:Vector3,player:Vector3):
	timer-=dt
	if timer<=0.0:
		timer=.7
		var candidates:Array=[]
		var radius:float=[95.,160.,230.][quality]
		for i in routes.size():
			var p:Vector3=route_point(i)
			var d:=Vector2(p.x-center.x,p.z-center.z).length_squared()
			if d<radius*radius:candidates.append([d,i])
		candidates.sort_custom(func(a,b):return a[0]<b[0])
		var wanted:Dictionary={}
		for i in mini(candidates.size(),[16,36,60][quality]):
			var id:int=candidates[i][1];wanted[id]=true
			if not active.has(id):active[id]=model(routes[id].kind)
		for id in active.keys():
			if not wanted.has(id):active[id].node.queue_free();active.erase(id)
		proxy_timer=0.0
	proxy_timer-=dt
	var update_proxies:=proxy_timer<=0.0
	if update_proxies:proxy_timer=.12
	for id in routes.size():
		var row:Dictionary=routes[id];var k:String=row.kind;var points:Array=row.points
		var phase:=phases[id];var i:=posmod(floori(phase),points.size());var j:=(i+1)%points.size()
		var p:=Vector3(points[i][0],points[i][1],points[i][2]);var q:=Vector3(points[j][0],points[j][1],points[j][2]);var t:=fposmod(phase,1.0)
		var speed:float=SPEED[k];var close:=p.distance_to(player)<8.0 and k in ["roe_deer","stag","fox","hare","boar"]
		if close:speed*=2.0
		var resting:=not close and sin(Time.get_ticks_msec()*.00055+float(id)*2.1)>.72
		if not resting:phases[id]+=dt*speed/maxf(.2,Vector2(p.x-q.x,p.z-q.z).length())
		if not active.has(id) and not update_proxies:continue
		var point:=p.lerp(q,t);point.y=terrain.elevation(point)
		var direction:=q-p;var angle:=atan2(-direction.x,-direction.z)
		if update_proxies:
			var multi:MultiMesh=distant[k]
			var scale_factor:=.001 if active.has(id) else 1.0
			multi.set_instance_transform(proxy_index[id],Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale_factor),point))
		if not active.has(id):continue
		var a:Dictionary=active[id];var node:Node3D=a.node
		node.position=point;node.rotation.y=angle
		var stride:=sin(phase*TAU*3.0);var legs:Array=a.legs
		for leg in legs.size():legs[leg].rotation.x=0.0 if resting else stride*.38*(1.0 if leg in [0,3] else -1.0)
		a.body.position.y=0.0 if resting else absf(stride)*(.10 if k=="hare" else .035)
		a.head.rotation.x=.32 if resting else sin(phase*TAU)*.08
		a.tail.rotation.y=sin(Time.get_ticks_msec()*.005+id)*.28
