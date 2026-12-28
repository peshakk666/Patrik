extends RefCounted

const HUES=["a7e44c","84e3ff","c082ff"]

static func stone(f):
	if not f.mats.has("cliff"):
		var m=ShaderMaterial.new()
		m.shader=preload("res://pilgrimage/cliff.gdshader")
		m.set_shader_parameter("rock",f.pbr("stone").albedo_texture)
		m.set_shader_parameter("moss",f.pbr("dirt").albedo_texture)
		f.mats.cliff=m
	return f.mats.cliff

# Hexagonal prisms cut on a slant. Build a single two-sided collision mesh per vein.
static func vein(parent,f,at,k,height,solid=true):
	var key="vein"+str(k)
	if not f.mats.has(key):
		var m=ShaderMaterial.new()
		m.shader=preload("res://pilgrimage/mineral.gdshader")
		m.set_shader_parameter("mineral",Color(HUES[k]))
		f.mats[key]=m
	var st=f.surface()
	var rng=RandomNumberGenerator.new()
	rng.seed=41761+int(at.x*571)+int(at.z*1003)
	for j in 9:
		var az=j*2.4
		var axis=Vector3.RIGHT.rotated(Vector3.UP,az)
		var lean=rng.randf_range(.27,.94) if j else .13
		var h=height*(rng.randf_range(.29,.83) if j else 1.)
		var r=h*rng.randf_range(.077,.158)
		var base=axis.cross(Vector3.UP)*height*(.13 if j else 0.)-Vector3.UP*.13
		var tip=base+Vector3.UP.rotated(axis,lean)*h
		var low=[]
		var high=[]
		for i in 6:
			var v=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/6.+az).rotated(axis,lean)*r
			low.append(base+v)
			high.append(base.lerp(tip,.78+sin(i+az)*.046)+v*.91)
		for i in 6:
			var tone=Color(rng.randf_range(.17,.95),.12,.1)
			f.tri(st,low[i-1],low[i],high[i],tone)
			f.tri(st,low[i-1],high[i],high[i-1],tone)
			f.tri(st,high[i-1],high[i],tip,Color(1.-tone.r*.62,.98,.2))
	var cluster=f.finish(parent,st,f.mats[key],solid)
	cluster.position=at
	cluster.visibility_range_end=162.
	cluster.add_to_group("mineral_"+str(k))
	if solid:cluster.get_child(0).get_child(0).shape.backface_collision=true
	return cluster

# Interwoven three-lobed knot, oriented in the XY plane.
static func knot(parent,f,at,r,mat):
	var st=f.surface()
	var left
	var right
	for j in 145:
		var a=TAU*j/144.
		var v=Vector3(sin(a)+2.*sin(2.*a),cos(a)-2.*cos(2.*a),.39*sin(3.*a))
		var tangent=Vector3(cos(a)+4.*cos(2.*a),-sin(a)+4.*sin(2.*a),0).normalized()
		var offset=tangent.cross(Vector3.BACK)*.112
		var x=(v+offset)*r/3.
		var y=(v-offset)*r/3.
		if j:
			f.tri(st,left,right,y)
			f.tri(st,left,y,x)
			f.tri(st,y,right,left)
			f.tri(st,x,y,left)
		left=x
		right=y
	var n=f.finish(parent,st,mat)
	n.position=at
	return n
