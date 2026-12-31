extends Node3D
const Model=preload("res://byti/relic.gd")
const Gem=preload("res://pilgrimage/gems.gd")
const Bird=preload("res://pilgrimage/bird.gd")
var d
var a
var f
var root
var mark
var halo
var sprouts=[]
var wheel
var rain
var ornament
var gold
var wood
var rock
var water
var phase=""
var light
var clock=0.
var actors=[]
func init(game):
	d=game
	a=d.a
	f=a.forge
	gold=f.mat("eec07c",1.25)
	wood=f.pbr("bark")
	rock=f.pbr("stone")
	water=f.mat("57babb",.36)
func invalidate():
	phase=""
	if is_instance_valid(root):root.free()
	actors.clear()
	sprouts.clear()
	wheel=null
	light=null
	ornament=null
func pos(id):
	var p=d.point(id)
	if d.zone()=="cave":return a.rpg.cave.at(p.y,p.x)
	return a.chapter.ground(p)
func group(id):
	return f.group(root,pos(id))
func refresh():
	invalidate()
	if not d.ready_to_play:return
	root=f.group(self)
	phase=d.zone()
	if phase!="cave":d.ways.build(root)
	match phase:
		"hrad":
			fire()
			rocks()
			if d.s.node=="coop.sun":hen("coop.latch",Vector3(1.,1.18,2.4))
		"obec":
			pond()
			garden()
		"cave":cave()
	halo=f.group(root)
	mark=a.rpg.tag(halo,"◆")
	mark.position.y=2.4
	f.ring(halo,Vector3.UP*.13,.5,.018,f.mat("81decf",1.1))
func bird(id,offset,scale_,holy=false):
	var b=Bird.new()
	b.holy=holy
	root.add_child(b)
	b.position=pos(id)+offset
	b.scale=Vector3.ONE*scale_
	actors.append(b)
	return b
func hen(id,offset):
	var b=d.r.make_hen(root)
	b.position=pos(id)+offset
	actors.append(b)
	return b
func fire():
	var s=d.s
	var bar=group("coop.latch")
	f.box(bar,Vector3(-.72,.76,0),Vector3(.19,1.67,.19),wood)
	f.box(bar,Vector3(-.58,1.24,0),Vector3(.78,.13,.14),gold)
	if s.has("gate") and not s.has("service"):Model.make(f,bar,"sticks",Vector3(-.44,.78,.12),.56)
	if s.node=="sad.navrat" or d.r.count_item("pip"):Model.make(f,root,"pip",Vector3(.61,.78,1.33),.48)
	var seat=pos("fire.seat")+Vector3(.34,.0,.23)
	f.ball(root,seat,Vector3(.87,.41,.76),rock)
	var pale=["f6db97","c792f1","73e7ac","faa44b","fff2db"]
	for i in 5:
		var v=Vector3(.74,.52,.0).rotated(Vector3.UP,i*TAU/5.)
		var m=f.mat(pale[i],2.65 if i<s.count() else .16)
		f.ball(root,v,Vector3(.12,.13 if i>=s.count() else .47,.12),m)
	if s.node=="elohim.epilog":
		ornament=f.group(root)
		for i in 72:
			f.ball(ornament,Vector3(1.09-i*.012,.4+i*.045,0).rotated(Vector3.UP,i*.21),Vector3.ONE*.065,gold)
	if s.has("sticks") and s.has("gate") and s.node=="coop.sun":
		f.light(root,pos("coop.latch")+Vector3.UP*2,"ffbb66",1.3,4.)
	if s.has("stay") and s.node in ["byti.volba","end.send"]:
		bird("fire.courier",Vector3.UP*.43,.48)
	if s.node=="byti.volba":
		var soil=group("fire.soil")
		f.cyl(soil,Vector3.UP*.04,.32,.1,f.mat("613d27"))
		f.ring(soil,Vector3.UP*.104,.28,.014,gold)
	if s.has("plant"):
		var sprout=f.group(root,Vector3(-2.2,0,-1.47))
		f.cyl(sprout,Vector3.UP*.06,.32,.13,f.mat("5f4737"))
		f.stem(sprout,Vector3.ZERO,Vector3(.2,.52,0),.018,gold)
		f.ball(sprout,Vector3(.16,.42,0),Vector3(.12,.27,.046),f.mat("ffecdf",.3)).rotation.z=-.42
		if d.record.get("morning",false):
			for i in [-1,1]:f.ball(sprout,Vector3(i*.11,.29,0),Vector3(.34,.14,.12),f.mat("87d988",.31)).rotation.z=i*.49
	if s.has("outside") and s.node in ["byti.host","byti.volba","end.gift","end.keep","end.sit","end.plant"]:hen("fire.hen",Vector3.UP*1.18)
	if s.node=="elohim.svedek":
		bird("fire.echo",Vector3(-1.,.9,6.1),.84)
		a.yaw=PI-.26
		a.zoom=12.
		a.follow(1.)
	a.ruins.witness.position=Vector3(2.83,0,.4) if s.node in ["elohim.misto","elohim.svedek"] else Vector3(1.02,0,2.1)
