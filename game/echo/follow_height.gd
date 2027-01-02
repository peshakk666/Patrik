extends RefCounted
# One filter per camera. Never delay steering, screen-space picking or a teleport.
var previous:=Vector3.INF
var center_y:=0.

func frame(point:Vector3,dt:float,reduced:bool=false)->Vector3:
	if dt>=.25 or not previous.is_finite() or previous.distance_squared_to(point)>2.25:
		center_y=point.y
	else:
		var lag:=.44 if reduced else .25
		center_y=lerpf(center_y,point.y,1.-exp(-dt*(6. if reduced else 12.)))
		center_y=clampf(center_y,point.y-lag,point.y+lag)
	previous=point
	return Vector3(point.x,center_y,point.z)

static func contact(feet:Vector3,visible:bool):
	var anchor:=Vector4(feet.x,feet.y,feet.z,float(visible))
	RenderingServer.global_shader_parameter_set("ix_feet",anchor)
