extends Node3D
# Ground pivot, nose along local -Z. Profiles are slices through the spine.
var chest
var head
var ears=[]
var attention=0.
var rest_time=0.
var tail
var limbs=[]
var calves=[]
var clock=0.
var stride=0.
var index
var f
var fur

func coat(parent,rows,c,white,start=-1):
	var st=f.surface()
	var old=[]
	for j in rows.size():
		var a=rows[j]
		var row=[]
		for k in 12:
			var u=TAU*k/12.
			row.append(Vector3(a[2]*sin(u),a[1]+a[3]*cos(u),a[0]))
		if j>0:
			for k in 12:
				var col=white if (j>=start if start>=0 else k in [5,6,7,8]) else c
				col=col.lightened(.034*(1+sin(k*71.+j*23.))) if k not in [3,10] else col.darkened(.16)
				f.tri(st,old[k-1],row[k],old[k],col)
				f.tri(st,old[k-1],row[k-1],row[k],col)
		old=row
	return f.finish(parent,st,fur)

func build(factory,number):
	f=factory
	index=number
	fur=StandardMaterial3D.new()
	fur.vertex_color_use_as_albedo=true
	fur.vertex_color_is_srgb=true
	fur.cull_mode=BaseMaterial3D.CULL_DISABLED
	fur.roughness=.91
	var coat_color=Color("df561f" if number==0 else "ec9442")
	var ivory=Color("fff0cc")
	var cream=f.mat("ffe7bd",.1)
	var dark=f.mat("291a24")
	var copper=f.mat("c54221" if number==0 else "d47328")
	var ribbon=f.mat("137975" if number==0 else "693772")
	var jewel=f.mat("4de6c8" if number==0 else "ffe382",1.3)
	chest=f.group(self)
	coat(chest,[[-.56,.64,0.,0.],[-.39,.66,.2,.29],[-.21,.64,.24,.286],[.05,.65,.195,.214],[.33,.62,.22,.245],[.52,.62,.08,.134],[.55,.59,0.,0.]],coat_color,ivory)
	f.ball(chest,Vector3(0,.739,-.374),Vector3(.426,.554,.471),cream)
	var collar=f.ring(chest,Vector3(0,.851,-.405),.217,.041,ribbon)
	collar.rotation.x=.52
	f.ball(chest,Vector3(0,.757,-.62),Vector3(.108,.146,.071),jewel)
	head=f.group(chest,Vector3(0,1.005,-.51))
	coat(head,[[-.418,-.052,0.,0.],[-.353,-.05,.068,.052],[-.217,-.021,.124,.092],[-.09,0.,.229,.208],[.021,.01,.26,.234],[.178,.017,.19,.158],[.25,.04,0.,0.]],coat_color,ivory)
	f.ball(head,Vector3(0,-.021,-.384),Vector3(.108,.083,.086),dark)
	for side in [-1,1]:
		var ear=f.group(head,Vector3(side*.154,.144,.045))
		ears.append(ear)
		ear.rotation.z=-side*.266
		f.show_mesh(ear,f.unit_cone,Vector3.UP*.113,Vector3(.204,.35,.148),dark)
		f.show_mesh(ear,f.unit_cone,Vector3(0,.086,-.043),Vector3(.146,.239,.094),f.mat("f49776"))
		f.ball(head,Vector3(side*.117,.037,-.183),Vector3(.067,.084,.047),dark).rotation.z=-side*.27
		f.ball(head,Vector3(side*.112,.055,-.206),Vector3.ONE*.021,cream)
		f.ball(head,Vector3(side*.165,-.081,-.107),Vector3(.219,.107,.166),cream).rotation.z=.28*side
		for z in [-.312,.315]:
			var hip=f.group(self,Vector3(side*.131,.56,z))
			limbs.append(hip)
			var bend=-1. if z>0 else 1.
			f.ball(hip,Vector3(0,-.061,0),Vector3(.164,.373,.204),copper).rotation.x=.17*bend
			f.stem(hip,Vector3.ZERO,Vector3(0,-.256,.051*bend),.06,copper)
			var knee=f.group(hip,Vector3(0,-.254,.051*bend))
			calves.append(knee)
			f.stem(knee,Vector3.ZERO,Vector3(0,-.248,-.051*bend),.041,dark)
			f.ball(knee,Vector3(0,-.251,-.051*bend-.027),Vector3(.103,.109,.161),dark)
	tail=f.group(chest,Vector3(0,.693,.405))
	coat(tail,[[0.,0.,.04,.04],[.18,.043,.115,.121],[.461,.01,.17,.179],[.727,.044,.138,.157],[.83,.078,.115,.114],[1.026,.155,0.,0.]],coat_color,ivory,4)
	f.ring(chest,Vector3(0,.659,-.19),.252,.033,ribbon).rotation.x=PI*.5

func greet():
	attention=2.3 if index==0 else 2.85
	rest_time=0.

func gait(dt,metres):
	clock+=dt
	var weight=clampf(absf(metres)/maxf(dt,.001)*.32,0.,1.)
	stride+=clampf(metres*4.68,-.52,.52)
	var phase=stride+index*.47
	chest.position.y=.018*sin(clock*2.7+index)+absf(sin(phase))*.074*weight
	head.rotation.y=.092*sin(clock*1.52+index)*(.96-weight*.77)
	head.rotation.x=.045*cos(clock*2.4)+weight*.095*sin(phase)
	tail.rotation.y=.27*sin(clock*2.4+index)+.13*sin(phase)
	tail.rotation.x=.14+.102*sin(clock*3.1)
	attention=maxf(0.,attention-dt)
	rest_time=rest_time+dt if weight<.01 and attention<=0. else 0.
	var relax=smoothstep(3.+index,5.+index,rest_time)
	var sniff=pow(maxf(0.,sin(clock*.91+index*2.7)),6.)*relax
	var greeting=sin(PI*clampf(attention/2.3,0.,1.))*(1.-weight)
	head.rotation.y+=(1. if index else -1.)*greeting*1.25
	head.rotation.z=greeting*(.24 if index else -.18)
	head.rotation.x+=.23*greeting-.62*sniff
	head.position.y=1.005-.145*sniff+.045*greeting
	tail.rotation.y+=.46*sin(clock*(8.+index))*greeting
	tail.rotation.x+=.25*relax-.59*greeting
	for j in 2:
		var twitch=pow(maxf(0.,sin(clock*2.17+index*3.+j*.87)),22.)
		ears[j].rotation.x=-.31*weight+.32*twitch-.24*greeting
		ears[j].rotation.z=(1.-j*2.)*(.266+.17*twitch+.12*relax)
	for i in 4:
		var s=phase+([0.,PI,PI,0.][i])
		limbs[i].rotation.x=sin(s)*.66*weight
		calves[i].rotation.x=maxf(0.,cos(s))*.41*weight*(1 if i%2 else -1)
