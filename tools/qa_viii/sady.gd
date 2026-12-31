extends "res://echo/tests/bench_viii.gd"

# The same player camera, optically aligned with a lane for the first two views.
const VIEWS=[
 ["zernov",310.18,-437.19,1.43,.57,16.,15.,1],
 ["sykorice",-300.53,-70.33,.68,.59,14.,14.,1],
 ["jablka",310.18,-437.19,-1.58,.65,9.,17.,11],
 ["mlha",-300.53,-70.33,-2.62,.61,20.,6.6,3],
 ["kaskada",-138,182,1.98,.59,12.,14.,1],
 ["soutok",-135,177,3.8,.74,19.,1.,9],
 ["rozhrani",-146,174,-.48,.73,31.,16.,5],
 ["odtok",-130,181,.21,.72,26.,15.,1],
 ["beton",-520,1289,-.48,.7,12.,14.,1],
 ["most",-675.5,976,-.48,.72,20.,14.,1]]
func run():
 w=load("res://echo/elohim.tscn").instantiate()
 root.add_child(w)
 w.preset(0)
 w.options.shadows=true
 w.options.mist=.58
 w.apply(false)
 w.start("chapter")
 w.old_world(w.ORIGIN+Vector2(310,-437))
 w.tracker.select_goal("")
 var v=w.village
 var dest=OS.get_environment("DEST")
 for row in VIEWS:
  var p=Vector2(row[1],row[2])
  v.teleport_local(p)
  w.options.weather=row[7]
  v.weather.hours=row[6]
  v.weather.wet=w.weather.SKY[row[7]][0]
  v.weather.scenery(w,5.)
  v.weather.apply_environment()
  v.yaw=row[3]
  v.iso_pitch=row[4]
  v.zoom=row[5]
  v.player.position.y=v.terrain.elevation(v.player.position)+.94
  v.move_camera(1.)
  for i in 6:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg(dest+"/"+row[0]+".jpg",.965)
  print(row[0]," ",v.player.position," ear ",v.river.ear.is_current())
 v.toggle_map()
 for i in 2:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg(dest+"/mapa.jpg",.965)
 v.toggle_map()
 w.ui.atlas()
 var atlas=w.ui.card.get_child(-1).get_child(0)
 await process_frame
 for loc in [["atlas-zernov",310,-435],["atlas-sykorice",-301,-70]]:
  atlas.locate(w.ORIGIN+Vector2(loc[1],loc[2]),.96)
  for j in 35:atlas._process(.05)
  atlas.queue_redraw()
  for i in 2:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg(dest+"/"+loc[0]+".jpg",.965)
 w.play()
 await w.drain_audio()
 w.queue_free()
 for j in 3:await process_frame
 quit()
