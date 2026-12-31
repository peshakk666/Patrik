extends "res://echo/tests/bench_viii.gd"
# Predefined orthographic fly-through. Separate from physical walking tests.
const VIEWS=[
 ["zernov",100,-620,22],["sykorice",-154,212,24],
 ["radky",310,-435,22],["stary_sad",-301,-70,18],
 ["rozcesti",-146,174,31],["kaskada",-138,182,14],
 ["odraz",-132.7,189.2,12],["dopad",-128,185.6,12],
 ["lavka",-520,1289,15],["most",-675.5,976,24],
 ["tisovka",107,-470,16]]
func run():
 w=load("res://echo/elohim.tscn").instantiate()
 root.add_child(w)
 w.preset(0)
 w.options.weather=1
 w.apply(false)
 w.start("chapter")
 print("DISPLAY ",RenderingServer.get_video_adapter_name()," ",root.size)
 var dest=OS.get_environment("DEST")
 for row in VIEWS+[["les",0,0],["ohen",0,0],["martin",0,0]]:
  var t=Time.get_ticks_msec()
  var name=row[0]
  var p=Vector2(row[1],row[2])
  var local=row.size()==4
  if local:
   if not w.in_village():w.old_world(w.ORIGIN+p)
   var v=w.village
   v.teleport_local(p)
   v.weather.hours=15.
   v.weather.apply_environment()
   v.yaw=-.48
   v.iso_pitch=.73
   v.zoom=row[3]
   v.move_camera(1.)
  else:
   p={"les":w.Forest,"ohen":w.START,"martin":w.ruins.SHRINE+Vector2(1.42,-.45)}[name]
   w.arrive(p)
   w.geo.update(w.hero.position,true)
  await RenderingServer.frame_post_draw
  print("INIT ",name," ",Time.get_ticks_msec()-t)
  for j in 6:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg(dest+"/"+name+".jpg",.94)
  if OS.get_environment("SHOTS")=="1":continue
  for turn in 6:
   var samples=[]
   var last=Time.get_ticks_usec()
   for i in 12:
    var s=(i if turn%2==0 else 11-i)/11.-.5
    var u=p+Vector2(.86,-.52)*s*2.6
    if local:
     var v=w.village
     v.player.position.x=u.x
     v.player.position.z=u.y
     v.player.position.y=v.terrain.elevation(v.player.position)+.91+(.7*(1.-4.*s*s) if name=="odraz" else 0.)
     v.move_camera(.08)
    else:
     w.hero.position=Vector3(u.x,w.ruins.surface(u),u.y)
     w.follow(.08)
    await RenderingServer.frame_post_draw
    var now=Time.get_ticks_usec()
    samples.append((now-last)*.001)
    last=now
   print("ROW ",name," ",turn," ",JSON.stringify([samples,OS.get_static_memory_usage(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),get_node_count()]))
 await w.drain_audio()
 w.queue_free()
 for j in 3:await process_frame
 quit()
