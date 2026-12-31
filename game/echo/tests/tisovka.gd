extends "res://echo/tests/codex.gd"
var v
func key(k,on):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.keycode=k
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func at():return w.flat(v.player.position)
func wait(n):
	for i in n:await physics_frame
func launch(idx,side,duration,legacy=false,angle=0.,run_fast=false,save=false):
	var site=v.terrain.channel.flights[idx]
	var dir=site[1]*side
	var normal=dir.rotated(angle)
	w.keys.layout(legacy)
	if save:w.keys.assign("jump",0,KEY_Y)
	var jump=w.keys.bindings.jump[0]
	w.veil.cancel()
	v.teleport_local(site[0]-dir*1.76)
	v.yaw=atan2(-normal.x,-normal.y)
	await wait(47)
	var mark=at()
	var rescued=v.river.rescue_count
	var crossed=v.river.completed
	var delta_max=0.
	if run_fast:key(KEY_SHIFT,true)
	key(KEY_W,true)
	if duration:key(jump,true)
	for j in 87:
		if j==duration and duration:key(jump,false)
		var prev=at()
		await physics_frame
		delta_max=maxf(delta_max,prev.distance_to(at()))
		if save and j==21:
			expect(v.river.wet,"in flight")
			expect(w.save_path("prelet"),"save over water")
			w.back_screen()
			var frozen=at()
			await wait(6)
			expect(paused and frozen==at(),"paused over water")
			w.back_screen()
			key(jump,false)
			key(jump,true)
		if v.river.rescue_count>rescued or (at()-site[0]).dot(dir)>2.25:break
	if duration==0:
		await wait(27)
		expect(v.river.rescue_count==rescued+1,"holding towards water never loops")
	key(KEY_W,false)
	key(KEY_SHIFT,false)
	key(jump,false)
	await wait(17)
	var result=(at()-site[0]).dot(dir)
	print("FLY ",idx," side ",side," ",duration," run ",run_fast," height ",w.options.jump_height," from ",mark," to ",at()," normal ",result," max ",delta_max," rescues ",v.river.rescue_count-rescued)
	if duration<25:
		expect(result< -1.35 and v.river.rescue_count==rescued+1,"safe, only one rescue")
	else:
		expect(result>1.36 and v.river.completed==crossed+1 and delta_max<.16 and v.river.rescue_count==rescued,"real flight")
	if save:
		w.load_path("prelet")
		await wait(45)
		v=w.village
		expect((at()-site[0]).dot(dir)<-1.36 and v.player.is_on_floor(),"restored starting bank")

func run():
	if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
	w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	m=w.book
	b=w.byti
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	w.old_world(w.ORIGIN+Vector2(-155,212))
	v=w.village
	expect(v.terrain.channel.flights.size()==2,"flight sites")
	for site in [1,0]:
		for side in [1,-1]:
			await launch(site,side,0)
			await launch(site,side,4,false,0.,true)
			await launch(site,side,80,side<0,.12)
	w.options.jump_height=.45
	await launch(1,1,80,false,.1,false,true)
	w.options.jump_height=.85
	w.journey.feathers=[0,1,2]
	await launch(0,-1,12,true,0.,true)
	await launch(1,-1,80,true,.19,true)
	await w.drain_audio()
	w.queue_free()
	await wait(3)
	print("TISOVKA ",checks," checks, ",errors," errors")
	quit(errors)
