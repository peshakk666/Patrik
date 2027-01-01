extends HBoxContainer
# One pitch per ending. Each pair is part of the place definition, never array order.
# Sample, tuning in semitones, sounding note in Czech notation, staff height.
const STRINGS=[preload("res://wild/string0.wav"),preload("res://wild/string1.wav"),preload("res://wild/string2.wav"),preload("res://wild/string3.wav")]
const TONES={
	"path_apple":[[0,0,"D4",4],[0,-5,"A3",2]],
	"path_call":[[2,0,"A4",8],[1,0,"Fis4",6]],
	"path_house":[[0,-3,"H3",3],[0,2,"E4",5]],
	"path_infinite":[[3,2,"E5",12],[2,2,"H4",9]],
	"path_last":[[3,4,"Fis5",13],[3,-1,"Cis5",10]],
	"path_garden":[[1,1,"G4",7],[0,-12,"D3",0]],
	"path_morning":[[3,0,"D5",11],[1,-12,"Fis3",1]]
}
var player=AudioStreamPlayer.new()
var caption:Label
var slots=[]
var active=-1
var tones=[]
var titles=[]
var field

static func tune(voice,tone,amplitude):
	voice.stream=STRINGS[tone[0]]
	voice.pitch_scale=pow(2.,tone[1]/12.)
	voice.volume_db=linear_to_db(maxf(.00001,amplitude))
	if amplitude>0.:voice.play()

func build(world,footer):
	field=world.wild
	caption=footer
	var visits=world.rpg.paths.visits
	var order=world.rpg.data.heard
	add_child(player)
	add_theme_constant_override("separation",0)
	for i in 7:
		var b=Button.new()
		b.flat=true
		b.custom_minimum_size=Vector2(42,86)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		add_child(b)
		slots.append(b)
		if i<order.size():
			var id=order[i]
			var tone=visits.note_for(id)
			tones.append(tone)
			titles.append(tone[2]+"    ·    "+visits.current(id).title+"    /    "+field.PLACES[visits.origin(id)][0])
			b.tooltip_text=titles[i]
			b.pressed.connect(preview.bind(i))
			b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		else:
			b.disabled=true
			b.focus_mode=Control.FOCUS_NONE
	resized.connect(queue_redraw)

func preview(i):
	active=i
	caption.text=titles[i]
	player.stop()
	if not field.quiet():tune(player,tones[i],.52*field.app.options.effects)
	queue_redraw()

func _draw():
	if slots.is_empty():return
	var font=ThemeDB.fallback_font
	var ink=Color("466073")
	var line=PackedVector2Array()
	for j in 5:draw_line(Vector2(0,15+j*10),Vector2(size.x,15+j*10),Color("334758"),1.,true)
	for i in slots.size():
		var known=i<tones.size()
		var x=size.x*(i+.5)/7.
		var p=Vector2(x,55.-tones[i][3]*3.1 if known else 35.)
		var tint=Color("ffca74") if i==active else Color("83ddbc") if known else ink
		if known:
			if not line.is_empty():draw_line(line[-1],p,Color("65b79c"),1.4,true)
			line.append(p)
			draw_circle(p,8.,Color("112435"))
			draw_circle(p,4.6,tint)
			draw_line(p+Vector2(4,0),p+Vector2(4,-13),tint,1.5,true)
		draw_arc(p,9 if i==active else 7,0,TAU,24,tint,1.,true)
		draw_string(font,Vector2(x-24,80),tones[i][2] if known else "·",HORIZONTAL_ALIGNMENT_CENTER,48,15,tint)
