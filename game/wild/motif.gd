extends Node3D
# A few short-lived details. Coordinates are local to the streamed glade.
var g
var reflection
var lights=[]
var drift=0.
var previous=false
var entered=false
func build(glade):
	g=glade
	var f=g.f
	var gold=f.mat("f3bb64",.83)
	var blue=f.mat("83e7f2",.97)
	var bark=f.pbr("bark")
	match g.id:
		0:
			var way=g.a.app.rpg.data.choices.get("spring","")
			for j in 3:
				var p=Vector3.ZERO
				for k in range(1,9):
					var q=g.floor_at(Vector3(sin(k*1.41)*.13,0,k*.34).rotated(Vector3.UP,j*2.08-.6))+Vector3.UP*.025
					var stream=way=="stream" and j==0
					f.stem(self,p,q,.115 if stream else .042,blue if stream else f.mat("30201d"))
					if stream:
						var toe=g.floor_at(q+Vector3(.34 if k%2 else .49,0,0))+Vector3.UP*.04
						f.ball(self,toe,Vector3(.16,.05,.19),f.mat("543633"))
						for n in [-1,0,1]:f.ball(self,toe+Vector3(n*.071,0,.112),Vector3(.054,.034,.079),gold)
					p=q
			if way=="roots":
				var start=Vector3(1.48,1.52,1.37)
				f.stem(self,Vector3(-.2,2.46,0),start,.082,bark)
				for k in 8:
					var v=Vector3.RIGHT.rotated(Vector3.UP,k*.8)
					f.ball(self,start+v*.28,Vector3(.46,.13,.21),f.mat("8dbd48",.3)).rotation.y=k*.8
				f.ball(self,start+Vector3.DOWN*.31,Vector3(.58,.59,.56),f.mat("ffae24",.91))
				f.stem(self,start,start+Vector3.DOWN*.26,.028,bark)
		2:
			reflection=Node3D.new()
			add_child(reflection)
			var pearl=f.mat("102e48",.18)
			f.ball(reflection,Vector3.ZERO,Vector3(.53,.024,.39),pearl)
			f.ball(reflection,Vector3(.19,0,-.2),Vector3(.24,.027,.29),pearl)
			for k in 3:
				f.ball(reflection,Vector3(.116+k*.068,0,-.344),Vector3(.063,.036,.105),f.mat("ee6949",1.))
				f.ball(reflection,Vector3(-.265,0,-.06*k),Vector3(.28,.019,.082),blue).rotation.y=-.14*k
			f.ball(reflection,Vector3(.33,0,-.2),Vector3(.16,.02,.08),gold)
		31:
			for i in 6:
				var ball=f.ball(self,Vector3((i-2.5)*.51,1.26,.21),Vector3.ONE*.142,gold if i<5 else blue)
				lights.append(ball)
			f.cyl(self,g.floor_at(Vector3(-1.6,0,1.87))+Vector3.UP*.42,.36,.78,bark)
			f.ring(self,g.floor_at(Vector3(-1.6,0,1.87))+Vector3.UP*.82,.36,.036,gold)
		19,24,27,29,30,32:
			for j in 2:
				var side=j*2-1
				var p=Vector3(side*.43,.49,0)
				match g.id:
					19:
						f.stem(self,p*1.8,p*1.8+Vector3.UP*1.4,.065,bark)
						f.stem(self,p*1.8+Vector3.UP*1.4,Vector3(0,2.28,0),.068,bark)
					24:
						p=Vector3(.52,1.47,.66)
						f.stem(self,Vector3(0,1.23,0),p,.09,bark)
						f.ring(self,p,.28,.085,bark)
						f.ball(self,p+Vector3(side*.091,.025,0),Vector3(.16,.26,.16),blue)
					27:
						f.ring(self,p,.188,.021,blue)
						f.ball(self,p,Vector3(.09,.046,.23),gold)
					29:
						p=g.floor_at(Vector3(1.42,0,-.62))
						f.stem(self,p,p+Vector3.UP*2.35,.082,bark)
						f.box(self,p+Vector3(side*.4,1.73+j*.36,0),Vector3(1.14,.24,.086),bark)
						f.ball(self,p+Vector3(side*.88,1.73+j*.36,.065),Vector3(.15,.16,.08),gold)
					30:
						f.cyl(self,Vector3(0,2.84,0),.27,.39,gold)
						f.stem(self,Vector3(0,2.99,0),Vector3(side*.72,3.54,0),.027,blue)
					32:
						for k in 5:
							var base=g.floor_at(Vector3.RIGHT.rotated(Vector3.UP,(k*2+j)*TAU/10)*1.92)
							f.stem(self,base,base+Vector3(.14,1.23,.11),.034,gold)
							f.ball(self,base+Vector3(.14,1.23,.11),Vector3.ONE*.13,blue)
			if g.id==19:
				f.ring(self,Vector3(0,1.98,0),.27,.043,gold).rotation.x=PI/2.
				f.stem(self,Vector3.UP*.47,Vector3.UP*1.98,.017,gold)
	if g.id==32:route()
	set_process(g.id in [2,31])

