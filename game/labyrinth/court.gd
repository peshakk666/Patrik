extends RefCounted
# Fragments of laid stone. Sample the live ground at each slab and tilt on the approach.
var geo
var f
var rolls=RandomNumberGenerator.new()
var slabs=[[],[],[]]
var gold=[]
func lay(p,yaw,width,depth):
	var mid=geo.ground(p.x,p.y)
	var x=geo.ground(p.x+.24,p.y)-mid
	var z=geo.ground(p.x,p.y+.24)-mid
	var axis=z.cross(x).normalized()
	var basis=Basis(Quaternion(Vector3.UP,axis))*Basis(Vector3.UP,yaw+rolls.randf_range(-.047,.047))
	var size=Vector3(width,.103,depth)*rolls.randf_range(.89,.99)
	slabs[rolls.randi()%3].append(Transform3D(basis.scaled_local(size),mid-axis*rolls.randf_range(.018,.04)))

func strip(a,b):
	var d=(b-a).normalized()
	var side=d.orthogonal()
	var count=ceili(a.distance_to(b)/.63)
	for i in count:
		for j in range(-2,3):
			if rolls.randf()<.05+.07*j*j:continue
			var p=a.lerp(b,(i+.32+.23*(j%2))/count)+side*j*.53
			if p.length()<3.68:continue
			lay(p,-d.angle(),.63,.526)

func build(c):
	f=c.f
	geo=c.geo
	rolls.seed=8155
	# Radial opus and fine bronze ties around the older fire bed.
	for i in 5:
		var radius=1.84+i*.39
		var n=roundi(TAU*radius/.62)
		for j in n:
			if i>2 and rolls.randf()<.09*i:continue
			var t=TAU*(j+i*.37)/n
			lay(Vector2(cos(t),sin(t))*radius,-t,.39,.61)
			if not i and j%2==0:
				gold.append(Transform3D(Basis(Vector3.UP,-t).scaled_local(Vector3(.28,.019,.036)),Vector3(cos(t)*radius,.043,sin(t)*radius)))
	strip(Vector2(28,-16),Vector2(-11,-15))
	strip(Vector2(-11,-15),Vector2(-11,-3))
	strip(Vector2(-14,-3),Vector2.ZERO)
	strip(Vector2.ZERO,Vector2(19,-2))
	var rock=f.pbr("stone")
	for j in 3:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://labyrinth/flagstone.gdshader")
		mat.set_shader_parameter("tint",Color(["978f84","bbb29f","a19891"][j]))
		mat.set_shader_parameter("face",rock.albedo_texture)
		mat.set_shader_parameter("chips",rock.normal_texture)
		mat.set_shader_parameter("grit",rock.roughness_texture)
		c.paving.append(mat)
		var patch=f.batch(c,f.unit_box,slabs[j],mat,76)
		patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.batch(c,f.unit_box,gold,f.mat("ffbb58",.54),34)
	for i in 2:
		var start=(c.BABA if i==0 else c.EAST)[0]
		var point=start+Vector3.BACK*1.65
		c.timber.append(Transform3D(Basis.from_scale(Vector3(.097,1.58,.11)),point+Vector3.UP*.77))
		c.timber.append(Transform3D(Basis.from_scale(Vector3(1.48,.46,.12)),point+Vector3.UP*1.32))
		var sign=Label3D.new()
		c.add_child(sign)
		sign.text="‹   BABA" if not i else "PANNA   ›"
		sign.font_size=42
		sign.pixel_size=.0057
		sign.position=point+Vector3(0,1.32,.081)
		sign.modulate=Color("f7dea7")
		sign.outline_size=5
		sign.visibility_range_end=19
		sign.double_sided=true
		f.ball(c,point+Vector3.UP*1.66,Vector3(.1,.18,.1),f.mat("ffb55d",1.3))
	# Broken joist holes, rubble and lintels at the remains of the residence.
	for j in 10:
		var p=geo.ground(1.+j*1.78,-23.34)
		c.metal.append(Transform3D(Basis.from_scale(Vector3(.29,.31,.14)),p+Vector3.UP*2.35))
		if j%3==0:c.timber.append(Transform3D(Basis.from_scale(Vector3(.21,.21,.9)),p+Vector3.UP*2.35))
		for k in 6:
			var q=geo.ground(p.x+rolls.randf_range(-.84,.85),p.z+rolls.randf_range(.05,1.41))
			c.cuts.append(Transform3D(Basis(Vector3.UP,k*2.4).scaled_local(Vector3(.58,.24,.31)*rolls.randf_range(.4,1.2)),q))
