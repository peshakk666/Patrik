extends RefCounted

# Small embodiments of the three village parables. Parent is the active chapter.
static func build(f,parent,point,index):
	var n=f.group(parent,point)
	var wood=f.pbr("bark")
	var gold=f.mat("f3bb6c",1.3)
	var green=f.mat("497d60",.12)
	if not f.mats.has("tarn"):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://veil/tarn.gdshader")
		f.mats.tarn=mat
	var pond=f.mats.tarn
	var moon=f.mat("90f8ea",.62)
	match index:
		0:
			# A shallow reflecting bowl. The rings lead the eye to the lamp.
			var v=Vector3(0,.15,-1.47)
			f.cyl(n,v-Vector3.UP*.13,1.36,.41,f.pbr("stone"))
			f.cyl(n,v+Vector3.UP*.09,1.26,.026,pond)
			f.ring(n,v+Vector3.UP*.095,1.27,.046,f.mat("b4864a"))
			for r in [.92,1.18]:
				f.ring(n,v+Vector3.UP*.106,r,.008,moon)
			for i in 35:
				var pos=v+Vector3(1.36,0,0).rotated(Vector3.UP,2.399*i)
				if i%4==0:f.ball(n,pos,Vector3(.39,.24,.31),f.pbr("stone"))
				elif pos.z< -1.72:
					var tip=pos+Vector3(.11,.47+.24*sin(i),.04)
					f.stem(n,pos,tip,.015,green)
					f.ball(n,tip,Vector3(.05,.19,.05),wood)
			var a=Vector3(1.48,-.41,-1.75)
			var b=Vector3(1.76,1.92,-1.49)
			var c=Vector3(0,2.77,-1.49)
			f.stem(n,a,b,.21,wood)
			f.stem(n,b,c,.107,wood)
			f.solid(n,Vector3(1.59,1,-1.62),Vector3(.44,2.15,.44),0,true)
			for i in 17:
				var p=b.lerp(c,float(i)/17)+Vector3(cos(i),.3,sin(i))*.51
				f.ball(n,p,Vector3(.85,.51,.63),green)
				f.stem(n,p,p+Vector3(.12,-.98+.43*sin(i*3.),0),.014,green)
			f.stem(n,c,c-Vector3.UP*.62,.018,wood)
			f.cyl(n,c-Vector3.UP*.7,.135,.32,gold)
			f.show_mesh(n,f.unit_cone,c-Vector3.UP*.46,Vector3(.49,.21,.49),wood)
			f.light(n,c-Vector3.UP*.96,"ffc15c",2.4,4.)
		2:
			for i in [-1,1]:
				f.box(n,Vector3(i*.99,.17,-1.),Vector3(.26,.64,.59),wood)
			f.box(n,Vector3(0,.47,-1.),Vector3(2.84,.12,.58),wood,true)
			for j in 3:
				f.box(n,Vector3(0,.67+j*.17,-1.27),Vector3(2.81,.16,.086),wood,true)
			f.box(n,Vector3(.82,.55,-1.),Vector3(.32,.021,.41),f.mat("f7ead1")).rotation.y=.34
			for i in 3:f.ball(n,Vector3(-.77+i*.12,.59,-1.),Vector3.ONE*.083,moon)
		3:
			for i in [-1,1]:
				f.box(n,Vector3(.4,.1,-1.5+i*.47),Vector3(3.21,.46,.13),wood,true)
			f.box(n,Vector3(.4,.22,-1.5),Vector3(3.14,.056,.89),pond)
			var center=Vector3(1.12,1.,-1.42)
			for k in [-1.,1.]:f.ring(n,center+Vector3.BACK*k*.21,.92,.05,wood).rotation.x=PI*.5
			for k in 12:
				var a=k*TAU/12
				var v=Vector3(cos(a),sin(a),0)
				f.stem(n,center,center+v*.93,.04,wood)
				f.box(n,center+v*.96,Vector3(.23,.071,.57),wood).rotation.z=a
			f.stem(n,center-Vector3.BACK*.54,center+Vector3.BACK*.54,.117,gold)
			f.solid(n,center,Vector3(1.74,1.78,.44))
			for j in 7:
				f.ball(n,Vector3(-.73+.18*cos(j*2.7),.39,-1.9+j*.151),Vector3.ONE*.16,f.mat("b84327",.27))
