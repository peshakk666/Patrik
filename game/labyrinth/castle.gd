extends Node3D
# Position and height in metres from the hearth. The top of Panna stays inaccessible.
const BABA=[Vector3(-14,0,-3),Vector3(-37.8,22.,-3),Vector3(-39.13,22.,-3),Vector3(-39.13,22.,-1.6),Vector3(-39.13,42.,17.65),Vector3(-39.13,42.,20.5)]
const EAST=[Vector3(19,0,-2),Vector3(43,16.4,-2),Vector3(44.4,16.4,-2),Vector3(44.4,16.4,-.6),Vector3(44.4,23.2,14.4),Vector3(44.4,23.2,17.2)]
const LOOK=[Vector3(-136,0,-91),Vector3(-136,0,-64),Vector3(-136,0,-61)]
var climbs=[]
var decks=[]
var signals=[]
var f
var geo
var wall
var paving:Array[ShaderMaterial]=[]
var board
var iron
var stone
var timber=[]
var metal=[]
var cuts=[]
var rng=RandomNumberGenerator.new()
var w
var viewpoints=[]
var vista=-1
var horizon=preload("res://labyrinth/foothills.gd").new()

func setup(app,ruin):
	w=app
	f=w.forge
	geo=w.geo
	add_child(horizon)
	horizon.setup(geo)
	wall=f.pbr("wall")
	board=f.pbr("bark")
	iron=f.mat("433937")
	stone=f.pbr("stone")
	rng.seed=1211
	var gate=Vector3(22,geo.altitude(22,-16),-16)
	ruin.gate(gate,PI*.5)
	for link in [[22,-19,22,-24,5],[22,-24,-4,-24,4],[-4,-24,-4,-21,3],[-15,-17,-22,-17,4],[-22,-17,-22,-10,5],[-19,-17,-19,-14,2],[18,1,25,1,4],[25,1,25,5,3],[25,5,31,5,6]]:
		shell(Vector2(link[0],link[1]),Vector2(link[2],link[3]),link[4])
	for tower in ["Baba","Panna"]:
		var at=geo.data.marks[tower]
		mount(Vector3(at[0],0,at[1]),tower=="Panna")
	for path in [BABA,EAST]:
		flight(path[0],path[1])
		platform(path[2],Vector2(2.84,2.84))
		flight(path[3],path[4])
		var width=13.8 if path==BABA else 8.6
		platform(path[5],Vector2(width,5.75))
		for s in [-1,1]:
			var edge=path[5]+Vector3(s*(width*.5-.09),0,-2.8)
			rail(edge,edge+Vector3.BACK*5.6)
			rail(edge,path[5]+Vector3(s*1.25,0,-2.8))
		rail(path[5]+Vector3(-width*.5,0,2.8),path[5]+Vector3(width*.5,0,2.8))
		viewpoints.append(path[5])
	var start=geo.ground(-136,-91)
	var point=Vector3(-136,start.y+23.,-61)
	flight(start,point-Vector3.BACK*3.)
	platform(point,Vector2(7.5,6.1))
	viewpoints.append(point)
	rail(point+Vector3(-3.6,0,2.9),point+Vector3(3.6,0,2.9))
	preload("res://labyrinth/court.gd").new().build(self)
	for placements in [[timber,board],[metal,iron],[cuts,stone]]:
		# Group into culling cells, including the remote overlook.
		var groups={}
		for t in placements[0]:
			var key=Vector2i(floori(t.origin.x/22.),floori(t.origin.y/15.))
			if not groups.has(key):groups[key]=[]
			groups[key].append(t)
		for batch in groups.values():f.batch(self,f.unit_box,batch,placements[1],212)
	for i in 5:
		var p=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/5)*1.13
		var orb=f.group(self,p+Vector3.UP*.51)
		f.ring(orb,Vector3.ZERO,.14,.012,f.mat("ffdb86",1.56))
		f.ball(orb,Vector3.ZERO,Vector3(.1,.24,.1),f.mat("fff8be",3.3))
		signals.append(orb)
		orb.hide()