func rocks():
	for i in 3:
		var key=["rock.olivine","rock.quartz","rock.amethyst"][i]
		Gem.vein(root,f,pos(key),i,1.38,false)
	var kit=group("npc.martin")
	for i in [-1,0,1]:
		var v=Vector3(i*.68,.49,-.71)
		f.cyl(kit,v,.37,.55,f.mat("743944"))
		f.cyl(kit,v+Vector3.UP*.29,.398,.048,f.mat("bb9779"))
		for j in [-1,1]:f.ring(kit,v+Vector3.UP*.23*j,.376,.023,gold)
		if i:
			v.x*=1.33
			f.stem(kit,v, v+Vector3.UP*.91,.026,rock)
			f.cyl(kit,v+Vector3.UP*.92,.404,.027,f.mat("b98b42",.12)).rotation.z=i*.21
	var p=group("rock.spiral")
	for i in 38:
		var v=Vector3(.18+i*.052,.04+i*.008,0).rotated(Vector3.UP,i*.32)
		f.ball(p,v,Vector3(.35,.25,.35),gold if i%6==0 else rock)
	var fissure=group("rock.crack")
	if not d.s.has("sticks"):Model.make(f,fissure,"sticks",Vector3(0,1.05,.26),.73,2)
	for i in [-1,1]:f.ball(fissure,Vector3(i*.57,.75,-.53),Vector3(1.04,2.24,1.21),rock)
	f.light(fissure,Vector3.UP*.7,"ffc565",1.8,2.7)
func pond():
	var s=d.s
	var stone=group("pond.stone")
	f.ball(stone,Vector3.UP*.16,Vector3(.92,.56,.81),rock)
	f.ring(stone,Vector3.UP*.43,.15,.016,gold)
	var v=group("pond.willow")
	if not s.has("scope"):
		f.cyl(v,Vector3.UP*.43,.21,.9,wood)
		Model.make(f,v,"scope",Vector3.UP*1.38,.58)
	for i in range(-2,3):f.ball(root,pos("pond.ford")+Vector3(.38*i,.068,.19*cos(i)),Vector3(.46,.19,.39),rock)
	if s.has("now") or s.has("past") or s.has("light"):
		var b=bird("pond.water",Vector3(0,.35,-1.96),.52 if s.node=="voda.kure" else .85,true)
		b.scale.y=.045
		b.rotation.y=-.54
		if s.has("light"):f.light(v,Vector3.UP*1.56,"ffe0ad",2.4,3.8)
