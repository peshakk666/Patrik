extends Node3D
# Top-down orthographic projection keeps world X/Z identical at roof and ground height.
var sim
var camera:=Camera3D.new()
var marker:=MeshInstance3D.new()
var glow:=StandardMaterial3D.new()
var roofs:Dictionary={}
var selected_mesh:MeshInstance3D
var picked:=""
var role:String
var on_pick:Callable
var banner:=Label.new()
var hud:=CanvasLayer.new()
func setup(v,r:String,loc:String,done:Callable):
	sim=v;role=r;on_pick=done
	add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=115;camera.far=2400
	var n:int=sim.target_node(loc)
	var center:Vector2=sim.points[n] if n>=0 else sim.flat(sim.world.player.position)
	camera.position=Vector3(center.x,1100,center.y);camera.rotation_degrees=Vector3(-90,0,0);camera.current=true
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;glow.albedo_color=Color(.95,.74,.22,.85);glow.no_depth_test=true
	var pin:=CylinderMesh.new();pin.top_radius=1.6;pin.bottom_radius=1.6;pin.height=.18
	marker.mesh=pin;marker.material_override=glow;add_child(marker);marker.hide()
	for id in sim.doors:
		var house=sim.world.layers.Budovy.get_node_or_null(str(id).replace(".","_"))
		if not house:continue
		var roof=house.get_node_or_null("Roof")
		if not roof:continue
		var bounds:AABB=roof.global_transform*roof.get_aabb()
		roofs[id]=[roof,Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)]
	add_child(hud);hud.layer=50;hud.add_child(banner);banner.position=Vector2(18,18)
	var bg:=StyleBoxFlat.new();bg.bg_color=Color("#16352fed");bg.set_content_margin_all(12);banner.add_theme_stylebox_override("normal",bg)
	update_pick(get_viewport().get_mouse_position())
func update_pick(pos:Vector2):
	if is_instance_valid(selected_mesh):selected_mesh.material_overlay=null;selected_mesh=null
	var o:=camera.project_ray_origin(pos);var xy:=Vector2(o.x,o.z)
	picked=""
	for id in roofs:
		var geometry:Array=roofs[id]
		if not geometry[1].has_point(xy):continue
		var roof:MeshInstance3D=geometry[0]
		var local:=roof.to_local(o);var faces:=roof.mesh.get_faces()
		for i in range(0,faces.size(),3):
			if Geometry2D.point_is_inside_triangle(Vector2(local.x,local.z),Vector2(faces[i].x,faces[i].z),Vector2(faces[i+1].x,faces[i+1].z),Vector2(faces[i+2].x,faces[i+2].z)):
				picked=id;break
		if picked!="":
			selected_mesh=roof;roof.material_overlay=glow;break
	if picked=="" and role not in ["home","visit"]:
		var near:int=sim.graph.get_closest_point(xy)
		if xy.distance_to(sim.points[near])<18:picked="@"+str(near)
	var allowed:bool=picked!="" and (role!="home" or sim.doors[picked].kind in sim.Definitions.HOME_TYPES)
	marker.visible=allowed
	if allowed:marker.position=sim.position_at(sim.points[sim.target_node(picked)])+Vector3.UP*.15
	banner.text="%s   ·   %s\nKliknutí vybere místo   ·   Tažení pravým tlačítkem posune mapu   ·   Kolečko přiblíží   ·   Esc zpět"%[sim.Definitions.PLACES[role],(picked if allowed else "Vyberte dostupné místo")]
	if not allowed:picked=""
func _input(e):
	if not camera.current:return
	if e is InputEventMouseMotion:
		if e.button_mask&MOUSE_BUTTON_MASK_RIGHT:
			var scale_m:=camera.size/get_viewport().get_visible_rect().size.y
			camera.position-=Vector3(e.relative.x,0,e.relative.y)*scale_m
		update_pick(e.position)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:camera.size=clampf(camera.size*(.8 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.25),24,2400)
		update_pick(e.position)
		if e.button_index==MOUSE_BUTTON_LEFT and picked!="":finish(picked)
	elif e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_F8]:finish("")
	get_viewport().set_input_as_handled()
func finish(value:String):
	if is_instance_valid(selected_mesh):selected_mesh.material_overlay=null
	sim.world.camera.current=true;set_process_input(false);on_pick.call(value);queue_free()
