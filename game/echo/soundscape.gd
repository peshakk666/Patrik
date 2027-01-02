extends Node3D
var duck=1.
var suppress=false
var voices={}
var options
var steps
var ear=AudioListener3D.new()

var zone="hrad"
var mix_levels={}
var fade=0.
func setup(opts):
	options=opts
	add_child(ear)
	ear.make_current()
	for key in ["wind","birds","night","veil","fire","bell"]:
		var src="res://assets/audio/" if key in ["wind","night","birds"] else "res://echo/sound/"
		var stream=load(src+key+".wav").duplicate()
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_end=int(stream.get_length()*stream.mix_rate)
		var a
		if key in ["fire","bell"]:
			a=AudioStreamPlayer3D.new()
			a.position=Vector3.UP*1.1 if key=="fire" else Vector3(58,38,26)
			a.unit_size=3 if key=="fire" else 45
			a.max_distance=25 if key=="fire" else 220
		else:a=AudioStreamPlayer.new()
		add_child(a)
		a.stream=stream
		a.volume_db=-76
		voices[key]=a
		mix_levels[key]=0.
		if DisplayServer.get_name()!="headless":a.play(4. if key=="bell" else 0.)
	steps=preload("res://echo/footfalls.gd").new()
	add_child(steps)

func tick(dt,p,walk,mask,view=Basis.IDENTITY,rain=0.,night=0.):
	ear.transform=Transform3D(view,p+Vector3.UP)
	var xz=Vector2(p.x,p.z)
	zone="hrad" if xz.length()<51 else ("skály" if xz.distance_to(Vector2(-72,-98))<46 else ("les" if mask.g>.22 else ("vesnice" if p.z< -2900 else "krajina")))
	var values={"wind":.13 if zone=="les" else .075,"night":.087 if zone=="les" else .036,"birds":.018 if zone=="hrad" else .069,"fire":.61,"bell":.15,"veil":.28 if zone=="skály" else .175}
	if p.y>9. and xz.length()<65.:
		values.wind=.19+.12*smoothstep(9.,42.,p.y)
		values.bell*=.68
	elif zone=="hrad":
		values.wind=.048
		values.fire=.48
	if xz.distance_to(Vector2(-40,-81))<16:values.wind=.22
	if xz.distance_to(Vector2(-204,-123))<24:values.veil=.45
	var dark=smoothstep(.22,.96,night)
	var wet=clampf(rain,0.,1.)
	values.birds*=(1.-.94*dark)*(1.-.80*wet)
	values.night*=(.28+.86*dark)*(1.-.66*wet)
	values.wind*=1.+.22*wet
	steps.echoing=xz.distance_squared_to(Vector2(-72,-98))<324. or (absf(xz.y+16.)<3. and absf(xz.x)<22.) or (absf(xz.x+11)<2. and absf(xz.y+10)<3.) or xz.distance_to(Vector2(22,-16))<3. or xz.distance_to(Vector2(-204,-123))<19.
	for key in voices:
		var scale=(0. if suppress else options.music) if key=="veil" else (options.effects if key=="fire" else options.ambience)
		mix_levels[key]=0. if scale<=0. else lerpf(mix_levels[key],values[key]*scale,1.-exp(-dt*1.6))
		voices[key].volume_db=linear_to_db(maxf(mix_levels[key]*duck,.0001))
	var sample="rock" if zone=="hrad" or mask.r>.78 else ("leaf" if mask.r<.18 else "trail")
	steps.advance(dt,walk,sample,options.effects)

func _exit_tree():
	for a in voices.values():a.stop()
	if steps:steps.reset()
