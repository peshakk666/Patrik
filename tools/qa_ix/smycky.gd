extends SceneTree
# Run with a display and Dummy audio to exercise the normal (non-headless)
# AudioStreamPlayer code. This only tests playback state, not the sound quality.
var checks:=0
var bad:=0

func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes" or DisplayServer.get_name()=="headless":
		quit(2)
		return
	run.call_deferred()

func check(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		bad+=1

func streams(v,label):
	var a=v.get_node("Atmosfera")
	for stream in [a.music,a.mist,v.weather.audio.wind,v.weather.audio.night,v.weather.audio.rain,v.weather.audio.birds]:
		check(stream.playing and not stream.stream_paused,label+" loop "+str(stream.get_path()))
	check(not v.weather.audio.thunder.playing,label+" no thunder on reentry")

func run():
	RenderingServer.render_loop_enabled=false
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	await physics_frame
	var steps=w.sound.steps
	for kind in ["trail","leaf","wood","rock"]:
		steps.reset()
		steps.echoing=true
		var idx=steps.index
		for i in 21:steps.advance(.02,.08,kind,1.)
		var channel=steps.channels[idx]
		check(channel.playing and channel.stream in steps.clips[kind],kind+" surface")
		check(steps.decay>0.,kind+" echo armed")
		steps.advance(.16,0.,kind,1.)
		check(steps.echo.playing,kind+" delayed reflection")
		steps.advance(.01,0.,kind,0.)
		check(not steps.echo.playing and not channel.playing,kind+" muted")
	w.old_world(w.ORIGIN+Vector2(-154.314,212.097))
	var v=w.village
	await physics_frame
	await physics_frame
	streams(v,"arrival")
	v.get_node("Atmosfera").mist.stop()
	v.weather.audio.birds.stop()
	w.arrive(w.START)
	await physics_frame
	await physics_frame
	check(w.sound.ear.is_current(),"listener back")
	for src in w.sound.voices.values():check(src.playing,"castle loop "+str(src.get_path()))
	w.old_world()
	await physics_frame
	await physics_frame
	check(v==w.village,"same scene")
	streams(v,"return")
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	print("LISTEN IX ",checks," checks, ",bad," errors")
	quit(bad)
