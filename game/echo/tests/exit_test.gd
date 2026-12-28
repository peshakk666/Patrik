extends SceneTree
func _initialize():run.call_deferred()
func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.start("hearth")
	await create_timer(.48).timeout
	w.leave()
