extends RefCounted
# The inventory viewport and the physical, collectible props share the same meshes.
static func make(f,parent,id,at,scale_=1.,count=1):
	var node=f.group(parent,at)
	node.name="Relic_"+id
	node.scale=Vector3.ONE*scale_
	var bronze=f.mat("b77839")
	var gold=f.mat("f3bb64",.48)
	var silver=f.mat("99c8dc",.07)
	var dark=f.mat("243348")
	var wood=f.mat("8b5130")
	var leaf=f.mat("6ab985",.18)
	if id.begins_with("feather"):
		var colors=["f5d399","b9e8ef","e29bd6","9fdcc1"]
		var vane=f.mat(colors[int(id.right(1))%4],.32)
		f.stem(node,Vector3(0,-.8,0),Vector3(0,.82,0),.02,gold)
		for side in [-1,1]:
			for i in 16:
				if side<0 and i in [3,10]:continue
				var y=i*.07-.56
				var v=Vector3(side*.24*sin((i+1)*.177),y+.22,0)
				f.stem(node,Vector3(0,y,0),v,.028,vane if i<13 else gold)
		node.rotation.z=-.42
		return node
	match id:
		"scope":
			for z in [-.09,.09]:
				f.ring(node,Vector3.BACK*z,.482,.065,bronze).rotation.x=PI*.5
			f.ring(node,Vector3.ZERO,.495,.046,gold).rotation.x=PI*.5
			for i in 8:
				var p=Vector3.UP.rotated(Vector3.BACK,TAU*i/8.)
				f.stem(node,p*.35,p*.47,.019,gold)
				f.ball(node,p*.49+Vector3.BACK*.14,Vector3.ONE*.068,silver)
			f.stem(node,Vector3.DOWN*.49,Vector3.DOWN*.94,.063,wood)
			f.cyl(node,Vector3.DOWN*.94,.076,.084,gold)
			node.rotation.z=-.43
		"whistle":
			f.cyl(node,Vector3.ZERO,.143,1.31,silver)
			for y in [-.58,.22,.46,.59]:f.ring(node,Vector3.UP*y,.15,.024,gold)
			for i in 4:f.ball(node,Vector3(0,.09-.15*i,.154),Vector3(.084,.093,.038),dark)
			f.ring(node,Vector3.UP*.77,.115,.023,bronze).rotation.x=PI*.5
			node.rotation.z=-.52
		"sticks":
			for i in count:
				var rod=f.group(node,Vector3(.03,0,i*.108))
				rod.rotation.z=-.48 if i==0 else .54
				f.cyl(rod,Vector3.ZERO,.046,1.56,wood)
				f.ball(rod,Vector3.UP*.78,Vector3(.134,.192,.134),bronze)
				for k in 6:f.ring(rod,Vector3.UP*(-.68+.051*k),.05,.011,gold)
		"old_coin":
			f.cyl(node,Vector3.ZERO,.6,.11,bronze).rotation.x=PI*.5
			f.ring(node,Vector3.BACK*.066,.5,.031,gold).rotation.x=PI*.5
			f.ball(node,Vector3.BACK*.076,Vector3(.27,.57,.047),gold).rotation.z=.39
		"letter","mud_note":
			var paper=f.mat("ebd196")
			f.box(node,Vector3.ZERO,Vector3(1.13,.91,.08),paper)
			for y in [-.43,.43]:f.cyl(node,Vector3.UP*y,.079,1.2,paper).rotation.z=PI*.5
			for i in 5:f.box(node,Vector3(-.14,.24-i*.111,.054),Vector3(.53+.09*cos(i),.021,.013),wood)
			f.cyl(node,Vector3(.34,-.16,.093),.14,.065,f.mat("b63b40")).rotation.x=PI*.5
			f.ball(node,Vector3(.34,-.16,.13),Vector3(.08,.14,.044),gold)
			node.rotation.z=.16
		"wind_seed","pip","acorn","seed","echo","apple":
			var fruit=f.mat("e6643c" if id=="apple" else "bc6d34")
			f.ball(node,Vector3.DOWN*.13,Vector3(.63 if id!="apple" else 1.,.94,.66),fruit)
			f.stem(node,Vector3.UP*.18,Vector3(.14,.55,0),.033,wood)
			f.ball(node,Vector3(-.046,.48,0),Vector3(.52,.22,.117),leaf).rotation.z=-.29
			if id=="acorn":f.cyl(node,Vector3.UP*.18,.36,.19,wood)
			else:
				for i in 7:
					var v=Vector3(0,.19-i*.095,.33-.02*(i-3)**2)
					f.ball(node,v,Vector3.ONE*.048,gold)
		"water","fox_drop","dust":
			f.ball(node,Vector3.DOWN*.17,Vector3(.91,.97,.91),f.mat("4bcdda" if id in ["water","fox_drop"] else "efa960",.48))
			f.cyl(node,Vector3.UP*.36,.19,.33,silver)
			f.cyl(node,Vector3.UP*.57,.17,.126,wood)
			f.ring(node,Vector3.UP*.47,.2,.04,gold)
			for i in 4:f.ball(node,Vector3(.17,-.03-i*.081,.42),Vector3.ONE*.057,silver)
		_:
			for i in range(-1,2):
				var v=f.group(node,Vector3(i*.22,-abs(i)*.15,0))
				v.rotation.z=-i*.4
				f.box(v,Vector3.ZERO,Vector3(.3,.72,.28),f.mat("f67c45" if id=="ember" else "9caeff",.62)).rotation.y=.52
				f.show_mesh(v,f.unit_cone,Vector3.UP*.48,Vector3(.36,.26,.36),gold if i else silver)
	return node
