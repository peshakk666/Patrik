extends AudioStreamPlayer
const TITLE="Patrik, cesta za Elohim"
const CACHE="user://patrik-song.mp3"
var app
var picker
var mix=0.
var active=false
func setup(owner_node):
	app=owner_node
	volume_db=-80
	if not install(CACHE,false) and ResourceLoader.exists("res://Hudba/Patrik.mp3"):
		use(load("res://Hudba/Patrik.mp3"))
	get_window().files_dropped.connect(dropped)
func dropped(files):
	for path in files:
		if path.get_extension().to_lower()=="mp3":
			select_file(path)
			return
func use(track):
	stream=track
	stream.loop=true
	stream_paused=false
	active=true
	mix=0.
	play()
func install(path,remember=true):
	if not FileAccess.file_exists(path):return false
	var track=AudioStreamMP3.load_from_file(path)
	if track==null or track.get_length()<=0:return false
	use(track)
	if remember and path!=CACHE:
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(CACHE+".new"))!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(CACHE+".new"),ProjectSettings.globalize_path(CACHE))!=OK:
			app.ui.note("Píseň hraje. Místní kopii se nepodařilo uložit.")
	return true
func select_file(path):
	if install(path):app.ui.note("♫   "+TITLE)
	else:app.ui.note("Soubor nelze přehrát. Vyber jinou nahrávku MP3.")
	if app.ui.section=="music":app.ui.music_panel()
func browse():
	if picker==null:
		picker=FileDialog.new()
		picker.access=FileDialog.ACCESS_FILESYSTEM
		picker.file_mode=FileDialog.FILE_MODE_OPEN_FILE
		picker.filters=PackedStringArray(["*.mp3 ; Píseň ve formátu MP3"])
		picker.title="Vyber nahrávku • "+TITLE
		picker.use_native_dialog=OS.get_name()=="Windows"
		picker.current_dir=OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		app.ui.add_child(picker)
		picker.file_selected.connect(select_file)
	picker.popup_centered_ratio(.72)
func toggle():
	if stream==null:
		browse()
		return
	active=not active
	stream_paused=not active
	if active and not playing:play()
	if app.ui.section=="music":app.ui.music_panel()
	else:app.ui.note("♫   "+(TITLE if active else "Pozastaveno"))
func _process(dt):
	if app==null:return
	var muted=app.in_village() and app.village.weather.muted
	var level=.64
	mix=move_toward(mix,level if active and not muted else 0.,dt*.65)
	volume_db=linear_to_db(maxf(.0001,mix*float(app.options.music)*app.voice.duck*sqrt(app.veil.spirit.duck)))
	app.sound.suppress=active
	if app.in_village():app.village.get_node("Atmosfera").suppress=active

func _exit_tree():
	stop()
	stream=null