func rail(a,b):
	var d=b-a
	var n=ceili(d.length()/1.32)
	for i in n+1:
		var p=a.lerp(b,float(i)/n)
		metal.append(Transform3D(Basis.from_scale(Vector3(.074,1.12,.074)),p+Vector3.UP*.5))
	for y in [.47,1.05]:
		var form=Basis(Quaternion(Vector3.RIGHT,d.normalized())).scaled_local(Vector3(d.length(),.073,.092))
		metal.append(Transform3D(form,(a+b)*.5+Vector3.UP*y))

func shell(a,b,height):
	var yaw=-(b-a).angle()
	var count=ceili(a.distance_to(b)/1.52)
	var size=a.distance_to(b)/count+.03
	for j in count:
		var p=a.lerp(b,(j+.5)/count)
		var base=geo.ground(p.x,p.y)
		var h=height+rng.randf_range(-.32,.42)
		f.box(self,base+Vector3.UP*(h-5.)*.5,Vector3(size,h+5.,1.24),wall,true,yaw)
		cuts.append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3(size*.94,.34,1.34)),base+Vector3.UP*h))
		for i in 3:
			var q=base+Vector3.RIGHT.rotated(Vector3.UP,yaw)*rng.randf_range(-.62,.62)
			f.ball(self,q+Vector3.UP*(h+.16),Vector3(.57,.38,.49),stone)
			if i==1:f.show_mesh(self,geo.woods.herb,q+Vector3.UP*(h+.27),Vector3.ONE,geo.woods.foliage)

func mount(p,tall):
	var saved_seed=rng.state
	var peak=47. if tall else 31.
	var span=8.9 if tall else 13.4
	var mat=f.pbr("rock").duplicate()
	mat.albedo_color=Color("726977") if tall else Color("857e83")
	# Clustered basalt columns with fractured shoulders, a steep core and shorter outer ribs.
	var st=f.surface()
	for j in 57:
		var a=j*2.39996323
		var band=sqrt(j/56.)
		var d=Vector3(cos(a),0,sin(a))
		var center=p+d*band*(11.7 if tall else 14.9)
		var h=peak-(maxf(0.,band-.5)*(39. if tall else 26.))*rng.randf_range(.8,1.51)
		var r=rng.randf_range(2.3,3.8)
		var last=[]
		for level in [0.,.56,.725,.736,.77,.86,.953,.97,1.]:
			var row=[]
			var origin=center+d*band*(1.-level)*3.9
			origin.y=lerpf(-24.,h,level)
			for k in 6:
				var radius=1.-.062*cos(j*.53+k*1.79)
				if level==.736 or level==.953:radius-=.068
				if level==1.:radius*=.69+.14*sin(j+k)
				var pos=origin+Vector3.RIGHT.rotated(Vector3.UP,TAU*k/6+a)*(r*radius)
				pos.y+=sin(a+k*2.4)*level*.38
				if level==1.:pos.y+=rng.randf_range(-.47,.47)
				row.append(pos)
			if last:
				for k in 6:
					var seam=.34 if level in [.736,.953] else 0.
					var hue=Color("eae8ed").darkened(.13+.09*cos(j+k)+seam)
					if level>.97 and j%6==0:hue=Color("878e61")
					f.tri(st,last[k],last[k-1],row[k],hue)
					f.tri(st,row[k],last[k-1],row[k-1],hue)
			last=row
		for k in 6:f.tri(st,last[k],last[k-1],Vector3(center.x,h,center.z),Color.WHITE)
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var outcrop=f.finish(self,st,mat,true)
	outcrop.get_child(0).get_child(0).shape.backface_collision=true
	rng.state=saved_seed
	var root=f.group(self,p+Vector3.UP*(peak-1.))
	root.rotation.y=.27 if tall else -.044
	var height=15.5 if tall else 12.
	var depth=8.9
	for index in 4:
		var side=f.group(root)
		side.rotation.y=index*PI*.5
		var len_side=span if index%2==0 else depth
		var z=-(depth if index%2==0 else span)*.5
		var n=2 if tall or index%2 else 3
		var cell=len_side/n
		var low=height-4.45
		f.box(side,Vector3(0,low/2.-.72,z),Vector3(len_side+.85,low+1.44,1.37),wall,true)
		for j in n:
			var x=(j+.5)*cell-len_side*.5
			for s in [-1,1]:
				f.box(side,Vector3(x+s*(cell+1.21)*.25,low+1.22,z),Vector3((cell-1.21)*.5,2.47,1.37),wall,true)
				f.box(side,Vector3(x+s*.69,low+1.19,z-.7),Vector3(.21,2.47,.17),stone)
			f.box(side,Vector3(x,low+2.52,z),Vector3(1.82,.35,1.55),stone)
			f.box(side,Vector3(x,low+3.3,z),Vector3(cell+.03,1.43,1.4),wall,true)
			for l in 3:
				var h=rng.randf_range(.27,2.01)
				f.box(side,Vector3(x+(l-1)*cell/3.,low+4.+h/2.,z),Vector3(cell/3.,h,1.3),wall)
		if index==0:
			for j in 9:
				f.ball(side,Vector3(1.78+sin(j)*.34,low-.39*j,z-.7),Vector3(.7,.82,.22),f.mat("47533e"))

