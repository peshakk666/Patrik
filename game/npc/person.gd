extends "res://avatar.gd"
var profile:Dictionary
func _ready():
	var s:=int(profile.style)
	var shirt:String=profile.outfit
	var hair:String=profile.hair
	var skin:String=profile.get("skin","dab18d")
	var pants:String=profile.get("pants","41505a")
	var face:float=profile.get("face",1.)
	var accessory:String=profile.get("accessory",["čepice","brýle","batoh","žádný"][s%4])
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://npc/cloth.gdshader")
	cloth.set_shader_parameter("dye",Color(shirt))
	cloth.set_shader_parameter("pattern",["jednobarevná","pruhy","káro"].find(profile.get("fabric","jednobarevná")))
	colors[shirt]=cloth
	scale=Vector3(profile.width,profile.height/1.76,profile.width)
	piece(self,Vector3(0,-.054,0),Vector3(.35,.10,.245),pants,true)
	piece(self,Vector3(0,.15,0),Vector3(.41 if profile.sex=="žena" else .45,.55,.31),shirt,true)
	piece(self,Vector3(0,.54,-.015),Vector3(.27*face,.34,.25),skin,true)
	var hairstyle:String=profile.get("hairstyle","dlouhé" if s%3==0 else "krátké")
	if hairstyle!="vyholené":piece(self,Vector3(0,.66,0),Vector3(.28*face,.18,.26),hair,true)
	for side in [-1,1]:
		piece(self,Vector3(.052*face*side,.561,-.130),Vector3(.025,.020,.013),"342d2a",true)
		piece(self,Vector3(.054*face*side,.584,-.126),Vector3(.043,.011,.014),hair)
	piece(self,Vector3(0,.525,-.138),Vector3(.042,.05,.038),skin,true)
	piece(self,Vector3(0,.479,-.131),Vector3(.061,.009,.012),"9c6557")
	if hairstyle=="culík":piece(self,Vector3(0,.57,.13),Vector3(.13,.25,.12),hair,true)
	if profile.clothing=="mikina":piece(self,Vector3(0,.39,.07),Vector3(.34,.18,.26),shirt,true)
	if profile.clothing=="bunda":piece(self,Vector3(0,.17,-.152),Vector3(.016,.37,.025),"c9b8a0")
	if profile.clothing=="pracovní oděv":
		piece(self,Vector3(0,.14,-.145),Vector3(.28,.29,.035),"414f58")
		for side in [-1,1]:piece(self,Vector3(.12*side,.32,-.12),Vector3(.04,.18,.03),"414f58")
	if hairstyle=="dlouhé":piece(self,Vector3(0,.50,.10),Vector3(.27,.30,.12),hair,true)
	if accessory in ["čepice","klobouk"]:
		piece(self,Vector3(0,.73,0),Vector3(.30,.16,.29),shirt,true)
		piece(self,Vector3(0,.68,-.08),Vector3(.42 if accessory=="klobouk" else .36,.035,.31),shirt)
	if accessory=="brýle":
		piece(self,Vector3(0,.565,-.146),Vector3(.039,.011,.014),"473f32")
		for side in [-1,1]:
			for h in [-1,1]:piece(self,Vector3(.057*side,.565+h*.025,-.143),Vector3(.089,.011,.016),"473f32")
			for x in [-1,1]:piece(self,Vector3(.057*side+x*.041,.565,-.143),Vector3(.011,.05,.016),"473f32")
	if profile.get("beard",profile.sex=="muž" and s%3==1):piece(self,Vector3(0,.45,-.08),Vector3(.22,.14,.12),hair,true)
	if accessory=="batoh":piece(self,Vector3(0,.18,.18),Vector3(.30,.35,.15),"736449")
	for side:float in [-1,1]:
		var arm:=Node3D.new();arm.position=Vector3(.21*side,.35,0);add_child(arm);arms.append(arm)
		piece(arm,Vector3(0,-.15,0),Vector3(.15,.24 if profile.clothing=="tričko" else .35,.16),shirt,true)
		piece(arm,Vector3(0,-.36,0),Vector3(.12,.20,.13),skin,true)
		var leg:=Node3D.new();leg.position=Vector3(.11*side,-.08,0);add_child(leg);legs.append(leg)
		piece(leg,Vector3(0,-.19,0),Vector3(.19,.46,.21),pants,true)
		piece(leg,Vector3(0,-.51,0),Vector3(.16,.33,.18),skin if s==2 else pants,true)
		piece(leg,Vector3(0,-.71,-.045),Vector3(.19,.20 if profile.footwear=="pracovní boty" else .14,.31),profile.get("shoes","594e42"),true)
		piece(leg,Vector3(0,-.764,-.054),Vector3(.17,.032,.257),"393b35")

func pose(direction:Vector3,speed:float,state:String,dt:float):
	if direction.length_squared()>.01:
		rotation.y=lerp_angle(rotation.y,atan2(-direction.x,-direction.z),minf(1,dt*12))
		phase+=dt*clampf(speed,0,4)*5.5
	if state=="EXERCISE":phase+=dt*3.0
	for i in legs.size():
		var stride:=sin(phase+i*PI)*clampf(speed*.25,0,.68)
		if state=="EXERCISE":stride=sin(phase+i*PI)*.5
		if state=="READ" or (state=="IDLE" and profile.age>65):stride=-.78
		legs[i].rotation.x=lerpf(legs[i].rotation.x,stride,minf(1,dt*12))
		arms[i].rotation.x=-legs[i].rotation.x*.7
	var sitting:bool=state=="READ" or (state=="IDLE" and profile.age>65)
	position.y=lerpf(position.y,-.19 if sitting else 0.,minf(1,dt*8))
	if state=="IDLE" and profile.style==3:
		arms[1].rotation.x=lerpf(arms[1].rotation.x,-2.35,minf(1,dt*9))
	if state in ["GARDEN","PHOTO","READ"]:
		for arm in arms:arm.rotation.x=lerpf(arm.rotation.x,(-1.85 if state=="PHOTO" else -1.)+.12*sin(Time.get_ticks_msec()*.003),minf(1,dt*9))
	if state=="WAITING":
		rotation.y+=sin(Time.get_ticks_msec()*.002)*dt*.12
	if state in ["TALKING","ANSWERING_DOOR","RETURNING_HOME","REACTING"]:
		arms[0].rotation.x=lerpf(arms[0].rotation.x,-1.2+.15*sin(Time.get_ticks_msec()*.004),minf(1,dt*10))
