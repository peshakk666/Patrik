extends SceneTree
var w
var dest
var quality
var render_name
var version
var report
var profile

func _initialize():
	dest=OS.get_environment("DEST")
	profile=OS.get_environment("BENCH_PROFILE")
	version=ProjectSettings.get_setting("application/config/version","")
	var isolated=profile.begins_with("Patrik_Bench_811_") and OS.get_user_data_dir().get_file()==profile and ProjectSettings.get_setting("application/config/use_custom_user_dir",false)
	if OS.get_name()=="Linux" and profile.is_empty():
		var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
		isolated=temp.begins_with("/tmp/") or temp.begins_with("/dev/shm/")
		isolated=isolated and OS.get_user_data_dir().simplify_path().begins_with(temp+"/")
	if OS.get_environment("VI_ISOLATED")!="yes" or not isolated or not DirAccess.dir_exists_absolute(dest):
		printerr("Test vyžaduje oddělený profil. Hra nebyla spuštěna.")
		quit(2)
		return
	if version not in ["8.0.2","8.1.0","8.1.1","9.0.0","9.1.0","9.3.0","9.6.0"] or DisplayServer.get_name()=="headless":
		printerr("Vyžaduje se vykreslování a PCK 8.0.2, 8.1.0, 8.1.1, 9.0.0, 9.1.0, 9.3.0 nebo 9.6.0.")
		quit(2)
		return
	report=FileAccess.open(dest.path_join("mereni.csv"),FileAccess.WRITE)
	if not report:
		quit(2)
		return
	report.store_csv_line(PackedStringArray(["verze","grafika","predvolba","rozliseni","msaa_rezim","misto","vzorky","fps","prumer_ms","p95_ms","max_ms","prvni_ms","volani_max","primitiva_max","uzly_max","staticka_pamet_MiB"]),";")
	run.call_deferred()

func summary(label,first,rows):
	var times=[]
	var peak=[0,0,0,0]
	for row in rows:
		times.append_array(row[0])
		for i in 4:peak[i]=max(peak[i],row[i+1])
	times.sort()
	var ms=times.reduce(func(a,b):return a+b,0.)/times.size()
	var p95=times[ceili(.95*times.size())-1]
	var fps=1000./ms
	var line=[version,render_name,quality,"1920x1080",root.msaa_3d,label,times.size(),snappedf(fps,.01),snappedf(ms,.001),p95,times.back(),first,int(peak[1]),int(peak[3]),peak[2],snappedf(peak[0]/1048576.,.1)]
	report.store_csv_line(PackedStringArray(line.map(func(k):return str(k))),";")
	report.flush()
	print("BENCHMARK ",label," ",snappedf(fps,.01)," FPS, P95 ",p95," ms")

func reading(samples):
	return [samples,OS.get_static_memory_usage(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),get_node_count(),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)]

func diagnostic(label,n):
	var counter=0
	var runs=[[],[]]
	for mode in [1,0,0,1]:
		w.village.grove.visible=bool(mode)
		for j in 3:await RenderingServer.frame_post_draw
		if counter<2:
			var img=root.get_texture().get_image()
			img.resize(384,216,Image.INTERPOLATE_LANCZOS)
			img.save_jpg(dest.path_join(label+str(mode)+".jpg"),.91)
		await RenderingServer.frame_post_draw
		var samples=[]
		var prev=Time.get_ticks_usec()
		for j in n:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			samples.append((now-prev)*.001)
			prev=now
		var row=reading(samples)
		runs[mode].append(row)
		print("ROW ",label,"_",mode," ",counter," ",JSON.stringify(row))
		counter+=1
	for i in 2:summary(label+"_"+str(i),0,runs[i])


