extends Node3D
var arms:Array[Node3D]=[]
var legs:Array[Node3D]=[]
var phase:=0.0
var colors:={}
func piece(parent:Node3D, at:Vector3, size:Vector3, tint:String, rounded:=false):
	var obj:=MeshInstance3D.new()
	if rounded:
		var ball:=SphereMesh.new()
		ball.radius=.5
		ball.height=1
		ball.radial_segments=10
		ball.rings=4
		obj.mesh=ball
	else:
		obj.mesh=BoxMesh.new()
	obj.scale=size
	obj.position=at
	if not colors.has(tint):
		var material:=StandardMaterial3D.new()
		material.albedo_color=Color(tint)
		colors[tint]=material
	obj.material_override=colors[tint]
	parent.add_child(obj)

func _ready():
	piece(self,Vector3(0,.16,0),Vector3(.44,.55,.31),"254948",true)
	piece(self,Vector3(0,.55,-.015),Vector3(.27,.34,.25),"e8b786",true)
	piece(self,Vector3(0,.69,0),Vector3(.30,.16,.28),"624136",true)
	piece(self,Vector3(0,.65,-.13),Vector3(.24,.035,.15),"624136")
	piece(self,Vector3(0,.20,.16),Vector3(.31,.38,.16),"95623b")
	piece(self,Vector3(0,.10,.25),Vector3(.22,.14,.05),"d9ad5b")
	for side:float in [-1,1]:
		var arm:=Node3D.new()
		add_child(arm)
		arm.position=Vector3(side*.22,.35,0)
		arms.append(arm)
		piece(arm,Vector3(side*.024,-.18,0),Vector3(.145,.42,.16),"254948",true)
		piece(arm,Vector3(side*.03,-.39,-.02),Vector3(.115,.16,.12),"e8b786",true)
		piece(self,Vector3(side*.13,.26,-.136),Vector3(.048,.29,.035),"70492f")
		var leg:=Node3D.new()
		add_child(leg)
		leg.position=Vector3(side*.11,-.08,0)
		legs.append(leg)
		piece(leg,Vector3(0,-.32,0),Vector3(.17,.65,.19),"342d47")
		piece(leg,Vector3(0,-.72,-.045),Vector3(.19,.16,.32),"67442e")

func animate(direction:Vector3,speed:float,dt:float):
	var walking:=direction.length_squared()>.01
	if walking:
		rotation.y=lerp_angle(rotation.y,atan2(-direction.x,-direction.z),minf(1,dt*12))
		phase+=dt*(12 if speed>5 else 8)
	for i in legs.size():
		var swing:=sin(phase+i*PI)*(.70 if speed>5 else .46) if walking else 0.0
		legs[i].rotation.x=lerpf(legs[i].rotation.x,swing,minf(1,dt*14))
		arms[i].rotation.x=-legs[i].rotation.x*.78
