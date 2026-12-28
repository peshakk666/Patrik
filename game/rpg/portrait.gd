extends SubViewportContainer
# A separate 3D world prevents the portrait from changing the level's light list.
var hen
var time=0.
func setup(r):
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	position=Vector2(0,0)
	size=Vector2(400,561)
	var vp=SubViewport.new()
	vp.own_world_3d=true
	vp.transparent_bg=true
	vp.size=Vector2i(400,561)
	vp.msaa_3d=Viewport.MSAA_2X
	add_child(vp)
	var cam=Camera3D.new()
	vp.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=3.63
	cam.position=Vector3(0,1.35,6.8)
	cam.look_at(Vector3(0,.29,0))
	cam.current=true
	for row in [[Vector3(-3,4,4),"ffdb9c",1.94],[Vector3(3,2,-2),"96dcff",2.],[Vector3(4,0,3),"dfafea",.64]]:
		var light=DirectionalLight3D.new()
		vp.add_child(light)
		light.light_energy=row[2]
		light.light_color=Color(row[1])
		light.position=row[0]
		light.look_at(Vector3.ZERO)
	var f=r.app.forge
	var p=Vector3(0,.54,-1.34)
	var gold=f.mat("e9b65a",.7)
	for j in 3:f.ring(vp,p,.916+.121*j,.006 if j else .023,gold).rotation.x=PI*.5
	for j in 48:
		var b=Vector3.UP.rotated(Vector3.BACK,TAU*j/48.)
		f.stem(vp,p+b*1.04,p+b*(1.16 if j%4 else 1.34),.006,gold)
	hen=r.make_hen(vp)
	hen.rotation.y=2.66
	hen.position.y=-.12
func _process(dt):
	if not is_instance_valid(hen):return
	time+=dt
	hen.animate(Vector3.ZERO,0.,dt)
	hen.rotation.y=2.66+.11*sin(time)
	hen.head.rotation.z=.074*sin(time*1.7)