# Compare the two released packs with the same resolution, camera and weather.
func run():
	render_name=RenderingServer.get_video_adapter_name()
	quality=clampi(OS.get_environment("BENCH_QUALITY").to_int(),0,2)
	var diag=OS.get_environment("BENCH_DIAG")=="yes"
	var light=OS.get_environment("BENCH_LIGHT")=="yes"
	if light and (diag or version not in ["9.3.0","9.6.0"]):
		printerr("Zkouška světla vyžaduje 9.3.0 nebo 9.6.0 a samostatný běh.")
		quit(2)
		return
	if light:seed(963)
	if diag and version=="8.0.2":
		printerr("Tato verze nemá jabloňové lány.")
		quit(2)
		return
	var frames=maxi(5,OS.get_environment("BENCH_FRAMES").to_int())
	var init=Time.get_ticks_msec()
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(quality)
	w.options.weather=1
	w.apply(false)
	w.start("chapter")
	w.save_timer=-1000000.
	print("RENDER ",ProjectSettings.get_setting("application/config/version")," ",RenderingServer.get_video_adapter_name()," ",root.size," ",quality," ",Time.get_ticks_msec()-init)
	var views=[["radky",310,-435,22],["stary_sad",-301,-70,18],["kaskada",-138,182,14],["les"]]
	if light:
		views=[["obec_den",-154.314,212.097,15,1,1],["sad_soumrak",310,-435,15,11,3],["obec_noc",-154.314,212.097,15,9,1]]
	for row in views:
		var t=Time.get_ticks_msec()
		var label=row[0]
		if diag and label not in ["radky","stary_sad"]:continue
		var local=row.size()>1
		var p=Vector2(row[1],row[2]) if local else w.Forest
		if local:
			if not w.in_village():w.old_world(w.ORIGIN+p)
			var v=w.village
			v.teleport_local(p)
			if light:
				# Travel intentionally places the player above the surface.
				RenderingServer.render_loop_enabled=false
				for j in 55:await physics_frame
				RenderingServer.render_loop_enabled=true
				if not v.player.is_on_floor():
					printerr("Postava nedosedla na zem ",label)
					quit(4)
					return
				w.options.weather=row[4]
				w.options.season_choice=row[5]
				v.weather.hours=14.
				for j in 60:v.weather.scenery(w,.15)
				w.weather.sky_timer=0.
				w.weather.calendar(.1,true)
			else:v.weather.hours=15.
			v.weather.apply_environment()
			v.yaw=-.48
			v.iso_pitch=.70 if light else .73
			v.zoom=row[3]
			v.move_camera(1.)
		else:
			w.arrive(p)
			w.geo.update(w.hero.position,true)
		await RenderingServer.frame_post_draw
		var first=0 if light else Time.get_ticks_msec()-t
		for j in 5:await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print("INIT ",label," ",first," ",img.get_size()," MSAA ",root.msaa_3d," scale ",root.scaling_3d_scale)
		if img.get_size()!=Vector2i(1920,1080) or not is_equal_approx(root.scaling_3d_scale,1.):
			quit(3)
			return
		img.resize(384,216,Image.INTERPOLATE_LANCZOS)
		img.save_jpg(dest+"/"+label+".jpg",.9)
		img=null
		await RenderingServer.frame_post_draw
		if diag:
			await diagnostic(label,frames)
			continue
		var measurements=[]
		for turn in 6:
			var samples=[]
			var last=Time.get_ticks_usec()
			for i in frames:
				var s=float(i if turn%2==0 else frames-1-i)/(frames-1)-.5
				var u=p+Vector2(.86,-.52)*s*2.6
				if local:
					var v=w.village
					v.player.position.x=u.x
					v.player.position.z=u.y
					v.player.position.y=v.terrain.elevation(v.player.position)+.91
					v.move_camera(.08)
				else:
					w.hero.position=Vector3(u.x,w.ruins.surface(u),u.y)
					w.follow(.08)
				await RenderingServer.frame_post_draw
				var now=Time.get_ticks_usec()
				samples.append((now-last)*.001)
				last=now
			var snapshot=reading(samples)
			measurements.append(snapshot)
			print("ROW ",label," ",turn," ",JSON.stringify(snapshot))
		summary(label,first,measurements)
	report.close()
	await w.drain_audio()
	w.queue_free()
	for j in 3:await process_frame
	print("BENCHMARK OK")
	var flag=FileAccess.open(dest.path_join("hotovo.txt"),FileAccess.WRITE)
	if flag:flag.store_line("Dokončeno. Výsledky jsou v mereni.csv.")
	quit()