func platform(center,size):
	decks.append([Vector2(center.x,center.z),size*.5,center.y])
	var n=ceili(size.x/.29)
	for i in n:
		var p=center+Vector3((i+.5)*size.x/n-size.x*.5,-.1,0)
		timber.append(Transform3D(Basis.from_scale(Vector3(size.x/n-.008,.21,size.y)),p))
	for s in [-.42,.42]:
		var q=center+Vector3(size.x*s,0,0)
		var h=q.y-geo.altitude(q.x,q.z)
		timber.append(Transform3D(Basis.from_scale(Vector3(.34,h,.36)),q-Vector3.UP*h*.5))

func brace(a,b):
	var d=b-a
	var beam=Basis(Quaternion(Vector3.RIGHT,d.normalized())).scaled_local(Vector3(d.length(),.23,.22))
	timber.append(Transform3D(beam,(a+b)*.5))

func flight(a,b):
	var d=b-a
	var slope=Vector2(d.x,d.z)
	var flat=Vector2(a.x,a.z)
	var len_s=slope.length()
	climbs.append([flat,slope.normalized(),len_s,a.y,d.y])
	var n=ceili(len_s/.246)
	var yaw=-slope.angle()
	var side=Vector3(-d.z,0,d.x).normalized()*1.14
	for j in n:
		var p=a.lerp(b,(j+.5)/n)
		timber.append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3(len_s/n+.017,.23,2.36)),p-Vector3.UP*.095))
	for s in [-1,1]:
		rail(a+s*side,b+s*side)
		timber.append(Transform3D(Basis(Quaternion(Vector3.RIGHT,d.normalized())).scaled_local(Vector3(d.length(),.34,.21)),(a+b)*.5+s*side-Vector3.UP*.19))
		var previous=null
		for j in range(1,ceili(len_s/4.)):
			var q=a.lerp(b,j*4./len_s)+s*side
			var h=q.y-geo.altitude(q.x,q.z)
			if h>0.:timber.append(Transform3D(Basis.from_scale(Vector3(.34,h,.34)),q-Vector3.UP*h*.5))
			if previous!=null and q.y>7.:
				var upper=previous-Vector3.UP*.47
				var across=Vector3(q.x,upper.y,q.z)
				var floor_y=maxf(geo.altitude(upper.x,upper.z),geo.altitude(across.x,across.z))
				while upper.y-floor_y>4.:
					brace(upper,across)
					brace(upper,across-Vector3.UP*4.)
					brace(across,upper-Vector3.UP*4.)
					upper.y-=4.
					across.y-=4.
			previous=q

