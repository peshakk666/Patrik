extends SubViewportContainer
const Person=preload("res://npc/person.gd")
var viewport:=SubViewport.new()
var studio:=Node3D.new()
var subject
var camera:=Camera3D.new()
var yaw:=.35
var plinth:=MeshInstance3D.new()
var animation:="IDLE"
func _ready():
	stretch=true;custom_minimum_size=Vector2(185,260)
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape=Control.CURSOR_DRAG
	add_child(viewport);viewport.own_world_3d=true;viewport.add_child(studio)
	var environment:=Environment.new()
	environment.background_mode=Environment.BG_COLOR;environment.background_color=Color("#294345")
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("#eaf3ef");environment.ambient_light_energy=.8
	var env:=WorldEnvironment.new();env.environment=environment;studio.add_child(env)
	var light:=DirectionalLight3D.new();studio.add_child(light);light.rotation_degrees=Vector3(-42,-32,0);light.light_energy=1.5
	studio.add_child(camera);camera.position=Vector3(0,.15,-3);camera.look_at(Vector3.ZERO);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.2
	var base:=plinth;var disk:=CylinderMesh.new()
	disk.height=.09;disk.top_radius=.55;disk.bottom_radius=.59;base.mesh=disk
	var mat:=StandardMaterial3D.new();mat.albedo_color=Color("#698784");base.material_override=mat;base.position.y=-.91;studio.add_child(base)
func show_person(d:Dictionary):
	if subject:subject.free()
	subject=preload("res://echo/spirit.gd").new() if d.id.begins_with("duch-") else Person.new();subject.profile=d.duplicate(true);studio.add_child(subject)
	subject.rotation.y=yaw
	plinth.position.y=-.86*float(d.height)/1.76-.045
func _gui_input(e):
	if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		yaw+=e.relative.x*.015;accept_event()
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		camera.size=clampf(camera.size*(.9 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.1),1.2,3.8);accept_event()
func _process(dt):
	if not is_visible_in_tree() or not subject:return
	var pace:=1.4 if animation=="WALKING" else (3.1 if animation=="RUNNING" else 0.)
	if pace>0:subject.phase+=dt*pace*5.5
	subject.pose(Vector3.ZERO,pace,animation,dt);subject.rotation.y=yaw
