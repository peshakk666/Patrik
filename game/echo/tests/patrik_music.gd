extends SceneTree
# Supply the path of a temporary MP3 fixture after -- in a clean user directory.
func _initialize():run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	var a=w.music
	var args=OS.get_cmdline_user_args()
	if args.size() and not a.install(args[0]):
		printerr("cannot load fixture");quit(2);return
	await create_timer(.48).timeout
	print("Duration ",a.stream.get_length() if a.stream else 0)
	if not a.active or not a.playing or a.get_playback_position()<=0 or not w.sound.suppress:
		printerr("playback did not advance");quit(3);return
	print("Playback ",a.get_playback_position()," s / ",a.stream.get_length()," s")
	w.ui.music_panel()
	if a.stream.get_length()>60:
		w.ui.seek_bar.value=42
		await create_timer(.14).timeout
		print("Seek ",a.get_playback_position())
		if absf(a.get_playback_position()-42)>.98:quit(8);return
	a.toggle()
	if not a.stream_paused:quit(4);return
	a.toggle()
	if a.stream_paused or not a.playing:quit(5);return
	w.start("hearth")
	await create_timer(.17).timeout
	if a.get_playback_position()<.35:quit(6);return
	print("PASS music")
	await w.drain_audio()
	w.queue_free()
	for k in 3:await process_frame
	quit(0)
