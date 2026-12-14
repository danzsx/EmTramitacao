extends RefCounted

signal changed
const VERSION := 1
const RECIPE := {"Carimbo de chumbo":2, "Lanterna de scanner":3, "Mouse autônomo":3, "Rádio de gaveta":4, "Estilingue administrativo":3}
const DREAMS := ["Música","Desenho","Cozinha"]
const FORMS := ["Alex","Ela","Ele"]
const BANDS := ["Automático","Rotina","Desperto","À flor da pele"]
var data: Dictionary
var folder := "user://"
var settings := {"Som":80,"Música":65,"Ambiente":60,"Texto maior":false,"Alto contraste":false,"Movimento reduzido":false,"Assistência":false,"Texto imediato":false,"Tela cheia":false,"teclas":{}}

func _init() -> void:
	reset()

func reset() -> void:
	data = {"version":VERSION,"day":1,"step":0,"room":0,"x":480,"y":574,"lucid":45,"dream":0,"look":0,"form":0,"skin":0,"money":4,"scrap":5,"gear":[],"notes":[],"flags":{},"docs":{},"friends":{"Cida":0,"Téo":0},"practice":0,"plant":0,"history":[],"items":[],"last":0,"seed":0}

func mark(key:String) -> bool:
	if flag(key): return false
	data.flags[key] = true
	return true

func flag(key:String) -> bool:
	return data.flags.get(key,false)

func daily(key:String) -> String:
	return str(data.day)+"_"+key

func change_lucidity(delta:int) -> void:
	data.lucid = clampi(int(data.lucid)+delta,0,100)
	changed.emit()

func band() -> int:
	return int(data.lucid / 25.0) if data.lucid < 100 else 3

func note(line:String) -> void:
	if not data.notes.has(line): data.notes.append(line)

func bond(who:String,key:String) -> void:
	if mark(who+key):
		data.friends[who] = mini(4,data.friends[who]+1)
		change_lucidity(8)

func craft(item:String) -> bool:
	if item not in RECIPE or item in data.gear or data.scrap < RECIPE[item]: return false
	data.scrap -= RECIPE[item]
	data.gear.append(item)
	return true

func secret() -> bool:
	return data.friends.Cida==4 and data.friends["Téo"]==4 and data.practice>=3 and flag("irma") and flag("mae")

func stamp(id:String,choice:int,automatic:bool,correct:bool) -> bool:
	if data.docs.has(id): return false
	data.docs[id]=choice
	data.money += (4 if automatic else 2) if correct else 0
	if "Mouse autônomo" in data.gear and not automatic: data.money+=1
	data.scrap += 1
	change_lucidity((-2 if "Espada-de-são-jorge" in data.items else -3) if automatic else (1 if correct else -1))
	if id=="201":
		mark("podado" if choice==0 else "ipe")
		note("A sombra do ipê sumiu da praça." if choice==0 else "O pedido de poda ficou sem efeito. O ipê continua lá.")
	return true

func write_file(name:String,payload:Dictionary) -> bool:
	var path := folder+name+".json"
	var f := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null: return false
	f.store_string(JSON.stringify(payload))
	f.flush()
	var good := f.get_error()==OK
	f.close()
	if not good: return false
	if FileAccess.file_exists(path):
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK

func save(slot:String="auto") -> bool:
	data.last=int(Time.get_unix_time_from_system())
	return write_file(slot,data)

func read_file(path:String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parser:=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK: return {}
	return parser.data if parser.data is Dictionary else {}

func read_slot(slot:String) -> Dictionary:
	for suffix in [".json",".json.bak"]:
		var p := read_file(folder+slot+suffix)
		if p.get("version")!=VERSION or not p.has_all(data.keys()): continue
		for k in data:
			if data[k] is int and (p[k] is float or p[k] is int): p[k]=int(p[k])
		if p.day not in range(1,13) or p.room not in range(14) or not p.step is int: continue
		if p.step<0 or p.step>=preload("res://narrative/story.gd").DAYS[p.day-1].size(): continue
		if p.form not in range(3) or p.dream not in range(3) or p.look not in range(3) or p.skin not in range(3): continue
		if not (p.docs is Dictionary and p.flags is Dictionary and p.friends is Dictionary and p.friends.has_all(["Cida","Téo"])): continue
		if not (p.gear is Array and p.history is Array and p.items is Array and p.notes is Array): continue
		if not (p.x is int and p.y is int and p.lucid in range(101)): continue
		return p
	return {}

func read_settings() -> void:
	var cfg := read_file(folder+"config.json")
	for k in settings:
		if not cfg.has(k): continue
		if settings[k] is int: settings[k]=clampi(int(cfg[k]),0,100)
		elif typeof(settings[k])==typeof(cfg[k]): settings[k]=cfg[k]