func height_at(p):
	if p.y< -95 or p.y>24 or p.x>51 or p.x< -142:return null
	for edge in climbs:
		var d=p-edge[0]
		var along=d.dot(edge[1])
		if along>=0. and along<=edge[2] and absf(d.cross(edge[1]))<1.:return edge[3]+edge[4]*along/edge[2]
	for d in decks:
		var v=(p-d[0]).abs()
		if v.x<=d[1].x and v.y<=d[1].y:return d[2]
	return null

func tick(dt):
	if horizon.visible!=(w.ui.section=="vista"):
		horizon.visible=w.ui.section=="vista"
		geo.ground_mat.set_shader_parameter("lookout",horizon.visible)
	var count=w.byti.s.count()
	for j in 5:
		signals[j].visible=count>j
		signals[j].rotation.y+=dt
func actions(opts):
	if w.byti.zone()!="hrad":return
	for path in [BABA,EAST]:
		if w.hero.position.distance_to(path[0])<2.8:
			var text="Baba    ·    vystoupej po západním schodišti" if path==BABA else "Aehrenthálská vyhlídka    ·    východní schody pod Pannou"
			opts.append(["Číst směrovku",w.ui.note.bind(text),w.flat(path[0]),1.])
	for i in viewpoints.size():
		var p=viewpoints[i]
		if p.distance_to(w.hero.position)<2.45:
			opts.append([["Ochoz Baby","Aehrenthálská vyhlídka","Vyhlídka bezmeznosti"][i]+"    ·    Panorama",look.bind(i),Vector2(p.x,p.z),-.35])
func look(i):
	vista=i
	w.ui.clear("vista")
	w.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	w.camera.fov=62
	w.camera.near=.1
	w.camera.position=viewpoints[i]+Vector3.UP*2.7
	w.camera.look_at([Vector3(59,20,25),Vector3(-39,12,24),Vector3(0,9,16)][i])
	w.ui.note("Rozhlédnutí    ·    "+w.keys.key("back")+"   zpět")
func resume():
	vista=-1
	w.camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	w.camera.size=w.zoom
	w.play()
	w.follow(1.)

# Old snapshots store the horizontal point. Never write back a migration automatically.
func secure(p):
	var space=w.get_world_3d().direct_space_state
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=CapsuleShape3D.new()
	q.shape.radius=.321
	q.shape.height=1.04
	q.collision_mask=5
	for i in 41:
		var steps=maxi(1,i*7)
		var d=i*.32
		for j in steps:
			var at=p+Vector2.RIGHT.rotated(TAU*j/steps)*d
			var h=w.ruins.surface(at)
			if absf(h-w.hero.position.y)>maxf(2.5,d):continue
			q.transform.origin=Vector3(at.x,h+.52,at.y)
			if space.intersect_shape(q,1):continue
			if i>0:
				w.hero.position=q.transform.origin-Vector3.UP*.52
				w.follow(1.)
				w.ui.note("Původní místo zabírá skála nebo zeď. Stojíš o %.1f m vedle."%d)
			return

# A local cutaway keeps the floor and the foot of the gate intact in orthographic view.
var cutaways={}
func install_cutaways(ruin):
	for key in ["wall","stone","rock","bark"]:
		var src=f.pbr(key)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://labyrinth/masonry.gdshader")
		mat.set_shader_parameter("face",src.albedo_texture)
		mat.set_shader_parameter("chips",src.normal_texture)
		mat.set_shader_parameter("span",src.uv1_scale.x)
		mat.set_shader_parameter("tint",src.albedo_color)
		cutaways[src]=mat
	for node in ruin.find_children("*","MeshInstance3D",true,false):
		if node.material_override in cutaways:node.material_override=cutaways[node.material_override]
func focus(p):
	for mat in cutaways.values():mat.set_shader_parameter("observer",p)
