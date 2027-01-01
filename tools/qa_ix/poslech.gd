extends "res://echo/tests/codex.gd"
# Isolate the instrument from music, weather, speech and UI. No microphone input.
func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	var r=w.rpg
	for id in ["path_house","path_call","path_last","path_infinite","path_garden","path_morning","path_apple"]:
		r.data.log[id]=3
		r.data.choices[id]="b" if id in ["path_house","path_garden","path_last"] else "a"
		r.data.heard.append(id)
	w.old_world(w.ORIGIN+w.wild.PLACES[0][3]+Vector2(1.6,3.8))
	w.wild.stream()
	for f in 45:await physics_frame
	var bus=AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"QAStrings")
	var capture=AudioEffectCapture.new()
	capture.buffer_length=9.
	AudioServer.add_bus_effect(bus,capture)
	var visits=r.paths.visits
	var scene=w.wild.active[0].get_node("Navrat")
	b.record.reduced=true
	w.options.effects=.8
	visits.play_song()
	for v in scene.voices:v.bus="QAStrings"
	await create_timer(6.6).timeout
	expect(scene.beat==7 and scene.voices.size()==7,"whole phrase, reduced motion")
	var frames=capture.get_frames_available()
	var sound=capture.get_buffer(frames)
	var peak=0.
	var active_frames=0
	for frame in sound:
		var amp=maxf(absf(frame.x),absf(frame.y))
		peak=maxf(peak,amp)
		if amp>.001:active_frames+=1
	print("MIX ",frames," frames, ",active_frames," active, peak ",peak,", rate ",AudioServer.get_mix_rate())
	expect(active_frames>AudioServer.get_mix_rate() and peak<1.,"spatial active_frames")
	if OS.get_environment("IX_DEMO")!="" and peak>0.:
		var out=AudioStreamWAV.new()
		out.format=AudioStreamWAV.FORMAT_16_BITS
		out.mix_rate=roundi(AudioServer.get_mix_rate())
		out.stereo=true
		var pcm=PackedByteArray()
		pcm.resize(frames*4)
		for j in frames:
			pcm.encode_s16(j*4,roundi(sound[j].x*32767.))
			pcm.encode_s16(j*4+2,roundi(sound[j].y*32767.))
		out.data=pcm
		expect(out.save_to_wav(OS.get_environment("IX_DEMO"))==OK,"wav")
	w.options.effects=0.
	visits.play_song()
	for i in 12:await physics_frame
	capture.clear_buffer()
	await create_timer(.95).timeout
	var silent=true
	for frame in capture.get_buffer(capture.get_frames_available()):
		if frame.length_squared()>.000001:silent=false
	expect(silent and scene.beat>=2,"muted effects")
	AudioServer.remove_bus(bus)
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	print("POSLECH ",checks," checks, ",errors," errors")
	quit(errors)