func _process(dt):
	# The drum demonstration runs in the dialogue, outside the exploration loop.
	if g.id==31:
		var pulse=g.a.app.byti.pulse
		for i in lights.size():
			var on=pulse.mode=="lute" and pulse.last>=0 and pulse.last%6==i
			lights[i].scale=Vector3.ONE*(.36 if on and i<5 else .105 if i==5 else .15)
	if g.a.app.ui.section!="play":return
	var close=g.a.at().distance_to(g.a.PLACES[g.id][3])<6.
	if close and not entered:
		if g.id==2:play_echo(false)
		elif g.a.app.rpg.phase("lastbeat")==3:play_echo(true)
	entered=close
	if g.id==2:
		var v=g.a.player().velocity
		var moving=Vector2(v.x,v.z).length()>.15
		if moving!=previous:drift=.74
		previous=moving
		drift=maxf(0.,drift-dt)
		var d=g.a.at()-g.a.PLACES[2][3]
		var ahead=Vector2(v.x,v.z).normalized()*.21 if moving else Vector2.RIGHT*sin(drift*4.24)*.22
		var p=(d*.07+ahead).limit_length(.43)
		reflection.position=Vector3(p.x,.507,p.y)
# Shared procedural PCM for a falling drop and the five sympathetic strings.
static var timbres={}
var source
func play_echo(strings):
	if g.a.quiet() or g.a.app.options.effects<=0.:return
	if not timbres.has(strings):
		var wave=AudioStreamWAV.new()
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		wave.mix_rate=18000
		var pcm=PackedByteArray()
		var notes=[220.,330.,440.,494.,330.] if strings else [550.]
		pcm.resize(int(wave.mix_rate*(1.84 if strings else .43))*2)
		for j in notes.size():
			var base=j*4680
			for i in (12100 if strings else 7500):
				var t=i/18000.
				var phase=TAU*notes[j]*t
				if not strings:phase*=1.+t*2.35
				var sample=(sin(phase)+sin(phase*2.001)*.16)*exp(-t*(8. if strings else 24.))*minf(1.,t*244.)
				var k=(base+i)*2
				pcm.encode_s16(k,clampi(pcm.decode_s16(k)+int(sample*12800),-32767,32767))
		wave.data=pcm
		timbres[strings]=wave
	if not source:
		source=AudioStreamPlayer3D.new()
		add_child(source)
		source.unit_size=4.
		source.max_distance=16.
		source.position=Vector3.UP
	source.stream=timbres[strings]
	source.volume_db=linear_to_db(.58*g.a.app.options.effects)
	source.play()

