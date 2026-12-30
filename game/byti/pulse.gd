extends Node
# Pre-render each measure at exact sample offsets. No frame-timing jitter.
const RATE=24000
var player=AudioStreamPlayer.new()
var mode=""
var beat=0.
var total=0
var strip
var clock=0.
var last=-1
var feet=[]
func _ready():
	add_child(player)
	player.bus="Rozhraní"
func stop():
	player.stop()
	mode=""
	strip=null
func drum(buf,start,tone,gain):
	for i in 7500:
		var t=float(i)/RATE
		var idx=(start+i)*2
		if idx>=buf.size():break
		var wave=sin(TAU*(tone*t-1.6*exp(-48.*t)))*exp(-17.*t)+.19*sin(TAU*772.*t)*exp(-85.*t)
		var sample=buf.decode_s16(idx)+int(wave*gain*14000*minf(1.,t*210.))
		buf.encode_s16(idx,clampi(sample,-32767,32767))
func start(pattern,label,volume):
	stop()
	mode=pattern
	strip=label
	last=-1
	clock=0.
	beat=60./72.
	if pattern=="steps" and feet:beat=clampf(float(feet.reduce(func(x,y):return x+y))/feet.size(),.37,.94)
	total=18 if pattern=="gap" else 6 if pattern=="latch" else 12
	var sound=AudioStreamWAV.new()
	var buf=PackedByteArray()
	buf.resize((roundi(beat*RATE*total)+1000)*2)
	for i in total:
		if (pattern=="gap" and i==17) or (pattern=="lute" and i%6==5):continue
		var at=roundi(i*beat*RATE)
		var accent=(i%2==0 if pattern=="two" else i%3==0)
		drum(buf,at,86 if pattern!="latch" else 164,1. if accent or pattern=="gap" else .42)
		if pattern in ["two","three"] and (i%3==0 if pattern=="two" else i%2==0):drum(buf,at,305,.71)
		if pattern=="latch" and i==5:drum(buf,at,630,1.)
	sound.format=AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate=RATE
	sound.data=buf
	player.stream=sound
	player.volume_db=linear_to_db(maxf(.00001,volume*.68))
	player.play()
	display(0)
func display(i):
	if not is_instance_valid(strip):return
	var points=[]
	for k in 6:
		var v="○" if (mode=="lute" or i/6==2) and k==5 else "●" if i%6==k else "·"
		points.append(v+str(k+1))
	strip.text="     ".join(points)+"     /     "+("ticho" if (mode=="gap" and i==17) or (mode=="lute" and i%6==5) else "cvak" if mode=="latch" and i==5 else "1 · 3 · 5    ×    1 · 4" if mode in ["two","three"] else "72 BPM" if mode!="steps" else "tvoje kroky")
func _process(dt):
	if mode=="":return
	if not is_instance_valid(strip):
		stop()
		return
	clock+=dt
	var t=player.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency() if player.playing else clock
	var n=clampi(floori(t/beat),0,total-1)
	if n!=last:display(n);last=n
