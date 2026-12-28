extends Node3D
# Local origin is the centre of the avatar. The feet rest 89 cm below it.
var f=preload("res://echo/forge.gd").new()
var legs=[]
var wings=[]
var breast
var head
var halo
var tail
var clock=0.
var phase=0.
var air=false
var holy=false
var peck=0.
var spread=0.
var rest=0.

func oval(parent,p,size,col,tilt=0.):
	var n=f.ball(parent,p,size,f.mat(col))
	n.rotation.x=tilt
	return n

func _ready():
	var orange="fff1d2" if holy else "bc5025"
	var amber="fff9eb" if holy else "fd9f37"
	var bronze="e8b25e" if holy else "802922"
	var comb="edb137" if holy else "c72129"
	var feather=["e7c688","fff6d8","ffe7c0","fefbf3"] if holy else ["193342","155862","133742","317782"]
	var feet=f.group(self,Vector3.DOWN*.89)
	for side in [-1,1]:
		var leg=f.group(feet,Vector3(side*.095,.29,0))
		legs.append(leg)
		f.stem(leg,Vector3.ZERO,Vector3(0,-.256,0),.026,f.mat("ee9f39"))
		for dx in [-1,0,1]:
			f.stem(leg,Vector3(0,-.256,0),Vector3(.059*dx,-.27,-.124+.023*abs(dx)),.017,f.mat("ffbc50"))
	breast=f.group(feet,Vector3(0,.468,0))
	oval(breast,Vector3.ZERO,Vector3(.52,.56,.744),orange,.25)
	tail=f.group(breast,Vector3(0,.124,.23))
	for i in 8:
		var root=f.group(tail)
		root.rotation.z=(i-3.5)*.084
		var prev=Vector3.ZERO
		for j in 6:
			var u=(j+1.)/6.
			var tip=Vector3(0,(.59-i*.047)*sin(u*2.35)+.12*u,(.56-i*.025)*pow(u,1.55))
			var strand=oval(root,(prev+tip)*.5,Vector3(.086,.042+.076*sin(u*PI),prev.distance_to(tip)+.089),feather[i%4])
			strand.rotation.x=-atan2(tip.y-prev.y,tip.z-prev.z)
			prev=tip
	for side in [-1,1]:
		var wing=f.group(breast,Vector3(.19*side,.128,-.072))
		wings.append(wing)
		oval(wing,Vector3(.028*side,-.11,.12),Vector3(.166,.35,.55),bronze,.33)
		for j in 4:
			oval(wing,Vector3(.086*side,-.174+j*.043,.16+j*.05),Vector3(.06,.099,.411),orange if j<2 else amber,.33)
	oval(breast,Vector3(0,.199,-.214),Vector3(.39,.55,.418),amber,-.27)
	if not holy:
		oval(breast,Vector3(0,.226,-.229),Vector3(.455,.126,.461),"216254",.19)
		oval(breast,Vector3(.159,.196,-.382),Vector3(.111,.129,.114),"53965f")
		for side in [-1,1]:
			var pack=f.box(breast,Vector3(side*.315,-.087,.176),Vector3(.084,.212,.233),f.mat("713e27"))
			f.box(pack,Vector3(side*.47,.19,0),Vector3(.22,.37,1.03),f.mat("98623b"))
			f.box(pack,Vector3(side*.61,.03,0),Vector3(.28,.28,.21),f.mat("f3bb64",.25))
	head=f.group(breast,Vector3(0,.421,-.293))
	oval(head,Vector3.ZERO,Vector3(.33,.344,.365),orange)
	oval(head,Vector3(0,-.119,-.148),Vector3(.113,.184,.094),comb,-.37)
	var beak=f.show_mesh(head,f.unit_cone,Vector3(0,-.031,-.206),Vector3(.151,.181,.14),f.mat("ffb446"))
	beak.rotation.x=-PI/2
	for side in [-1,1]:
		oval(head,Vector3(side*.127,.029,-.094),Vector3(.068,.063,.071),"28151d")
		f.ball(head,Vector3(side*.146,.04,-.118),Vector3.ONE*.021,f.mat("fff1aa",1.3))
	for j in 4:
		oval(head,Vector3(0,.164,-.109+.081*j),Vector3(.081,.18+.097*sin(j*.91),.113),comb,.31+j*.11)
	if holy:
		halo=f.group(head,Vector3(0,.066,.247))
		for r in [.334,.369]:f.ring(halo,Vector3.ZERO,r,.006,f.mat("f9ce63",2.)).rotation.x=PI*.5
		for j in 16:
			var a=TAU*j/16
			f.box(halo,Vector3(.406*cos(a),.406*sin(a),0),Vector3(.084 if j%4 else .18,.012,.012),f.mat("ffe7a2",1.7)).rotation.z=a

func animate(dir:Vector3,speed:float,dt:float):
	var walking=dir.length_squared()>.01
	if walking:
		rotation.y=lerp_angle(rotation.y,atan2(-dir.x,-dir.z),minf(1,dt*11))
		phase+=dt*(16. if speed>5. else 11.)
	clock+=dt
	peck=maxf(0,peck-dt)
	var bend=sin(peck*PI/.6) if peck>0 else 0.
	var swing=sin(phase) if walking else 0.
	for i in 2:
		var side=1-2*i
		legs[i].rotation.x=lerpf(legs[i].rotation.x,swing*.67*side+rest*.99,1.-exp(-dt*17.))
		wings[i].rotation.z=lerpf(wings[i].rotation.z,-side*((1.35+.32*sin(clock*16.)) if air else .06+absf(swing)*.11+spread),1.-exp(-dt*13.))
	breast.position.y=.468+.010*sin(clock*3.1)+.054*absf(swing)-.187*rest
	breast.rotation.x=-bend*1.04
	head.position.z=-.293-.052*swing
	head.rotation.x=.066*sin(clock*2.2)+swing*.14-bend*.38
	tail.rotation.z=.047*sin(clock*2.)
