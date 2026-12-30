extends SceneTree
var fail=0
var count=0
var w
func _initialize():run.call_deferred()
func expect(b,title):
	print("PASS " if b else "FAIL ",title)
	count+=1
	if not b:fail+=1
func shot(name):
	if DisplayServer.get_name()=="headless":return
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/workspace/"+name+".png")
func run():
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.ui.settings()
	var v=w.voice
	v.menu()
	await shot("Zvuk")
	var sliders=w.ui.card.find_children("*","HSlider",true,false)
	for s in sliders:s.value=48
	expect(sliders.size()==7 and w.options.music==.48 and w.options.master==.48 and w.options.voice==.48 and w.options.effects==.48 and w.options.ambience==.48 and w.options.ui_volume==.48 and w.options.duck==.48,"sliders")
	var restore=JSON.parse_string(FileAccess.get_file_as_string("user://ether.json"))
	expect(restore.voice==.48,"persist")
	v.reset_mix()
	expect(w.options.duck==.15,"reset")
	w.start("forest")
	var studio=v.studio
	studio.open()
	await process_frame
	await shot("Studio")
	expect(studio.visible and studio.current in v.lines and v.lines.size()>300,"studio")
	studio.text.text="Zkouška"
	studio.store()
	expect(v.show_text(studio.current)=="Zkouška","edit")
	studio.close()
	# Synthetic signal fixture. No speech shipped.
	var tone=AudioStreamWAV.new()
	tone.mix_rate=16000
	tone.format=AudioStreamWAV.FORMAT_16_BITS
	var pcm=PackedByteArray()
	pcm.resize(96000)
	for i in 48000:pcm.encode_s16(i*2,int(3000.*sin(i*.18)))
	tone.data=pcm
	for id in ["coop.meet.0","coop.meet.1","unknown"]:
		tone.save_to_wav("user://"+id+".wav")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://vo/"))
	tone.save_to_wav("user://vo/martin.all.1.wav")
	tone.save_to_wav("user://vo/martin.none.1.wav")
	v.scan()
	expect(v.listed.get("martin.all.1")=="user://vo/martin.all.1.wav" and not v.listed.has("martin.none.1"),"canonical audio")
	expect(v.install("user://coop.meet.0.wav","martin.all.1") and FileAccess.file_exists("user://vo/martin.all.1.wav") and FileAccess.file_exists("user://vo/martin.none.1.wav"),"preserve originals")
	studio.auto_mode=true
	studio.batch(["user://coop.meet.0.wav","user://coop.meet.1.wav","user://unknown.wav","user://coop.meet.1.wav"])
	expect(v.listed.has("coop.meet.0") and v.listed.has("coop.meet.1") and "Duplicita" in studio.note.text and "Neznámé" in studio.note.text,"bulk import")
	expect(v.install("user://coop.meet.1.wav","ohen.intro.1") and v.install("user://coop.meet.0.wav","ohen.intro.1") and FileAccess.file_exists("user://dabing/ohen.intro.1.wav.bak"),"replace")
	expect(v.audition("coop.meet.1"),"audition")
	v.stop()
	w.chapter.say("Ornithus",v.show_text("coop.meet.0"),"hen")
	await create_timer(.48).timeout
	expect(is_equal_approx(v.duck,.15) and v.speaker.playing,"duck")
	w.chapter.say("Ornithus",v.show_text("coop.meet.1"),"hen")
	await create_timer(.18).timeout
	expect(v.last=="coop.meet.1" and is_equal_approx(v.duck,.15),"hold")
	w.play()
	await create_timer(.67).timeout
	expect(is_equal_approx(v.duck,1.) and not v.speaker.playing,"restore")
	w.options.policy=1
	w.chapter.say("Ornithus",v.show_text("coop.meet.0"),"hen")
	await create_timer(.48).timeout
	var t=w.music.get_playback_position()
	expect(w.music.stream_paused,"pause")
	w.play()
	await create_timer(.3).timeout
	expect(not w.music.stream_paused and w.music.get_playback_position()>t,"resume")
	w.options.policy=2
	w.start("chapter");w.byti.show_scene()
	await create_timer(.35).timeout
	expect(v.duck==1. and v.speaker.playing,"unchanged")
	var queue=v.waiting.size()
	w.byti.show_scene()
	expect(v.waiting.size()==queue and v.speaker.playing,"redraw without restarting")
	w.arrive(w.Forest)
	expect(not v.speaker.playing and not v.held,"change scene")
	w.chapter.say("Jan","Bez nahrávky.")
	expect(not v.held,"unvoiced")
	# Only a brief generated sine is used as a temporary voice-channel fixture.
	var pulse=w.byti.pulse
	var demo_id="kraj.martin.drum"
	var cue="user://vo/"+demo_id+".wav"
	pcm.resize(16000)
	tone.data=pcm
	tone.save_to_wav(cue)
	v.scan()
	expect(v.listed.get(demo_id)==cue,"scan loose VIII takes")
	w.options.music=0.
	w.options.effects=0.
	w.rpg.echoes.line("martin.drum")
	var strip=w.ui.label(w.chapter.ui,"")
	pulse.start("lute",strip,0.,v)
	await create_timer(.33).timeout
	expect(pulse.clock==0 and v.speaker.playing and not pulse.player.playing,"speech before drum")
	await create_timer(.66).timeout
	expect(pulse.clock>0 and pulse.player.playing and pulse.player.volume_db< -80. and "72 BPM" in strip.text,"silent effects, visual beat")
	var clip=pulse.player.stream
	var data=clip.data
	var levels=[]
	for beat in 12:
		var high=0
		for i in 20000:high=maxi(high,absi(data.decode_s16(2*(beat*20000+i))))
		levels.append(high)
		expect(high==0 if beat%6==5 else high>1000 and high<32767,"drum "+str(beat))
	expect(levels[0]>levels[1] and levels.slice(0,6)==levels.slice(6),"matching accents")
	if OS.get_environment("DRUM_DEMO")!="":clip.save_to_wav(OS.get_environment("DRUM_DEMO"))
	w.rpg.echoes.line("martin.drum")
	pulse.start("lute",w.ui.label(w.chapter.ui,""),1.,v)
	w.play()
	await create_timer(.4).timeout
	expect(pulse.mode=="" and not pulse.player.playing and not v.speaker.playing,"interruption clears pending beat")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cue))
	v.scan()
	w.rpg.echoes.line("martin.drum")
	pulse.start("lute",w.ui.label(w.chapter.ui,""),1.,v)
	expect(pulse.player.playing and not v.held,"no speech, immediate beat")
	w.play()
	print("MIX checks=",count," errors=",fail)
	await w.drain_audio()
	w.queue_free()
	for j in 4:await process_frame
	quit(fail)
