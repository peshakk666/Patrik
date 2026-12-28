extends SceneTree
var world
var frames:=0
var checks:=0

func _initialize():
	call_deferred("start")

func start():
	world=load("res://world.tscn").instantiate()
	root.add_child(world)

func require(ok:bool,message:String)->bool:
	if not ok:
		printerr("FAIL: "+message)
		quit(1)
		return false
	checks+=1
	return true

func _physics_process(_dt:float)->bool:
	if world==null: return false
	frames+=1
	if frames==35:
		if not require(world.loaded and world.player.is_on_floor(),"start a kolize terénu"): return true
		if not require(world.terrain.far_tiles.size()==330,"LOD všech 330 sektorů"): return true
		if not require(world.map_ui.map_texture!=null,"herní mapa"): return true
		if not require(world.weather.audio.size()==5,"načtení zvuků"): return true
		world.weather.auto_weather=false
		for i in 4:
			var previous:int=world.weather.season
			world.weather.next_season()
			if not require(world.weather.season==(previous+1)%4,"změna sezóny"): return true
		for i in 4:
			world.weather.next_weather()
			if not require(world.weather.rain.emitting==(world.weather.weather in [1,2]),"změna počasí"): return true
		world.weather.hours=23.5
		var day:int=world.weather.day
		world.weather.skip_time()
		if not require(world.weather.day==day+1 and world.weather.hours<24.,"přechod dne"): return true
		for i in 3:
			world.set_quality(i)
			if not require(world.terrain.quality==i and world.objects.quality==i and world.weather.quality==i,"grafická předvolba"): return true
		world.set_quality(1)
		world.cycle_camera()
		if not require(world.camera_mode==1 and world.camera.projection==Camera3D.PROJECTION_PERSPECTIVE,"kamera třetí osoby"): return true
	elif frames==40:
		world.cycle_camera()
		if not require(world.camera_mode==2 and not world.avatar.visible,"kamera první osoby"): return true
	elif frames==45:
		world.cycle_camera()
		if not require(world.camera_mode==0 and world.avatar.visible,"izometrická kamera"): return true
		world.toggle_map()
		if not require(world.map_ui.expanded,"velká mapa"): return true
		world.toggle_map()
		var p:Vector3=world.player.position
		world.teleport("50.5461111,15.2658333")
		if not require(world.player.position.distance_to(p)>300.,"teleport do Sýkořic"): return true
	elif frames==110:
		if not require(world.player.is_on_floor(),"kontakt po teleportaci"): return true
		print("OK V4: ",checks," běhových kontrol")
		quit(0)
	return false
