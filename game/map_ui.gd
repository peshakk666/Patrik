extends Control
var chart=preload("res://lany/chart.gd").new()
var map_texture:Texture2D
var extent:=Vector2(1800,2700)
var player_position:=Vector2.ZERO
var player_yaw:=0.0
var expanded:=false
var minimap_visible:=true
var font:=ThemeDB.fallback_font
var teleport_callback:Callable
var map_rect:=Rect2()
var vehicles:Array=[]

func set_vehicles(rows:Array):
	vehicles=rows

func setup(config:Dictionary,callback:Callable):
	map_texture=preload("res://assets/art.gd").load_texture("res://assets/v6/map.png")
	if map_texture==null:map_texture=preload("res://assets/art.gd").load_texture("res://assets/v5/map.png")
	extent=Vector2((config.nx-1)*config.step,(config.nz-1)*config.step)
	teleport_callback=callback
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func update_marker(pos:Vector3,yaw:float):
	player_position=Vector2(pos.x,pos.z)
	player_yaw=yaw
	queue_redraw()

func toggle():
	expanded=not expanded
	mouse_filter=Control.MOUSE_FILTER_STOP if expanded else Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _gui_input(event:InputEvent):
	if expanded and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and map_rect.has_point(event.position):
		# Double click a point on the map to teleport, as with the coordinate tool.
		if event.double_click and teleport_callback.is_valid():
			var uv:Vector2=(event.position-map_rect.position)/map_rect.size
			teleport_callback.call((uv-Vector2(.5,.5))*extent)
			accept_event()

func marker(pos:Vector2):
	draw_circle(pos,8,Color("#21322c"))
	draw_circle(pos,5,Color("#f6df82"))
	var direction:=Vector2(-sin(player_yaw),-cos(player_yaw))
	draw_line(pos,pos+direction*15.,Color("#f6df82"),2.6,true)

func draw_cars(rect:Rect2,origin:Vector2,portion:Vector2,tex_size:Vector2):
	for vehicle in vehicles:
		if not is_instance_valid(vehicle):continue
		var p:Vector3=vehicle.position
		var uv:Vector2=Vector2(p.x,p.z)/extent+Vector2(.5,.5)
		var at:=rect.position+(uv*tex_size-origin)/portion*rect.size
		if not rect.has_point(at):continue
		draw_rect(Rect2(at-Vector2(4,3),Vector2(8,6)),Color("#263c37"))
		draw_rect(Rect2(at-Vector2(3,2),Vector2(6,4)),Color("#efbc65"))

func _draw():
	if map_texture==null: return
	var viewport:=get_viewport_rect().size
	var uv:Vector2=(player_position/extent+Vector2(.5,.5)).clamp(Vector2.ZERO,Vector2.ONE)
	var tex_size:=map_texture.get_size()
	if expanded:
		draw_rect(Rect2(Vector2.ZERO,viewport),Color("#142921ed"))
		var h:=minf(viewport.y-120.,(viewport.x-100.)*extent.y/extent.x)
		var size_map:=Vector2(h*extent.x/extent.y,h)
		map_rect=Rect2((viewport-size_map)*.5,size_map)
		draw_rect(map_rect.grow(5),Color("#e4d7ac"))
		draw_texture_rect(map_texture,map_rect,false)
		chart.draw(self,map_rect.get_center(),h/extent.y,true)
		draw_cars(map_rect,Vector2.ZERO,tex_size,tex_size)
		for i in 4:
			var x=viewport.x*.5+size_map.x*.5+18
			draw_string(font,Vector2(x,viewport.y*.4+i*28),["●   Jabloňové sady","●   Vodopád","●   Přelet","●   Most, lávka, brod"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color(["c9ea77","6ceaff","ffe187","fff6e6"][i]))
		marker(map_rect.position+uv*map_rect.size)
		draw_string(font,Vector2(28,38),"ŽERNOV  •  MAPA SVĚTA",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#f4e3b2"))
		draw_string(font,Vector2(28,65),"M / Esc zavřít · zlaté obdélníky: auta · N ↑ sever",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
		draw_string(font,Vector2(28,viewport.y-24),"Geografie © ČÚZK a OSM  •  doplňkové lesní stezky jsou herní fikce",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#dfdfc8"))
	elif minimap_visible:
		var dims:=Vector2(182,182)
		var rect:=Rect2(Vector2(viewport.x-dims.x-18,18),dims)
		var portion:=Vector2(260.,260.)/extent*tex_size
		var origin:Vector2=(uv*tex_size-portion*.5).clamp(Vector2.ZERO,tex_size-portion)
		draw_rect(rect.grow(4),Color("#20362ee8"))
		draw_texture_rect_region(map_texture,rect,Rect2(origin,portion))
		draw_rect(rect,Color("#e4d7ac"),false,2.)
		draw_cars(rect,origin,portion,tex_size)
		marker(rect.position+(uv*tex_size-origin)/portion*dims)
		draw_string(font,rect.position+Vector2(7,18),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color.WHITE)
		draw_string(font,rect.position+Vector2(2,202),"M  mapa  •  260 m",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e8e4cb"))
