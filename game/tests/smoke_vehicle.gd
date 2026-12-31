extends SceneTree
# Small isolated physics scene: forward, reverse, braking and actual fence collision.
const Vehicle=preload("res://vehicle.gd")
const Objects=preload("res://objects.gd")
class FlatGround:
	extends Node3D
	func inside(p:Vector3)->bool:return absf(p.x)<50 and absf(p.z)<50
	func elevation(_p:Vector3)->float:return 0.
	func is_road(_p:Vector3)->bool:return true
	func vehicle_allowed(p:Vector3)->bool:return inside(p)
var ground:=FlatGround.new()
var vehicle:Vehicle
var tick:=0
func _initialize():
	call_deferred("start")
func start():
	root.add_child(ground)
	var floor_body:=StaticBody3D.new();ground.add_child(floor_body)
	var collider:=CollisionShape3D.new();var box:=BoxShape3D.new();box.size=Vector3(100,1,100);collider.shape=box;collider.position.y=-.5;floor_body.add_child(collider)
	var obj:=Objects.new();ground.add_child(obj)
	obj.fence_collision(Vector3(-5,0,-12),Vector3(5,0,-12),ground)
	vehicle=Vehicle.new();ground.add_child(vehicle)
	vehicle.setup({"kind":"hatchback","color":"b94c43","position":[0,0,0],"yaw":0.0})
	vehicle.set_occupied(true)
func fail(message:String)->bool:
	printerr("FAIL vehicle: ",message);quit(1);return true
func _physics_process(dt:float)->bool:
	if vehicle==null:return false
	tick+=1
	if tick<=180:
		vehicle.drive(dt,1.,0.,false,ground)
		if tick==70 and vehicle.position.z>-.5:return fail("did not advance")
		if tick==180 and (vehicle.position.z<-10.6 or vehicle.position.z>-8.0):return fail("fence did not stop the vehicle")
	elif tick<=220:
		vehicle.drive(dt,0.,0.,true,ground)
		if tick==220 and absf(vehicle.speed)>.3:return fail("brake did not stop")
	elif tick<=310:
		vehicle.drive(dt,-1.,0.,false,ground)
		if tick==310 and vehicle.position.z< -8.0:return fail("reverse did not work")
	elif tick==311:
		vehicle.set_occupied(false)
		# Let the audio driver release loop playbacks before the SceneTree exits.
	elif tick>=332:
		print("OK: forward, fence, brake, reverse")
		quit(0)
	return false
