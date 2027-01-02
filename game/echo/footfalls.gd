extends Node
var clips={}
var channels=[]
var index=0
var count=0
var stride=0.
var still=0.
var rng=RandomNumberGenerator.new()
var last=-1
var timer=0.
var echoing=false
var echo=AudioStreamPlayer.new()
var decay=0.
var silenced=false
const COLOUR={"rock":1.,"trail":.94,"wood":.9,"leaf":.88}
func _ready():
	add_child(echo)
	var wood=preload("res://lany/drevo.wav")
	clips.wood=[wood,wood,wood,wood]
	for kind in ["leaf","rock","trail"]:
		clips[kind]=[]
		for i in 4:clips[kind].append(load("res://echo/sound/"+kind+str(i)+".wav"))
	for i in 3:
		var channel=AudioStreamPlayer.new()
		add_child(channel)
		channels.append(channel)

func reset():
	decay=0.
	echo.stop()
	still=0.
	stride=0.
	timer=0.
	for c in channels:c.stop()

func advance(dt,meters,kind,gain):
	if gain<=.001 or meters>maxf(.65,dt*10.):
		if not silenced:reset()
		silenced=true
		return
	silenced=false
	timer+=dt
	if decay>0.:
		decay-=dt
		if decay<=0. and echoing:echo.play()
	if meters<=.001:
		still+=dt
		if still>.21:stride=0.
		return
	still=0.
	var pace=meters/maxf(.001,dt)
	var step=clampf(.61+pace*.225,.79,1.94)
	stride+=meters/step
	if stride<1. or timer<.205:return
	timer=0.
	stride=fmod(stride,1.)
	count+=1
	last=(last+rng.randi_range(1,3))%4
	if DisplayServer.get_name()=="headless":return
	var a=channels[index]
	index=(index+1)%channels.size()
	a.stream=clips[kind][last]
	a.pitch_scale=rng.randf_range(.976,1.024)*(.985 if count%2 else 1.015)
	a.volume_db=linear_to_db(gain*COLOUR.get(kind,1.)*clampf(.092+pace*.012,.086,.173))+rng.randf_range(-1.,1.)
	a.play()
	if echoing:
		echo.stream=a.stream
		echo.volume_db=a.volume_db-15.
		echo.pitch_scale=a.pitch_scale*.94
		decay=.147
