extends Node
const LIB={"paper":preload("res://audio/paper.wav"),"tick":preload("res://audio/tick.wav"),"step":preload("res://audio/step.wav"),"chair":preload("res://audio/chair.wav"),"bell":preload("res://audio/bell.wav"),"stamp":preload("res://audio/stamp.wav")}
const LOOPS=[preload("res://audio/office.wav"),preload("res://audio/water.wav"),preload("res://audio/fan.wav")]
var layers:Array[AudioStreamPlayer]=[]
var config:Dictionary
var ominous:=false
var quiet:=false

func setup(settings:Dictionary) -> void:
	config=settings
	if DisplayServer.get_name()=="headless": return
	for stream in LOOPS:
		var p:=AudioStreamPlayer.new()
		var sound:AudioStreamWAV=stream.duplicate()
		sound.loop_mode=AudioStreamWAV.LOOP_FORWARD
		sound.loop_end=int(sound.get_length()*sound.mix_rate)
		p.stream=sound
		p.volume_db=-80
		layers.append(p)
		add_child(p)
		p.play()

func _process(delta:float) -> void:
	for i in layers.size():
		var n:float=config["Ambiente" if i==2 else "Música"]*.01
		var active:bool=i==2 or i==int(ominous)
		var goal:=n*(.23 if i==2 else .34) if active and not quiet else 0.
		layers[i].volume_db=linear_to_db(maxf(.0001,move_toward(db_to_linear(layers[i].volume_db),goal,delta*(1.9 if quiet else .28))))

func play(id:String,pitch:float=1.0) -> void:
	if not config.Som or not layers: return
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.stream=LIB[id]
	p.pitch_scale=pitch*randf_range(.976,1.021)
	p.volume_db=linear_to_db(config.Som*.006)
	p.finished.connect(p.queue_free)
	p.play()

func _exit_tree() -> void:
	for player in get_children():
		player.stop()
		player.stream=null