var guide_start=Vector3.ZERO
var guide_end=Vector3.ZERO
func route():
	var r=g.a.app.rpg
	var n=r.phase("returnflow")
	if n<1:return
	var f=g.f
	var p=r.echoes.destination()-g.a.PLACES[32][3]
	var end=g.floor_at(Vector3(p.x,0,p.y))
	var rim=f.mat("e9be78",.65)
	if r.echoes.roots():
		var bark=f.pbr("bark")
		for dx in [-3.,0.,3.]:
			var base=g.floor_at(end+Vector3(dx,0,-dx*.5))
			var tip=base+Vector3(.18,1.05+dx*.055,.05)
			f.stem(self,base-Vector3.UP*.13,tip,.22,bark)
			f.solid(self,base+Vector3.UP*.49,Vector3(.43,1.08,.43),0,true)
			for i in 5:
				var spread=Vector3.RIGHT.rotated(Vector3.UP,2.4*i+dx)
				var root=g.floor_at(base+spread*(.64+.07*i))
				f.stem(self,base+Vector3.UP*.24,root,.087,bark)
				f.ball(self,root,Vector3(.68,.24,.63),f.mat("496540"))
				if i>=3:continue
				var joint=tip+spread*.48+Vector3.UP*(.24+.06*i)
				var twig=joint+spread*.33+Vector3.UP*(.5+.11*i)
				f.stem(self,tip-Vector3.UP*.25,joint,.106,bark)
				f.stem(self,joint,twig,.053,bark)
				f.stem(self,joint,joint+Vector3.UP*.43-spread*.14,.028,bark)
				for k in 4:
					var v=base+spread*(.91+.2*k)+Vector3.RIGHT*.15*k
					var bulb=g.floor_at(v)+Vector3.UP*(.17+.1*sin(k))
					f.stem(self,g.floor_at(v),bulb,.012,f.mat("74995d"))
					f.ball(self,bulb,Vector3.ONE*.065,rim)
				if dx!=0.:
					f.ball(self,twig,Vector3(.087,.15,.087),f.mat("adda73",.27))
			if dx==0 and n>=2:
				f.ring(self,tip,.25,.034,rim)
				var shoot=tip+Vector3(.12,.73,0)
				f.stem(self,tip,shoot,.04,bark)
				for k in 4:
					f.ball(self,shoot+Vector3(.13 if k%2 else -.13,-k*.12,0),Vector3(.34,.14,.17),f.mat("9ddf62",.44)).rotation.z=.48 if k%2 else -.48
	else:
		var wet=f.mat("73c2ce",.45)
		for j in range(5,23):
			var step=end*j/23.+Vector3(.18,0,.2)*(1 if j%2 else -1)
			var pos=g.floor_at(step)+Vector3.UP*.052
			f.ball(self,pos,Vector3(.22,.06,.37),wet).rotation.y=-.91
			if j%2 and n==1:
				for k in 5:f.ball(self,pos+Vector3(-.15+.026*k,0,.04+.036*k),Vector3.ONE*.065,wet)
		if n==1:
			var leather=f.mat("a5522c")
			f.ball(self,end+Vector3.UP*.13,Vector3(.42,.27,.68),leather)
			f.cyl(self,end+Vector3(0,.27,-.13),.18,.43,leather)
			f.ring(self,end+Vector3(0,.49,-.13),.18,.025,rim)
	if n!=1:return
	f.ring(self,end+Vector3.UP*.13,1.,.017,rim)
	guide_start=Vector3.BACK.rotated(Vector3.UP,.98)*2.92
	guide_end=end-Vector3(1.,0,0)
	if g.spirits:guide(0.)

func guide(dt):
	if not g.spirits:return false
	var r=g.a.app.rpg
	var who=g.spirits[0]
	if guide_end==Vector3.ZERO:
		var home=Vector3.BACK.rotated(Vector3.UP,.98)*2.92
		var towards=home-Vector3(who.position.x,0,who.position.z)
		if towards.length_squared()<.001:return false
		if g.a.app.ui.section=="play":
			who.position=g.floor_at(who.position+towards.limit_length(dt*2.7))+Vector3.UP*.96
		who.pose(towards,1.,"WALKING",dt)
		return true
	var t=clampf(float(r.data.choices.get("escort",0)),0.,1.)
	var p=guide_start.lerp(guide_end,t)
	var d=g.a.at()-g.a.PLACES[32][3]
	var span=(guide_end-guide_start)
	if g.a.app.ui.section=="play" and not g.a.riding() and d.distance_to(Vector2(p.x,p.z))<9. and d.dot(Vector2(span.x,span.z).normalized())>p.dot(span.normalized())-1.6:
		t=move_toward(t,1.,dt*3.65/span.length())
		r.data.choices.escort=t
	who.position=g.floor_at(guide_start.lerp(guide_end,t))+Vector3.UP*.96
	who.pose(span,1.,"WALKING",dt)
	return true
