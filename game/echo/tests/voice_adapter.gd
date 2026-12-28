extends SceneTree
# Run only against the included local --test-tone provider.
func _initialize():run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	var s=w.voice.studio
	s.open()
	s.generate(false)
	for i in 80:
		await create_timer(.05).timeout
		if s.jobs.is_empty():break
	var id=s.current
	print(s.note.text)
	var ok=FileAccess.file_exists("user://dabing/"+id+".zkouska.wav")
	s.approve()
	ok=ok and w.voice.listed.has(id)
	print("Adapter + schválení ",id," ",ok)
	s.close()
	await w.drain_audio()
	w.queue_free()
	for i in 4:await process_frame
	quit(0 if ok else 1)
