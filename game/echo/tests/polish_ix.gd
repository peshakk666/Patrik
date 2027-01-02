extends SceneTree
# Camera filter and mixer probes in an isolated profile, without a sound device.
const Follow=preload("res://echo/follow_height.gd")
var bad:=0
var checks:=0

func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()

func check(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		bad+=1

func offset(fps:int,reduced:bool)->float:
	var f=Follow.new()
	f.frame(Vector3.ZERO,0.,reduced)
	for n in int(fps*.2):
		var pos=Vector3(float(n)/fps,.18,-float(n)/fps)
		var a=f.frame(pos,1./fps,reduced)
		check(a.x==pos.x and a.z==pos.z and a.y>0. and a.y<pos.y,"only Y follows")
	return f.center_y

func run():
	for reduced in [false,true]:
		check(is_equal_approx(offset(30,reduced),offset(120,reduced)),"rate invariant")
	var f=Follow.new()
	f.frame(Vector3.ZERO,.1)
	check(f.frame(Vector3.UP,.001).y>=.75,"bounded offset")
	check(f.frame(Vector3.ONE*80.,.01)==Vector3.ONE*80.,"warp resets")
	check(f.frame(Vector3.ONE*80.4,.3).is_equal_approx(Vector3.ONE*80.4),"resume resets")
	var s=preload("res://echo/soundscape.gd").new()
	root.add_child(s)
	s.setup({"ambience":.85,"effects":.8,"music":.75})
	var basis=Basis(Vector3.UP,1.43)
	var p=Vector3(-72,2,-98)
	for i in 120:s.tick(.02,p,0.,Color.GREEN,basis)
	var day=s.mix_levels.duplicate()
	check(s.ear.transform.basis.is_equal_approx(basis) and s.ear.position==p+Vector3.UP,"listener follows view")
	check(s.steps.echoing and s.zone=="skály","stone echo")
	for i in 120:s.tick(.02,p,0.,Color.GREEN,basis,0.,1.)
	check(s.mix_levels.night>day.night and s.mix_levels.birds<day.birds*.1,"night mix")
	for i in 120:s.tick(.02,p,0.,Color.GREEN,basis,1.,0.)
	check(s.mix_levels.wind>day.wind and s.mix_levels.birds<day.birds*.4,"rain mix")
	s.options.ambience=0.
	s.tick(.01,Vector3(10,0,10),0.,Color.GREEN)
	check(s.mix_levels.wind==0. and not s.steps.echoing,"mute and leave zone")
	var steps=s.steps
	for i in 10:steps.advance(.02,.07,"trail",.8)
	check(steps.stride>0.,"walking")
	steps.decay=.1
	steps.advance(.02,20.,"rock",.8)
	check(steps.stride==0. and steps.decay==0.,"no phantom step on transfer")
	steps.advance(.02,.05,"wood",.8)
	steps.decay=.04
	steps.advance(.02,.05,"wood",0.)
	check(steps.stride==0. and steps.decay==0.,"mute cancels echo")
	s.queue_free()
	await process_frame
	print("POLISH IX ",checks," checks, failures ",bad)
	quit(bad)