func garden():
	var s=d.s
	var fixed=s.has("checked")
	if a.veil.memory.garden.has("bed"):
		var channel=group("garden.drain")
		f.box(channel,Vector3(-1.48,.083,.0),Vector3(3.1,.09,.26),water)
		for j in 9:
			var leaf=f.group(channel,Vector3(-j*.32-.4,.022,.28+sin(j)*.065))
			f.cyl(leaf,Vector3.UP*.23,.021,.46,wood)
			for k in [-1,1]:
				f.ball(leaf,Vector3(k*.091,.32,.01),Vector3(.32,.092,.13),f.mat("97ba68")).rotation.z=.46*k
			sprouts.append(leaf)
	for i in 4:
		var v=pos("garden.sill")+Vector3(i*2.7,0,-2.)
		v=a.chapter.ground(a.flat(v))
		f.cyl(root,v+Vector3.UP*.9,.14,2.,wood,true)
		for j in 7:
			var p=v+Vector3(cos(j)*.82,2.3+sin(j*3)*.52,sin(j)*.82)
			f.ball(root,p,Vector3(1.85,1.78,1.66),f.mat(["477e51","669446","487e65"][j%3]))
			f.ball(root,p+Vector3(.46,-.72,.22),Vector3.ONE*.2,f.mat("ec7955",.24))
	var shelter=group("garden.shelter")
	for i in [-1,1]:
		for z in [-1,1]:f.cyl(shelter,Vector3(i*1.28,1,z),.075,2.22,wood)
		f.box(shelter,Vector3(.72*i,2.3,0),Vector3(1.61,.14,2.61),wood).rotation.z=-i*.36
	var bridge=group("garden.bridge")
	var trough=group("garden.drain")
	if s.has("open"):
		var beds=group("garden.bridge")
		for i in 6:
			var sprig=Vector3(.45*i-1,.21,-1.47+(.31*cos(i) if not fixed else 0.))
			f.cyl(beds,sprig,.08,.28,wood)
			f.ball(beds,sprig+Vector3.UP*.13,Vector3(.31,.22,.21),f.mat("85af54"))
	if s.has("drain"):
		f.box(trough,Vector3(2.3,.085,0),Vector3(5.52,.07,.45 if s.has("ration") else .82),water)
	else:
		for i in 8:f.ball(trough,Vector3(cos(i),.2,sin(i))*.41,Vector3(.53,.19,.3),f.mat("b98b4e"))
	for i in range(-3,4):
		var slab=f.box(bridge,Vector3(0,.19,.24*i),Vector3(1.3,.12,.199),wood)
		if i==1 and s.has("open") and not fixed:slab.rotation.z=.31
	for side in [-.58,.58]:
		f.box(bridge,Vector3(side,.085,0),Vector3(.1,.16,1.89),wood)
		for z in [-.71,.71]:
			f.cyl(bridge,Vector3(side,.26,z),.075,.94,wood)
			f.cyl(bridge,Vector3(side,.65,z),.082,.063,rock)
		f.box(bridge,Vector3(side,.702,0),Vector3(.085,.081,1.59),wood)
	var fence=group("garden.fence")
	for i in range(-5,6):
		if abs(i)<=1 and fixed and s.has("garden"):continue
		f.box(fence,Vector3(.32*i,.38,0),Vector3(.17,.79,.07),wood)
	var bowl=group("garden.feeder")
	f.cyl(bowl,Vector3.UP*.23,.37,.32,rock)
	if fixed or not s.has("ration"):f.cyl(bowl,Vector3.UP*.399,.32,.025,water)
	if fixed and s.has("ration"):
		f.cyl(bowl,Vector3(.52,.36,0),.22,.66,water)
		f.ring(bowl,Vector3(.72,.42,0),.21,.04,gold).rotation.x=PI*.5
	if s.has("council") or s.has("rain"):
		var stones=group("garden.stones")
		f.cyl(stones,Vector3.UP*.07,1.1,.08,water)
		for i in range(-3,4):f.cyl(stones,Vector3(.39*i,.135,.18*sin(i)),.19 if fixed else .098,.14,rock)
	if s.node=="sad.doma":Model.make(f,group("npc.chick"),"letter",Vector3(.22,.85,.25),.68)
	if s.has("q4"):
		if s.has("outside"):hen("npc.chick",Vector3(-.89,1.18,-1.31))
		for i in 5:bird("npc.chick" if i%2 else "garden.feeder",Vector3(cos(i),.36,.63*sin(i)),.42)
	if s.node=="sad.desti":
		rain=f.group(root,pos("garden.path"))
		var drops=[]
		for i in 610:
			var v=Vector3(7*sin(47*i),fmod(5.687*i,9.),7*cos(2*i))
			drops.append(Transform3D(Basis().scaled(Vector3(.015,.31,.015)),v))
		f.batch(rain,f.unit_ball,drops,f.mat("acddee",.65))
