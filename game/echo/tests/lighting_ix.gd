extends SceneTree
# Diagnostic only. Do not write to a player profile.
var w
var checks:=0
var bad:=0

func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	run.call_deferred()

func check(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		bad+=1

func paint(s,mode):
	w.options.weather=mode
	var hour=s.hours
	for i in 50:s.scenery(w,.15)
	s.apply_environment()
	check(s.hours==hour,"lighting never changes time")
	check(s.sun.transform.is_finite() and s.environment.fog_density>=0.,"light finite")

func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("chapter")
	check(w.ruins.castle.paving.size()==3,"all stone batches")
	for q in 4:
		w.preset(q)
		w.apply(false)
		var sampling=root.msaa_3d
		check(w.ruins.glow.shadow_enabled==(q>=2),"fire shadows "+str(q))
		w.old_world(w.ORIGIN+Vector2(-154.314,212.097))
		var v=w.village
		var s=v.weather
		s.hours=13.0
		check(s.sun.shadow_enabled==(q>0) and s.environment.glow_enabled==(q>0),"village preset")
		check(root.msaa_3d==sampling,"unchanged samples after entry")
		paint(s,1)
		var sunlit=s.sun.light_energy
		var direction=s.sun.rotation
		paint(s,9)
		check(s.daylight<.06 and s.sun.light_energy<sunlit*.6,"moonlight replaces afternoon")
		check(direction.distance_to(s.sun.rotation)>.2,"moon shadow direction")
		var moon_color=s.sun.light_color
		paint(s,11)
		check(s.sun.light_color.r>moon_color.r and s.sun.light_color.r>s.sun.light_color.b,"sunset")
		for mode in 13:paint(s,mode)
		w.options.mist=0.
		paint(s,4)
		check(not s.environment.fog_enabled,"fog off")
		w.options.mist=1.
		w.memory.rain=true
		paint(s,9)
		check(s.override_mode==1 and s.target_wet>.8,"rain overrides sky")
		w.memory.rain=false
		paint(s,0)
		check(s.daylight>.9 and s.override_mode==-1,"back to clock")
		w.arrive(w.START)
		check(root.msaa_3d==sampling,"unchanged samples after return")
		w.weather._process(.14)
		check(is_equal_approx(w.ruins.castle.paving[0].get_shader_parameter("damp"),w.weather.rain),"wet material")
	w.byti.record.reduced=true
	w.ruins.tick(.11,w.hero.position,true)
	var energy=w.ruins.glow.light_energy
	w.ruins.tick(.25,w.hero.position,true)
	check(energy==w.ruins.glow.light_energy,"quiet flame")
	print("LIGHT IX ",checks," checks, ",bad," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(1 if bad else 0)
