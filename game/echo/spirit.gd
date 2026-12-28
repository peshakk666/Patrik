extends Node3D
# The editor, settlement actors and the ten voices share this rig.
const TINT=["7de9dc","ffd184","a6bafa","c396ee","9ce1c3","f3aba1"]
static var f=preload("res://echo/forge.gd").new()
static var robes={}
var profile={}
var phase=0.
var breath=0.
var inner
var hood
var arms=[]
var glow
var kind=0
var rest=0.

func _ready():
	var key=str(profile.get("id",""))
	kind=posmod(hash(key),6)
	breath=posmod(hash(key),620)*.01
	var height=float(profile.get("height",1.82))
	scale=Vector3(profile.get("width",1.),height/1.94,profile.get("width",1.))
	inner=f.group(self)
	rest=-.96
	inner.position.y=rest
	var colour=profile.get("outfit","354856")
	var trim=TINT[kind]
	glow=f.mat(trim,1.24)
	var base=f.mat(colour)
	var shade=f.mat("090e21")
	var m=ShaderMaterial.new()
	m.shader=preload("res://echo/spirit.gdshader")
	m.set_shader_parameter("fabric",Color(colour))
	m.set_shader_parameter("aura",Color(trim))
	m.set_shader_parameter("phase",breath)
	if not robes.has(kind):robes[kind]=robe()
	var cloth=f.show_mesh(inner,robes[kind],Vector3.ZERO,Vector3.ONE,m)
	cloth.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hood=f.group(inner,Vector3(0,1.58,-.025))
	f.ball(hood,Vector3(0,.01,0),Vector3(.58,.65,.59),base)
	f.ball(hood,Vector3(0,-.01,-.156),Vector3(.436,.476,.373),shade)
	f.ball(hood,Vector3(0,.18,-.116),Vector3(.51,.28,.48),base).rotation.x=.12
	for s in [-1,1]:
		f.ball(hood,Vector3(.075*s,-.014,-.329),Vector3(.033,.021,.022),glow)
		f.stem(hood,Vector3(.145*s,.145,-.31),Vector3(.212*s,-.184,-.187),.01,glow)
		f.stem(inner,Vector3(.26*s,1.44,-.128),Vector3(0,1.22,-.278),.014,glow)
		var arm=f.group(inner,Vector3(.276*s,1.33,0))
		arms.append(arm)
		f.stem(arm,Vector3.ZERO,Vector3(s*.078,-.54,-.076),.114,base)
		f.ring(arm,Vector3(s*.079,-.51,-.076),.119,.014,glow)
	f.ring(inner,Vector3(0,1.15,-.27),.075,.012,glow).rotation.x=PI*.5
	f.box(inner,Vector3(0,1.15,-.28),Vector3(.041,.041,.018),glow).rotation.z=PI*.25
	if kind%2==0:
		f.ring(hood,Vector3(0,.12,.19),.41,.011,glow).rotation.x=PI*.43
	else:
		f.stem(arms[0],Vector3(-.2,-1.23,-.27),Vector3(-.2,.53,-.27),.024,f.mat("574437"))
		f.ball(arms[0],Vector3(-.2,.55,-.27),Vector3(.112,.22,.11),glow)
	var mark=f.ring(self,Vector3(0,-.941,0),.455,.009,glow)
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func robe():
	var st=f.surface()
	var prev=[]
	for j in 7:
		var row=[]
		for i in 32:
			var a=i*TAU/32
			var h=[.00,.104,.148,.69,1.16,1.37,1.55][j]
			var r=[.47,.461,.46,.38,.30,.383,.18][j]+.041*cos(8.*a)*(.97-.44*h)
			row.append(Vector3(r*sin(a),h+.096*sin(6.*a+kind)*(1.-smoothstep(0,.42,h)),r*.78*cos(a)+.03))
		if j>0:
			for i in 32:
				var col=Color(.9 if j==2 or i in [15,18] else 0.,float(i%2),0.)
				f.tri(st,prev[i-1],prev[i],row[i],col)
				f.tri(st,prev[i-1],row[i],row[i-1],col)
		prev=row
	return st.commit()

func pose(dir,speed,state,dt):
	if dir.length_squared()>.01:
		rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),minf(dt*6.,1.))
	phase+=dt*speed*2.
	breath+=dt
	inner.position.y=rest+.07+.044*sin(breath*1.83)
	inner.rotation.z=.025*sin(breath*1.32)
	hood.rotation.x=.06*sin(breath*1.61)+(.12*sin(breath*4.) if state=="TALKING" else -.084)
	arms[1].rotation.x=lerpf(arms[1].rotation.x,.97 if state in ["ANSWERING_DOOR","TALKING"] else .17+.14*sin(phase),minf(1.,dt*5.))
