extends Node3D
# Small carved objects on the existing glade's terrain. Base stays below grade.
var rotor:Node3D
var clock:=0.
var style:String
var quiet:bool

func build(glade,d):
	var f=glade.f
	style=d.motif
	name="Pamatka"
	glade.add_child(self)
	position=glade.floor_at(Vector3(d.offset[0],0,d.offset[1]))
	quiet=glade.a.app.veil.reduced()
	var gold=f.mat("e9b65a",.32)
	var spark=f.mat("a1ffdb",1.3)
	var oak=f.pbr("bark")
	var rock=f.pbr("stone")
	rotor=f.group(self,Vector3.UP*1.25)
	for j in 8:
		var theta=j*PI*.25
		var point=Vector3(sin(theta),0,cos(theta))*1.12
		var y=glade.floor_at(position+point).y-position.y
		f.ball(self,point+Vector3.UP*y,Vector3(.32,.33,.31),rock if j%2 else gold)
	var width={"window":1.85,"pipes":1.92,"table":1.68,"scale":.24}.get(style,1.42)
	f.solid(self,Vector3.UP*.66,Vector3(width,2.1,.94 if style=="table" else .27))
	match style:
		"scale":
			f.cyl(self,Vector3.UP*.43,.08,1.66,oak)
			f.stem(rotor,Vector3.LEFT*.94,Vector3.RIGHT*.94,.045,gold)
			for s in [-1,1]:
				for j in [-1,1]:
					f.stem(rotor,Vector3(.75*s,0,0),Vector3(.75*s,-.56,.23*j),.013,gold)
				f.cyl(rotor,Vector3(.75*s,-.56,0),.24,.05,gold)
				if s==1:f.ball(rotor,Vector3(.75*s,-.47,0),Vector3(.16,.18,.18),f.mat("cc4924"))
		"pipes":
			for j in 7:
				var h=2.3-.26*mini(j,6-j)
				var x=(j-3)*.28
				f.cyl(self,Vector3(x,h*.5-.25,0),.105,h+.5,oak)
				f.cyl(self,Vector3(x,h-.16,0),.118,.052,gold)
				f.cyl(self,Vector3(x,h+.007,0),.083,.022,f.mat("172541"))
				f.ball(rotor,Vector3(x,.3-.13*mini(j,6-j),.18),Vector3.ONE*.065,spark)
		"table":
			f.box(self,Vector3.UP*.81,Vector3(1.7,.1,.97),oak)
			for s in [-1,1]:
				f.box(self,Vector3(.71*s,.27,0),Vector3(.14,1.08,.75),oak)
				f.cyl(self,Vector3(.53*s,.88,0),.19,.04,f.mat("ede1cc"))
			f.cyl(self,Vector3.UP*.99,.044,.26,gold)
			rotor.position.y=1.18
			f.ball(rotor,Vector3.ZERO,Vector3(.07,.17,.07),spark)
		"window":
			for s in [-1,1]:
				f.box(self,Vector3(s*.86,.74,0),Vector3(.15,2.77,.16),oak)
				f.box(self,Vector3(0,1.29+s*.78,0),Vector3(2.,.14,.18),oak)
				f.box(rotor,Vector3(s*.43,0,0),Vector3(.044,1.52,.05),gold)
			f.ring(rotor,Vector3.ZERO,.37,.025,spark).rotation.x=PI*.5
		"loop","wheel","sun":
			for j in [-1,1]:
				f.stem(self,Vector3(j*.74,-.49,0),Vector3.UP*1.25,.086,oak)
			f.ring(rotor,Vector3.ZERO,.89,.059,gold).rotation.x=PI*.5
			if style=="loop":
				f.ring(rotor,Vector3.ZERO,.79,.023,spark).rotation.x=.74
				f.ball(rotor,Vector3.RIGHT*.89,Vector3.ONE*.128,spark)
			else:
				for i in 12:
					var v=Vector3.UP.rotated(Vector3.BACK,i*PI/6.)
					f.stem(rotor,Vector3.ZERO,v*(1.12 if style=="sun" else .89),.031,gold if style=="sun" else oak)
					if style=="wheel":
						f.box(rotor,v*.89,Vector3(.29,.11,.44),oak).rotation.z=i*PI/6.
				f.ball(rotor,Vector3.ZERO,Vector3.ONE*.37,spark)
	set_process(not quiet)

func _process(dt):
	clock+=dt
	match style:
		"loop","wheel","sun":rotor.rotation.z=clock*(.3 if style=="wheel" else .13)
		"scale":rotor.rotation.z=.17*sin(clock*1.4)
		"pipes":rotor.position.y=1.25+.045*sin(clock*4.)
		"table":rotor.scale.y=1.+.2*sin(clock*10.)
		"window":rotor.rotation.y=.35*sin(clock*.74)

static func consequence(glade,d,ending):
	var name_key="Zmena_"+d.motif
	if glade.has_node(name_key):return
	var f=glade.f
	# Keep the new perch away from the golden apple hanging over the roots.
	var offset=Vector3(2.07,0,2.01) if d.motif=="scale" else Vector3(1.62,0,1.37)
	var p=f.group(glade,glade.floor_at(offset))
	p.name=name_key
	var gold=f.mat("ffc478",.69)
	var oak=f.pbr("bark")
	var green=f.mat("6fa356")
	var blue=f.mat("6de8d6",.72)
	var a=ending=="a"
	match d.motif:
		"scale","wheel":
			var h=1.35 if a else .7
			f.stem(p,Vector3.DOWN*.2,Vector3.UP*h,.045,oak)
			for j in 7:
				var v=Vector3(.23,h-.12*j,.06).rotated(Vector3.UP,j*2.7)
				f.stem(p,Vector3.UP*(v.y-.15),v,.021,oak)
				f.ball(p,v,Vector3(.27,.18,.29),green)
				if d.motif=="scale" and a:f.ball(p,v-Vector3.UP*.14,Vector3.ONE*.14,f.mat("d24828"))
				if d.motif=="wheel" and not a:f.ball(p,v+Vector3.UP*.15,Vector3(.14,.08,.08),gold)
		"table":
			var height=.81 if a else .38
			f.box(p,Vector3.UP*height,Vector3(1.54,.09,.63 if a else .38),oak)
			for s in [-1,1]:f.cyl(p,Vector3(.62*s,height*.45,0),.071,height+.2,oak)
			if a:f.cyl(p,Vector3.UP*.879,.17,.046,gold)
		"window":
			for s in [-1,1]:f.box(p,Vector3(s*.52,.6,0),Vector3(.09,1.64,.12),oak)
			f.box(p,Vector3.UP*1.4,Vector3(1.18,.09,.12),oak)
			if a:
				for i in 5:f.cyl(p,Vector3(.15*(i-2),1.08,0),.011,.38,gold)
		"pipes","sun","loop":
			var m=gold if a else blue
			for i in 12:
				if d.motif=="loop" and a and i in [1,2]:continue
				var v=Vector3(.52,0,0).rotated(Vector3.UP,i*TAU/12.)
				var h=.23 if d.motif=="loop" else .79+.39*cos(i*(1.5 if a else .52))
				f.cyl(p,v+Vector3.UP*(h*.5-.15),.041,h+.3,oak)
				f.ball(p,v+Vector3.UP*h,Vector3.ONE*.119,m)
