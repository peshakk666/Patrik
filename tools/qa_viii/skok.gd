extends "res://echo/tests/codex.gd"
func key(k,on):
 var e=InputEventKey.new()
 e.physical_keycode=k
 e.keycode=k
 e.pressed=on
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func run():
 if OS.get_environment("VI_ISOLATED")!="yes":quit(2);return
 w=load("res://echo/elohim.tscn").instantiate()
 root.add_child(w)
 w.preset(0)
 w.apply(false)
 w.start("chapter")
 w.old_world(w.ORIGIN+Vector2(-158,210))
 var v=w.village
 var body=v.player
 v.yaw=0.
 for bonus in [false,true]:
  if bonus:w.journey.feathers=[0,1,2]
  for speed in [false,true]:
   for count in [3,110]:
    for height in [.45,.71,.85]:
     w.options.jump_height=height
     v.teleport_local(Vector2(-158,210))
     for i in 50:await physics_frame
     key(KEY_SHIFT,speed)
     key(KEY_W,true)
     for i in 6:await physics_frame
     var start=body.position
     var peak=0.
     key(KEY_SPACE,true)
     for i in 140:
      await physics_frame
      if i==count:key(KEY_SPACE,false)
      peak=maxf(peak,body.position.y-start.y)
      if i>5 and body.is_on_floor():break
     print("FLIGHT ",bonus," ",speed," ",count," ",height," ",snappedf(start.z-body.position.z,.01)," ",snappedf(peak,.01))
     key(KEY_SPACE,false)
     key(KEY_W,false)
     key(KEY_SHIFT,false)
     await physics_frame
 await w.drain_audio()
 w.queue_free()
 for j in 3:await process_frame
 quit()