func cave():
	var s=d.s
	var cav=d.r.cave
	cav.key.hide()
	cav.lamp.light_energy=.33 if s.node=="coop.tma" else 2.64
	light=f.light(root,pos("coop.lamp")+Vector3.UP*1.6,"ffbe62",0. if s.node=="coop.tma" else 2.4,8.)
	light.shadow_enabled=true
	var bowl=group("coop.bowl")
	f.cyl(bowl,Vector3.UP*.42,.63,.74,rock)
	f.cyl(bowl,Vector3.UP*.8,.58,.051,water)
	if s.has("touch"):f.box(bowl,Vector3.UP*.83,Vector3(.12,.02,.68),gold)
	wheel=group("coop.wheel")
	wheel.position.y+=1.02
	f.ring(wheel,Vector3.ZERO,.89,.059,wood).rotation.x=PI*.5
	for i in 8:
		var p=Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/8.)
		f.stem(wheel,Vector3.ZERO,p*.94,.037,wood)
		f.box(wheel,p*.9,Vector3(.25,.21,.43),gold if i==0 else wood)
	if is_instance_valid(cav.hen):
		cav.hen.visible=not s.has("outside")
		cav.mark.hide()
		if s.node in ["coop.spolu","coop.sama","coop.doma"]:cav.escort=2.
		elif not s.has("proof"):cav.escort=36.
		if s.has("stay") and s.node!="coop.doma":cav.escort=36.
		if cav.escort==36. and cav.hen.visible:
			var hoop=f.ring(root,pos("npc.ornithus")+Vector3(0,1.85,-.54),.63,.042,gold)
			hoop.rotation.x=PI*.5
			hoop.visible=s.node!="coop.tma"
func update(dt):
	if phase!=d.zone():refresh()
	if not is_instance_valid(root):return
	clock+=dt
	if sprouts:
		var age=a.memory.time-float(a.veil.memory.garden.get("bed",0.))
		for sprout in sprouts:sprout.scale=Vector3.ONE*clampf(.27+age/85.,.27,1.)
	if is_instance_valid(rain):rain.position.y=pos("garden.path").y+fmod(-clock*6.,3.)
	if is_instance_valid(wheel):wheel.rotation.z=-TAU*clock/5.
	if is_instance_valid(ornament) and not d.record.get("reduced",false):ornament.rotation.y=clock*.53
	for b in actors:b.animate(Vector3.ZERO,0.,dt)
	if d.s.has("plant") and not d.record.get("morning",false) and int(a.options.atmosphere)==0 and a.memory.time>d.record.get("planted_at",0):
		d.record.morning=true
		refresh()
	var id=d.target()
	if d.s.db.objects[id].zone=="cave" and phase!="cave":id="coop.latch"
	halo.visible=false
	if phase!=d.s.db.objects[id].zone or d.s.has("witness") or d.hidden or a.ui.section!="play":return
	halo.position=pos(id)
	var dist=d.here().distance_to(d.point(id))
	halo.visible=dist<38. and a.tracker.focus=="flames"
	mark.text="?" if d.s.node.begins_with("plamen.") or d.s.node=="ohen.intro" else "!" if d.s.node.ends_with("navrat") or d.s.node=="coop.return" else "◆"
	mark.modulate=Color("f7c366" if mark.text!="◆" else "95e5f4")
	mark.pixel_size=.0058*clampf(1.1-.017*dist,.5,1.)*(1. if d.record.get("reduced",false) else 1.+.055*sin(3.*clock))
