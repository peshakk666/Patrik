extends RefCounted
# Mesh origin is at the foot, the skirt sinks into the DMR. No non-uniform body scale.
var f
var material=ShaderMaterial.new()
var forms=[]
var rng=RandomNumberGenerator.new()
func setup(factory):
	f=factory
	material.shader=preload("res://labyrinth/cliff.gdshader")
	material.set_shader_parameter("stone",preload("res://labyrinth/Diffuse.jpg"))
	material.set_shader_parameter("grain",preload("res://labyrinth/nor_gl.jpg"))
	material.set_shader_parameter("pores",preload("res://labyrinth/arm.jpg"))
	rng.seed=40122
	for i in 26:
		var mesh=sculpt(i)
		var shape=mesh.create_trimesh_shape()
		shape.backface_collision=true
		forms.append([mesh,shape])

func sculpt(k):
	var mouth=k==24
	var roof=k==25
	var r=3.55+k%6*.88 if k<24 else 2.45 if mouth else 6.
	var height=11.+(k*17)%29 if k<24 else 13. if mouth else 4.1
	var stretch=.81+rng.randf()*.46
	var lean=rng.randf_range(-.21,.17)
	var st=f.surface()
	var last=[]
	var layers=[-.42,-.06,.09,.19,.23,.26,.34,.54,.56,.63,.79,.86,.92,.968,1.]
	var widths=[1.11,1.04,.94,.96,.89,1.,1.02,.92,.86,.97,.94,.87,.82,.71,.46]
	var tint=Color("dfd5d4").lerp(Color("fff7ec"),rng.randf())
	var crack=rng.randi_range(1,18)
	for j in layers.size():
		var row=[]
		var t=layers[j]
		for i in 20:
			var a=TAU*i/20.
			var ridge=.09*cos(a*3.+k)+.048*sin(7*a+j*.19+k)-(.18 if i==crack else 0.)
			# Joint planes align vertically. Wind hollows the softer beds below the ledges.
			var joint=pow(maxf(0.,cos(a*3.+k*.87+.3*t)),12.)
			var hollow=joint*(.09+.13*(1.-absf(.46-t)))+.055*sin(k*1.21+t*17.+a)
			if k in [24,25]:hollow*=.32
			var w=r*maxf(.235,widths[j]+ridge+cos(k+a)*.105*t-hollow)
			var dx=w*signf(cos(a))*pow(absf(cos(a)),.56+.105*(k%5))+lean*r*t
			if mouth:dx=clampf(dx,-2.36,2.36)
			var dz=w*signf(sin(a))*pow(absf(sin(a)),.56+.09*((k+3)%5))*stretch
			var y=t*height+minf(r*.12,height*.09)*(.56*sin(a*2.+k+t)+.38*cos(5.*a+.24*j))
			if k<24:
				y-=smoothstep(.76,1.,t)*r*(.47+.41*cos(a*2.+k))
				if j in [3,4,5]:dx*=.88+.06*sin(k)
			row.append(Vector3(dx,y,dz))
		if j>0:
			for i in 20:
				var c=tint.darkened(.29 if j in [4,8] or i==crack else rng.randf_range(.0,.06))
				f.tri(st,last[i-1],last[i],row[i],c)
				f.tri(st,last[i-1],row[i],row[i-1],c)
		last=row
	for i in 20:
		f.tri(st,last[i-1],last[i],Vector3(lean*r,height+.24,0),tint)
	return st.commit()

func place(n,pos,kind,rot):
	var mesh=f.show_mesh(n,forms[kind][0],pos,Vector3.ONE,material)
	mesh.rotation.y=rot
	var body=StaticBody3D.new()
	body.collision_layer=4
	mesh.add_child(body)
	var col=CollisionShape3D.new()
	col.shape=forms[kind][1]
	body.add_child(col)
	return mesh
