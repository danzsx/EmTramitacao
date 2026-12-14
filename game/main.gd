extends "res://ui/paper.gd"

const Encounter=preload("res://systems/encounter.gd")
const Choices=preload("res://narrative/choices.gd")
const MEMORIES=preload("res://assets/memories.png")
var response:=""
var moment:String:
	get: return str(d.day)+"."+str(d.step)
const DEFAULT_KEYS={"Cima":KEY_W,"Baixo":KEY_S,"Esquerda":KEY_A,"Direita":KEY_D,"Interagir":KEY_E,"Mapa":KEY_M,"Agenda":KEY_J,"Esquiva":KEY_SPACE,"Correr":KEY_SHIFT}
const JOY=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_A,JOY_BUTTON_Y,JOY_BUTTON_X,JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER]
const Games=preload("res://systems/activities.gd")
const Dreams=preload("res://narrative/dreams.gd")
const PASTIMES=Games.TITLES
var contest:Games
var dream_sequence:=""
var dream_stage:int:
	get: return mini(2,d.practice)
const SIDE={
"Calendário":"Os dois calendários são do mesmo mês. Em um deles, todas as terças estão circuladas. No outro, arrancadas.",
"Água":"O galão faz glub. Depois de um segundo, outro glub responde debaixo do piso.",
"Rádio":"A rádio anuncia um minuto de silêncio. Um minuto depois, agradece o patrocínio da papelaria.",
"Estante":"Na lombada, em letras douradas, “Pequenas catástrofes resolvidas por decurso de prazo”.",
"Servidor":"O computador está imprimindo um pedido de férias para si mesmo.",
"Retratos":"Na fotografia anual do RH, a única coisa que muda de ano para ano é a moldura.",
"Relógio":"O pêndulo corre de um lado pro outro. Os ponteiros economizam esforço.",
"Barco":"A corda está frouxa. O barco não se afasta nem um centímetro.",
"Balança":"A placa diz que a balança foi aferida pelo Instituto de Pesos e Mágoas.",
"Croqui":"Alguém desenhou a saída de emergência do lado de fora do prédio.",
"Dominó":"Falta o seis duplo. Osvaldo joga como se ele estivesse ali.",
"Fonte":"Uma moeda para cada pedido. A prefeitura deve uma fortuna em troco.",
"Banco":"Alguém gravou duas iniciais no banco. J e R, com um teto por cima.",
"Janela":"Do outro lado da rua um homem rega uma planta de plástico. Ela cresceu.",
"Margem":"O reflexo das nuvens se move. O rio, não.",
"Mesa":"A caneca está no lugar exato que a marca de café reservou para ela.",
"Arquivo":"A maçaneta está gelada. Do outro lado, alguém folheia um livro.",
"Cama":"Ainda tenho uma coisa pra fazer. Melhor consultar a agenda.",
"Pauta":"Há um copo d’água para cada presente. E um para a ata."}
var autosave:Dictionary
var manual:Dictionary
var lines:Array=[]
var cursor:=0
var reveal:=0.
var after:=""
var doc:Dictionary={}
var result:=""
var verdict:=0
var log_page:=0
var page:="Pistas"
var remap:=""
var walking_sound:=0.
var last_joy:=0.
var choice_end:=0
var clock_beat:=0
var was_combat:=false
var lock_input:=0.
var testing:=false
var saved_room:=0

func _ready() -> void:
	testing="--qa" in OS.get_cmdline_user_args()
	if testing: session.folder="user://qa_"
	session.read_settings()
	fonts()
	setup_keys()
	if cfg["Tela cheia"] and not testing: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	add_child(world)
	world.show_behind_parent=true
	world.setup(session)
	add_child(sound)
	sound.setup(cfg)
	refresh_slots()
	change("title")

func setup_keys() -> void:
	var i:=0
	for k in DEFAULT_KEYS:
		if not InputMap.has_action(k): InputMap.add_action(k)
		InputMap.action_erase_events(k)
		var event:=InputEventKey.new()
		event.keycode=int(cfg.teclas.get(k,DEFAULT_KEYS[k]))
		InputMap.action_add_event(k,event)
		var joy:=InputEventJoypadButton.new()
		joy.button_index=JOY[i]
		InputMap.action_add_event(k,joy)
		i+=1

func keycap(k:String) -> String:
	if gamepad: return ["↑","↓","←","→","A","Y","X","B","RB"][DEFAULT_KEYS.keys().find(k)]
	return OS.get_keycode_string(int(cfg.teclas.get(k,DEFAULT_KEYS[k])))

func refresh_slots() -> void:
	autosave=session.read_slot("auto")
	manual=session.read_slot("manual")
	for s in [autosave,manual]:
		if s and (s.step>=Story.DAYS[s.day-1].size() or s.dream not in range(3) or s.look not in range(3) or s.skin not in range(3)): s.clear()

func save(slot:String="auto") -> void:
	world.save_position()
	if not session.save(slot): notify("Falha ao salvar o registro. Confira o espaço disponível.")

func play() -> void:
	change("world")
	update_goal()

func update_goal() -> void:
	world.target=goal[1] if d.room==goal[0] else ""
	world.refresh()
	if d.step==0 and d.day==1: world.points.erase("Mesa")
	world.pick()

func travel(room:int,p:Vector2=Vector2(504,589)) -> void:
	world.enter(room,p)
	play()
	fade=.35 if not cfg["Movimento reduzido"] else 0.
	sound.play("paper",.83)
	save()

func load_game(s:Dictionary) -> void:
	if s.is_empty(): return
	session.data=s.duplicate(true)
	world.refresh_style()
	travel(d.room,Vector2(d.x,d.y))

func _process(delta:float) -> void:
	elapsed+=delta
	t+=delta
	lock_input-=delta
	fade-=delta
	toast_time-=delta
	last_joy-=delta
	var v:=Input.get_vector("Esquerda","Direita","Cima","Baixo")
	if v==Vector2.ZERO: v=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var pads:=Input.get_connected_joypads()
	if pads:
		var analog:=Vector2(Input.get_joy_axis(pads[0],JOY_AXIS_LEFT_X),Input.get_joy_axis(pads[0],JOY_AXIS_LEFT_Y))
		if analog.length()>.26:
			v=analog.limit_length()
			if last_joy<=0 and buttons and mode not in ["world","combat"]:
				select(1 if (v.y if absf(v.y)>absf(v.x) else v.x)>0 else -1)
				last_joy=.23
	match mode:
		"world","combat":
			if mode=="combat" and world.combat.dash>0: v*=2.6
			world.move(v,delta,Input.is_action_pressed("Correr"))
			walking_sound-=delta
			if world.velocity.length()>5 and walking_sound<=0:
				sound.play("step")
				walking_sound=.23 if Input.is_action_pressed("Correr") else .33
			if mode=="combat":
				var state:String=world.combat.update(world.pos,delta)
				if state=="done":
					world.combat=null
					sound.play("bell")
					advance()
				elif state=="lost":
					world.combat=null
					session.change_lucidity(-9)
					travel(0)
					talk("Alex|Segunda-feira de novo. Meu crachá está molhado. Pelo menos a pasta ainda está aqui.")
		"talk": reveal+=delta*50
		"clock":
			world.clock_scene=t
			if t>=.5 and clock_beat==0:
				clock_beat=1
				sound.play("chair",.74)
			if t>=1.5 and clock_beat==1:
				clock_beat=2
				for i in 4: sound.play("chair",.83+.13*i)
			if t>4.6:
				world.clock_scene=0
				talk("Protocolo|Às cinco em ponto, todas as cadeiras se arrastam juntas. Ninguém se despede. Só três pessoas ficam.\nCida|Não olha pra porta. Deixa eles irem.\nTéo|Amanhã, se você lembrar disso, procura a gente.\nAlex|E se eu não lembrar?\nCida|Eu ligo antes do café esfriar.","next")
		"contest":
			if contest.tick(delta):
				if contest.id==0: session.change_lucidity(-8)
				if contest.wins>=3:
					d.money+=5
					session.mark("trofeu"+str(contest.id))
					notify("Vitória!   +5 moedas")
				else: notify("Placar final   %d / 5. Tente outra vez."%contest.wins)
				play()
				save()
	if world.visible: world.tick(delta)
	sound.ominous=world.visible and (d.room==2 or d.lucid>74 or d.day in [8,9,10])
	sound.quiet=mode=="clock"
	queue_redraw()

func select(by:int) -> void:
	if not buttons: return
	selected=posmod(selected+by,buttons.size())
	sound.play("tick")

func _input(e:InputEvent) -> void:
	if e is InputEventMouseMotion:
		gamepad=false
		for i in buttons.size():
			if buttons[i][0].has_point(e.position): selected=i
		return
	if not (e is InputEventKey or e is InputEventJoypadButton or e is InputEventMouseButton) or not e.is_pressed() or e.is_echo(): return
	if lock_input>0: return
	gamepad=e is InputEventJoypadButton
	var mouse:=e is InputEventMouseButton
	if remap!="":
		if e is InputEventKey:
			if e.keycode!=KEY_ESCAPE:
				if e.keycode in [KEY_ENTER,KEY_TAB,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
					notify("Tecla reservada para navegação.")
					return
				for k in DEFAULT_KEYS:
					if k!=remap and int(cfg.teclas.get(k,DEFAULT_KEYS[k]))==e.keycode:
						cfg.teclas[k]=int(cfg.teclas.get(remap,DEFAULT_KEYS[remap]))
				cfg.teclas[remap]=e.keycode
				setup_keys()
				session.write_file("config",cfg)
			remap=""
		return
	var cancel:bool=e.is_action_pressed("ui_cancel") or (mouse and e.button_index==MOUSE_BUTTON_RIGHT) or (gamepad and e.button_index==JOY_BUTTON_START)
	var accept:bool=e.is_action_pressed("ui_accept") or e.is_action_pressed("Interagir")
	if mode=="combat":
		if e.is_action_pressed("Esquiva"): world.combat.dodge()
		elif cancel:
			was_combat=true
			change("pause")
		elif accept or mouse:
			if world.combat.strike(world.pos): sound.play("stamp",.85)
		return
	if cancel:
		back()
		return
	if mode=="world":
		if (gamepad and e.button_index==JOY_BUTTON_LEFT_SHOULDER) or (e is InputEventKey and e.keycode==KEY_TAB):
			if leaf_for_friend()!="": dispatch("give")
		elif e.is_action_pressed("Mapa"): change("map")
		elif e.is_action_pressed("Agenda"): open_book()
		elif accept: interact()
		elif mouse and e.button_index==MOUSE_BUTTON_LEFT:
			for b in buttons:
				if b[0].has_point(e.position):
					dispatch(b[1])
					return
			if world.focus: interact()
		return
	if not buttons: return
	if mode=="contest" and contest.id==1 and not mouse:
		if e.is_action_pressed("ui_left") or e.is_action_pressed("Esquerda"):
			contest.choose(maxi(0,contest.lane-1))
			selected=contest.lane
			return
		if e.is_action_pressed("ui_right") or e.is_action_pressed("Direita"):
			contest.choose(mini(2,contest.lane+1))
			selected=contest.lane
			return
	if mouse:
		if e.button_index!=MOUSE_BUTTON_LEFT: return
		for b in buttons:
			if b[0].has_point(e.position):
				dispatch(b[1])
				return
	elif accept:
		dispatch(buttons[clampi(selected,0,buttons.size()-1)][1])
	elif e.is_action_pressed("ui_down") or e.is_action_pressed("ui_right") or e.is_action_pressed("Baixo") or e.is_action_pressed("Direita"): select(1)
	elif e.is_action_pressed("ui_up") or e.is_action_pressed("ui_left") or e.is_action_pressed("Cima") or e.is_action_pressed("Esquerda"): select(-1)
	elif (mode=="map" and e.is_action_pressed("Mapa")) or (mode=="book" and e.is_action_pressed("Agenda")): back()

func back() -> void:
	match mode:
		"world":
			was_combat=false
			change("pause")
		"pause":
			if was_combat: change("combat")
			else: play()
		"settings": change(previous)
		"keys": change("settings")
		"create","confirm_new","credits": change("title")
		"confirm_end": change("final")
		"contest": change("games")
		"talk","choice","clock","ending","title": pass
		"desk":
			if not result: play()
		_: play()

func open_book() -> void:
	log_page=0
	page="Pistas"
	change("book")

func talk(script:String,follow:String="") -> void:
	lines=[]
	script=Choices.resolve(script,session)
	for line in script.split("\n"):
		var pair:=line.split("|",true,1)
		lines.append([pair[0],pair[1]])
	after=follow
	cursor=0
	reveal=0
	change("talk")
	sound.play("paper")

func speak() -> void:
	var line:Array=lines[cursor]
	if not cfg["Texto imediato"] and reveal<line[1].length():
		reveal=line[1].length()
		return
	d.history.append(line[0]+" — "+line[1])
	cursor+=1
	reveal=0
	if cursor<lines.size(): return
	match after:
		"next":
			if moment in Choices.MOMENTS: change("choice")
			else: advance()
		"answer":
			session.mark(response)
			session.change_lucidity(3)
			if response=="promessa": d.practice+=1
			if response=="nomes": session.note("No verso de cada ficha, dois nomes. Cida e Téo.")
			advance()
		"world": play()
		_:
			play()
			save()

func advance() -> void:
	var id:=str(d.day)+"."+str(d.step)
	match id:
		"1.1": session.note("O bilhete na gaveta diz “Não carimbe o 0001”. A letra parece minha.")
		"1.4","5.3","10.1": session.bond("Cida",id)
		"1.5","4.2","8.2": session.bond("Téo",id)
		"1.9": session.change_lucidity(12)
		"3.2": session.note("Jurandir foi homologado. Rosa é o nome da filha.")
		"4.1": session.note("Vera usava o meu crachá antes de assumir a chefia.")
		"5.2": d.items.append("Retrato das irmãs")
		"6.4": session.note("O pedido é do prefeito. Cada carimbo nosso o mantém em movimento.")
		"7.2": session.note("Já tomei posse muitas vezes. Os bilhetes eram meus.")
		"8.3": d.items.append("Etiqueta de Nair")
		"9.2":
			session.mark("mae")
			d.items.erase("Etiqueta de Nair")
			session.change_lucidity(12)
	if id=="10.1":
		session.mark("irma")
		d.items.erase("Retrato das irmãs")
		session.change_lucidity(12)
	d.step+=1
	if d.step>=Story.DAYS[d.day-1].size():
		d.step=0
		d.day+=1
		world.enter(6)
		save()
		change("chapter")
	else:
		play()
		save()

func try_goal() -> void:
	var detail:String=goal[3]
	if detail.begins_with("@") and detail.substr(1).is_valid_int():
		open_doc()
		return
	match detail:
		"@craft":
			if d.gear.size(): talk("Téo|Você já montou um equipamento? Pode ficar com ele. Se perguntarem, é material de consumo.","next")
			else: change("craft")
		"@fight","@meeting":
			if d.lucid<50 and detail!="@meeting":
				talk("Alex|Só vejo estantes. A ficha reaparece quando minha lucidez chega a 50. Preciso de café ou água.")
				return
			world.combat=Encounter.new()
			world.combat.start({1:0,4:1,6:2,11:3}[d.day] if detail!="@meeting" else 4,d.gear,cfg["Assistência"])
			change("combat")
		"@clock":
			clock_beat=0
			change("clock")
		"@tree":
			talk("Jurandir|Banco bom esse. Tinha uma coisa aqui em cima… Não, bobagem minha.\nAlex|No chão ficou um círculo de pétalas. Ninguém sabe dizer de onde vieram." if session.flag("podado") else "Jurandir|Ainda bem que você deixou a árvore aqui. A Rosa dizia que a sombra era a nossa casa de verão.\nAlex|No tronco, dois nomes e o desenho de um telhado.","next")
		"@doors": change("doors")
		"@final": change("final")
		_: talk(detail,"next")

func open_doc() -> void:
	doc=docs.next_case(session,int(goal[3].substr(1)))
	if doc.is_empty():
		advance()
		return
	result=""
	sound.play("paper")
	change("desk")

func leaf_for_friend() -> String:
	var name_at_point:=world.focus
	for item in d.items:
		if item=="Memória de "+name_at_point: return item
	return ""

func interact() -> void:
	var k:=world.focus
	if k=="":
		notify("Aproxime-se de um losango para interagir.")
		return
	if k==world.target:
		try_goal()
		return
	match k:
		"Vera": talk("Vera|Bom trabalho. Seu empenho não passará despercebido.\nAlex|A pausa antes de “despercebido” dura exatamente um segundo.")
		"Cida","Téo":
			if session.mark("extra"+k):
				session.bond(k,"intervalo")
				talk("Cida|Aprendi a imitar o pessoal. Aguento horas sem piscar. O difícil é não rir quando o Osvaldo canta parabéns pra ele mesmo.\nAlex|Se quiser rir, eu fico de olho na porta.\nCida|Fecha ela. Você vai rir também." if k=="Cida" else "Téo|A primeira coisa que consertei aqui foi o ventilador. Minha mãe fez uma festa. Disse que eu tinha botado o ar pra circular na prefeitura.\nAlex|Um feito histórico.\nTéo|Né? Vou ligar pra ela hoje.")
			else: talk("Cida|A melhor hora de molhar uma planta é quando você se lembra dela." if k=="Cida" else "Téo|Se alguém disser que o sistema caiu, não levanta. Ele tá precisando descansar.")
		"Marli": talk("Marli|Tem uma chamada pra amanhã. Quer deixar recado ontem?")
		"Jurandir":
			if d.day>3 and session.flag("ipe") and session.mark("rosa"):
				talk("Alex|Rosa gravou o seu nome no ipê. Você se lembra?\nJurandir|Ela desenhava o telhado primeiro. Pra ninguém tomar chuva.")
			else: talk("Jurandir|Atendimento por ordem de chegada." if d.day>=4 else "Jurandir|O elevador deve estar no outro andar.\nAlex|Qual?\nJurandir|Justamente.")
		"Osvaldo": talk("Osvaldo|Hoje eu faço cinquenta e três. Semana passada fiz quarenta. Não recomendo.")
		"Café","Água":
			session.change_lucidity(15)
			notify("Uma pausa por vontade própria.   +15 lucidez")
			sound.play("bell",1.3)
		"Bancada": change("craft")
		"Competir": change("games")
		"Folha":
			session.mark(session.daily("folha"))
			var leaf:Array=Choices.LEAVES[(d.day-1)%Choices.LEAVES.size()]
			if "Memória de "+leaf[0] not in d.items and not session.flag("lembra"+leaf[0]):
				d.items.append("Memória de "+leaf[0])
				session.note(leaf[0]+" · "+leaf[1])
			session.change_lucidity(12)
			notify("Memória de "+leaf[0]+"   ·   +12 lucidez")
		"Sucata":
			session.mark(session.daily("sucata"))
			d.scrap+=3
			notify("Três peças recuperadas.")
		"Sonho":
			if session.flag(session.daily("praticou")): notify("Por hoje, já fiz algo só por mim.")
			else:
				dream_sequence=""
				change("practice")
		"Celular":
			session.change_lucidity(-5)
			notify("Mais uma página.   −5 lucidez")
		"Horta": change("plants")
		"Comprar": change("shop")
		"Pão":
			if d.money>=2:
				d.money-=2
				session.change_lucidity(12)
				notify("Pão na chapa.   +12 lucidez")
			else: notify("Faltam moedas. O café na Copa é por conta da casa.")
		"Rádio":
			if "Rádio de gaveta" in d.gear:
				talk("Rádio|… escuta, se ainda tem alguém aí, não assina sozinho. A correção exige duas testemunhas. E leva alguma coisa tua que não tenha matrícula.")
				session.note("Rádio · Duas amizades, duas memórias e um sonho podem mudar o pedido.")
			else: talk("Alex|"+SIDE[k])
		"Estante":
			if "Lanterna de scanner" in d.gear:
				talk("Alex|A luz do scanner atravessa o papel. Sob a tinta, a frase “a cópia vale enquanto restar alguém que se lembre do original”.")
				session.change_lucidity(5)
			else: talk("Alex|"+SIDE[k])
		_: talk("Alex|"+SIDE.get(k,"Uma etiqueta escrita à mão diz “aguardando despacho”." ))
	world.refresh()
	save()
func dispatch(action:String) -> void:
	if action!="speak" and mode!="contest": sound.play("tick")
	match action:
		"new":
			if autosave: change("confirm_new")
			else: dispatch("create")
		"create":
			session.reset()
			world.refresh_style()
			change("create")
		"look","skin","form","dream":
			d[action]=(d[action]+1)%3
			world.refresh_style()
		"begin":
			world.enter(0)
			save()
			change("chapter")
		"start":
			if d.day==1:
				var form:String=["Alex","Senhora","Senhor"][d.form]
				talk("Portaria|"+form+", pode entrar. Primeira porta à direita. Se chegar na quarta, volte uma.\nAlex|Bato o ponto. O cartão já tem um furo no lugar certo.\nPortaria|Siga o losango dourado. A chefia está esperando.")
			else: play()
		"continue": load_game(autosave)
		"manual": load_game(manual)
		"quit": get_tree().quit()
		"back": back()
		"interact": interact()
		"pause":
			was_combat=false
			change("pause")
		"settings":
			previous=mode
			change("settings")
		"keys": change("keys")
		"save":
			save("manual")
			refresh_slots()
			if manual: notify("Registro manual guardado.")
		"title":
			world.combat=null
			was_combat=false
			refresh_slots()
			change("title")
		"map": change("map")
		"book": open_book()
		"speak": speak()
		"forward":
			if result!="": open_doc()
		"finish":
			sound.play("stamp")
			change("ending")
		"credits": change("credits")
		"prev": log_page=maxi(0,log_page-1)
		"next": log_page+=1
		"Agora","Pistas","Pasta","Conversas":
			page=action
			log_page=0
		"door":
			session.note("Um corretivo branco escondeu seis metros de corredor. Abaixo da tinta, o nível da enchente.")
			talk("Alex|Doze metros na ida. Dezoito na volta. Abro a porta marcada com a diferença.\nObras|Na parte de dentro da porta há uma linha escura de lodo. Uma seta aponta para o rio.","next")
		"wrong": notify("Essa porta dá no começo do corredor. Confira a diferença.")
		"water":
			if session.mark(session.daily("water")):
				d.plant+=1
				session.change_lucidity(5)
				notify("Uma folha nova.   +5 lucidez")
			else: notify("A terra ainda está úmida.")
		"tea":
			if d.plant>0 and "Hortelã" in d.items:
				d.plant-=1
				session.change_lucidity(20)
				notify("Chá de hortelã.   +20 lucidez")
			else: notify("Cultive uma folha e compre hortelã na papelaria.")
		"tap": contest.choose(-1)
		_:
			if action.begins_with("pick"):
				contest.choose(int(action.right(1)))
				return
			if action.begins_with("note"):
				var part:=int(action.right(1))
				var solution:String=Dreams.SOLUTIONS[d.dream][dream_stage]
				if d.dream==0: sound.play("bell",[.7937,.8909,1.0][part])
				else: sound.play("paper")
				dream_sequence+=str(part)
				if dream_sequence==solution:
					var message:String=Story.DREAM[d.dream][dream_stage]
					session.mark(session.daily("praticou"))
					d.practice+=1
					session.change_lucidity(10)
					if d.practice==1:
						session.note(Dreams.CLUES[d.dream])
						message+="\\nAlex|"+Dreams.CLUES[d.dream]
					talk("Alex|"+message)
					save()
				elif not solution.begins_with(dream_sequence):
					dream_sequence=""
					notify("Algo ficou fora de ordem. Tente do início.")
				return
			if action.begins_with("reply"):
				var option:Array=Choices.MOMENTS[moment][int(action.right(1))]
				response=option[1]
				d.history.append("Alex — "+option[0])
				talk(option[2],"answer")
			elif action.begins_with("go"):
				travel(int(action.substr(2)))
			elif action.begins_with("stamp") and result=="":
				verdict=int(action.right(1))
				var auto:=verdict==3
				if auto: verdict=Docs.ANSWERS[doc.rule]
				result=docs.review(session,doc,verdict,auto)
				sound.play("stamp")
				t=0
				lock_input=.26
				selected=0
				save()
			elif action.begins_with("end"):
				choice_end=int(action.right(1))
				if choice_end!=3 or session.secret(): change("confirm_end")
			elif action.begins_with("make"):
				var item:=action.substr(4)
				if session.craft(item):
					notify(item+" guardado na pasta.")
					if goal[3]=="@craft": advance()
				else: notify("Equipamento já montado ou sucata insuficiente.")
				save()
			elif action.begins_with("buy"):
				var item:=action.substr(3)
				if d.money<4 or item in d.items: notify("Saldo insuficiente ou item já comprado.")
				else:
					d.money-=4
					if item=="Sucata": d.scrap+=3
					else: d.items.append(item)
					notify("Compra realizada.")
					save()
			elif action.begins_with("cfg"):
				var k:=action.substr(3)
				if cfg[k] is bool: cfg[k]=not cfg[k]
				else: cfg[k]=(int(cfg[k]/10)*10+10)%110
				if k=="Tela cheia": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if cfg[k] else DisplayServer.WINDOW_MODE_WINDOWED)
				session.write_file("config",cfg)
			elif action.begins_with("key"): remap=action.substr(3)
			elif action.begins_with("game"):
				contest=Games.new(int(action.right(1)),self)
				change("contest")
			elif action=="give":
				for leaf in Choices.LEAVES:
					if world.focus==leaf[0] and leaf_for_friend()!="":
						d.items.erase(leaf_for_friend())
						session.mark("lembra"+leaf[0])
						session.change_lucidity(8)
						session.note("Memória devolvida a "+world.focus+" no dia "+str(d.day)+".")
						talk(world.focus+"|"+leaf[2])
						save()
						return
				notify("Procure folhas soltas no Arquivo.")
	lock_input=maxf(lock_input,.065)

func draw_practice() -> void:
	card(Dreams.NAMES[d.dream],"TEMPO PARA MIM     /     ESTUDO %02d"%[dream_stage+1])
	para(Dreams.PROMPTS[d.dream][dream_stage],233,221,792,22)
	var answer:String=Dreams.SOLUTIONS[d.dream][dream_stage]
	for i in answer.length():
		var name_part:String=Dreams.LABELS[d.dream][int(dream_sequence[i])] if i<dream_sequence.length() else "…"
		box(Rect2(237+203*i,358,189,55),Color("e5d2ad"))
		words(name_part,244+203*i,369,21,INK,bold,175,1)
	for i in 3:
		button(Dreams.LABELS[d.dream][i],"note"+str(i),Rect2(237+269*i,470,253,58))
	button("Voltar","back",Rect2(821,579,207,50))

func draw_hud() -> void:
	var stamp:=str(d.day).pad_zeros(2)
	var time:String=["08:05","10:30","12:10","14:26","16:59"][mini(4,int(5.0*d.step/Story.DAYS[d.day-1].size()))]
	if d.room==6: time="19:15" if d.step>0 else "07:10"
	box(Rect2(24,21,289,85),DARK,8,Color("d4b982a9"))
	words("DIA "+stamp+"   /   "+time,44,33,16,GOLD,mono)
	words(Story.ROOMS[d.room],44,56,24,CREAM,serif,245)
	box(Rect2(30,114,208,33),DARK,17)
	var meter:=float(d.lucid)/100.
	box(Rect2(41,128,88,6),Color("385656"),3)
	if d.lucid: box(Rect2(41,128,88*meter,6),GOLD,3)
	words("Lucidez "+str(d.lucid),139,119,15,CREAM,bold,88)
	if mode=="combat":
		var battle=world.combat
		box(Rect2(741,21,512,91),DARK,8)
		words(battle.NAMES[battle.kind],763,31,26,CREAM,serif)
		words("Fôlego   %d / 5     ·     Pendências   %d"%[battle.hp,battle.foes.size()],764,71,17,GOLD,bold)
		box(Rect2(244,643,792,49),DARK,6)
		words(keycap("Interagir")+"   "+("Encerrar pauta" if battle.kind==4 else "Ação")+"       "+keycap("Esquiva")+"   Esquivar     ·     Aproxime-se do alvo",255,655,18,CREAM,bold,770,1)
		return
	var dest:String=Story.ROOMS[goal[0]]
	var task:String=goal[2]
	if d.lucid<50 and (goal[1]=="Arquivo" or goal[0]==2 or goal[3]=="@fight"):
		dest="Copa"
		task="Tome café até atingir 50 de lucidez"
	box(Rect2(836,21,420,81),DARK,8,Color("d4b982a9"))
	words("OBJETIVO    /    "+dest.to_upper(),856,34,15,GOLD,mono,374)
	words(task,856,57,20,CREAM,bold,381)
	button("Mapa   "+keycap("Mapa"),"map",Rect2(25,651,141,44))
	button("Agenda   "+keycap("Agenda"),"book",Rect2(176,651,157,44))
	button("Pausa","pause",Rect2(1123,651,132,44))
	if world.focus and not (d.day==1 and d.step==0 and world.focus!="Vera"):
		button(keycap("Interagir")+"   "+world.focus,"interact",Rect2(482,622,308,51))
		if leaf_for_friend()!="":
			button("Devolver memória   "+("LB" if gamepad else "Tab"),"give",Rect2(811,626,274,44))
	elif d.day==1 and d.step==0:
		box(Rect2(403,632,473,51),DARK,7)
		words(("Analógico" if gamepad else "W A S D   ou   setas")+"   ·   Andar       "+keycap("Interagir")+"   ·   Interagir",418,645,17,CREAM,bold,442,1)

func book() -> void:
	card("Agenda de Alex","DIA %02d     /     "%d.day+Story.TITLES[d.day-1].to_upper())
	for i in 4:
		var label:String=["Agora","Pistas","Pasta","Conversas"][i]
		button(label,label,Rect2(226+i*205,188,197,44),0 if page==label else 1)
	var entries:Array=[]
	match page:
		"Agora":
			entries=[Story.ROOMS[goal[0]]+" · "+goal[2],"Lucidez · "+Session.BANDS[session.band()]+"   /   "+str(d.lucid),"Cida   %d / 4      Téo   %d / 4"%[d.friends.Cida,d.friends["Téo"]],Session.DREAMS[d.dream]+"    "+str(mini(3,d.practice))+" / 3    ·    Pratique em casa em dias diferentes.","Converse com os amigos fora das tarefas para fortalecer os laços."]
		"Pistas": entries=d.notes.duplicate()
		"Pasta": entries=["Moedas   %d       Sucata   %d       Folhas   %d"%[d.money,d.scrap,d.plant]]+d.gear+d.items
		"Conversas": entries=d.history.duplicate()
	if page in ["Pistas","Conversas"]: entries.reverse()
	var per:=3 if page=="Conversas" else 5
	if not entries: entries=["Ainda não há registros nesta aba."]
	log_page=clampi(log_page,0,int((entries.size()-1)/per))
	for i in per:
		var index:=log_page*per+i
		if index<entries.size(): para(entries[index],233,246+i*(107 if per==3 else 63),806,17,INK)
	button("Anterior","prev",Rect2(226,582,180,46),1)
	words("%d / %d"%[log_page+1,ceili(float(entries.size())/per)],433,592,21,INK,mono)
	button("Seguinte","next",Rect2(591,582,193,46),1)
	button("Fechar","back",Rect2(811,582,223,46))

func draw_menu() -> void:
	match mode:
		"title": title(not autosave.is_empty(),not manual.is_empty())
		"create": create_screen()
		"chapter":
			backdrop()
			draw_rect(FULL,Color("081f21c9"))
			var act:=0 if d.day<4 else (1 if d.day<8 else (2 if d.day<11 else 3))
			words("ATO   "+["I","II","III","IV"][act]+"    /    "+Story.ACTS[act].to_upper(),160,201,21,GOLD,mono,960,1)
			words(Story.TITLES[d.day-1],100,260,62,CREAM,serif,1080,1)
			words("DIA   %02d"%d.day,160,377,20,MUTED,mono,960,1)
			button("Bater o ponto" if d.day==1 else "Começar o dia","start",Rect2(496,483,288,52))
		"world","combat": draw_hud()
		"choice":
			draw_rect(FULL,FADE)
			box(Rect2(209,408,862,244),PAPER,8)
			var options:Array=Choices.MOMENTS[moment]
			words(options[0],247,438,24,INK,serif,785)
			for i in [1,2]:
				button(options[i][0],"reply"+str(i),Rect2(246,490+(i-1)*65,787,54),1)
		"talk":
			var art_index:int={"1.11":0,"6.2":1,"6.4":1,"7.2":2,"10.1":3}.get(moment,-1)
			if art_index>=0 and after in ["next","answer"]:
				draw_texture_rect_region(MEMORIES,FULL,Rect2(836*(art_index%2)+2,470*(art_index/2)+2,832,466))
			speech(lines[cursor],999 if cfg["Texto imediato"] else int(reveal))
		"clock":
			draw_rect(FULL,Color(0,0,0,clampf((t-2.8)*.5,0,.8)))
			words("16:59" if t<1.5 else "17:00",0,101,56,CREAM,serif,1280,1)
			if t>1.5: words("As cadeiras se arrastam juntas.",0,605,23,CREAM,bold,1280,1)
		"desk": desk(doc,result,verdict)
		"final": desk({"title":"Pedido de estabilidade","id":"1","person":"Município de São Bento do Protocolo","rule":0,"body":"Eu, que prometi cuidar desta cidade e não pude, peço uma coisa só. Que nunca mais aconteça nada."},"",0,true)
		"confirm_end","confirm_new":
			card(Story.FINALS[choice_end][0] if mode=="confirm_end" else "Novo expediente","CONFIRMAÇÃO")
			para("O despacho vai encerrar a história. O registro automático ficará salvo antes da decisão." if mode=="confirm_end" else "Ao assinar a posse, o registro automático anterior será substituído. O registro manual será preservado.",230,234,795,25)
			button("Voltar","back",Rect2(233,503,350,59),1)
			button("Carimbar" if mode=="confirm_end" else "Preparar ficha","finish" if mode=="confirm_end" else "create",Rect2(625,503,410,59))
		"map":
			card("São Bento do Protocolo","DESTINO     /     "+Story.ROOMS[goal[0]].to_upper()+"     ·     "+goal[2])
			var count:=0
			for i in Story.ROOMS.size():
				if Story.UNLOCK[i]>d.day or (i==2 and (d.day==1 and d.step<9 or d.lucid<50)): continue
				var key:String=Story.ROOMS[i]
				var first:bool=d.day==1
				var pos:=Vector2(224+(count%3)*274,193+int(count/3)*72)
				var panel:=Rect2(pos,Vector2(260,275 if first else 63))
				var focus:bool=buttons.size()==selected
				buttons.append([panel,"go"+str(i)])
				var photo=World.PHOTOS[i] if i<2 else World.PHOTOS[2+(i-2)/4]
				var cut:=Rect2(Vector2.ZERO,photo.get_size()) if i<2 else Rect2(((i-2)%2)*724+3,((i-2)%4/2)*543+3,718,537)
				box(panel,INK if focus else Color("ead8b3"),6,GOLD if focus else Color("d4b88c"),2)
				if first:
					draw_texture_rect_region(photo,Rect2(pos+Vector2(6,6),Vector2(248,187)),cut)
					words(key,pos.x+16,pos.y+202,21,CREAM if focus else INK,serif,230)
					words("OBJETIVO" if i==goal[0] else ("VOCÊ ESTÁ AQUI" if i==d.room else "VISITAR"),pos.x+16,pos.y+237,15,GOLD if focus else RUST,mono)
				else:
					draw_texture_rect_region(photo,Rect2(pos+Vector2(5,5),Vector2(70,53)),cut)
					words(key+(" •" if i==d.room else ""),pos.x+86,pos.y+17,18,CREAM if focus else (RUST if i==goal[0] else INK),bold,163)
				count+=1
			if d.day==1:
				para("Os setores abrem conforme o expediente avança. Aproveite o intervalo para conversar com os colegas.",228,491,762,19)
			words("•  Local atual     /     O Arquivo exige 50 de lucidez.",228,590,17,GREEN,bold,569)
			button("Voltar","back",Rect2(830,576,213,51))
		"book": book()
		"pause":
			card("Expediente suspenso","PAUSA    /    "+Story.TITLES[d.day-1])
			button("Retomar","back",Rect2(235,213,365,57))
			if not was_combat: button("Salvar registro","save",Rect2(235,288,365,57),1)
			button("Preferências","settings",Rect2(235,363,365,57),1)
			button("Menu inicial","title",Rect2(235,438,365,57),1)
			prop(5,Rect2(690,219,290,293))
			words("O ponto pode esperar.",665,543,21,GREEN,serif,348,1)
		"settings","keys":
			if previous=="title": backdrop()
			card("Preferências" if mode=="settings" else "Teclado","SELECIONE PARA ALTERAR" if not remap else "PRESSIONE UMA TECLA PARA "+remap.to_upper()+"   /   ESC CANCELA")
			var names:Array=cfg.keys() if mode=="settings" else DEFAULT_KEYS.keys()
			for i in 9:
				var k:String=names[i]
				var value:String=keycap(k) if mode=="keys" else (("Sim" if cfg[k] else "Não") if cfg[k] is bool else str(cfg[k])+"%")
				button(k+"   ·   "+value,("cfg" if mode=="settings" else "key")+k,Rect2(228+(i%2)*416,193+int(i/2)*71,397,56),1)
			if mode=="settings": button("Configurar teclado","keys",Rect2(644,477,397,56),1)
			button("Voltar","back",Rect2(800,565,240,53))
		"ending":
			backdrop()
			draw_rect(FULL,Color("071d20e4"))
			var ending:Array=Story.FINALS[choice_end]
			words("PROCESSO Nº 0001     /     DECISÃO",165,86,19,GOLD,mono)
			words(ending[0],160,136,47,CREAM,serif,946)
			var y:=247.
			for i in range(1,4): y=para(ending[i],168,y,928,23,CREAM)+21
			words("Jurandir lembra o telhado de Rosa." if session.flag("rosa") else "No banco da praça, uma peça de dominó.",169,554,19,GOLD,bold)
			button("Créditos","credits",Rect2(867,594,230,52))
		"credits":
			backdrop()
			draw_rect(FULL,Color("081d20d8"))
			words("Em Tramitação",0,146,51,CREAM,serif,1280,1)
			words("História e conceito   ·   Projeto Em Tramitação",0,270,22,GOLD,bold,1280,1)
			words("Produção assistida por IA   ·   Godot Engine",0,320,22,CREAM,body,1280,1)
			words("Obrigado por ficar até depois das cinco.",0,421,22,CREAM,serif,1280,1)
			button("Menu inicial","title",Rect2(491,531,298,56))
		_: draw_activity()

func draw_activity() -> void:
	match mode:
		"doors":
			card("O corredor","OBRAS    /    PARECER DE MEDIÇÃO")
			para("Doze metros na ida. Dezoito na volta. A placa diz que só a diferença leva ao rio. Qual das portas abrir?",233,218,800,25)
			for i in 3: button(["12 m","6 m","18 m"][i],"door" if i==1 else "wrong",Rect2(235+i*275,410,245,60))
		"craft":
			card("Bancada de Téo","SUCATA DISPONÍVEL    /    "+str(d.scrap))
			var i:=0
			for item in Session.RECIPE:
				if d.day==1 and i>2: break
				var extra:String="Pronto" if item in d.gear else str(Session.RECIPE[item])+" peças"
				button(item+"   ·   "+extra,"make"+item,Rect2(230,194+i*67,429,52),1)
				words(["Impacto reforçado","Lê trechos apagados","Mantém a produtividade","Capta recados da cidade","Aumenta o alcance"][i],683,207+i*67,18,INK,bold,342)
				i+=1
		"shop":
			card("Papelaria","CAIXA    /    %d MOEDAS"%d.money)
			for i in 3:
				var item:String=["Sucata","Hortelã","Espada-de-são-jorge"][i]
				button(item+"   ·   4 moedas","buy"+item,Rect2(236,212+78*i,465,60),1)
			prop(7,Rect2(750,217,264,255))
		"plants":
			card("Jardim da repartição","SAMAMBAIA   /   "+str(d.plant)+" FOLHAS")
			prop(5,Rect2(676,191,326,324))
			para("A samambaia estremece quando alguém mente. Regue uma vez por dia. Com hortelã, faça um chá.",229,209,410,21)
			button("Regar a planta","water",Rect2(228,391,380,58),1)
			button("Preparar infusão","tea",Rect2(228,463,380,58),1)
		"games":
			card("Jogos municipais","INSCRIÇÕES ABERTAS    /    5 MOEDAS POR VITÓRIA")
			for i in 5: button(PASTIMES[i],"game"+str(i),Rect2(234,189+70*i,557,55),1)
			prop(6,Rect2(819,257,209,205))
		"contest":
			contest.paint(self)
			return
		"practice":
			draw_practice()
			return
	button("Voltar","back",Rect2(818,577,223,51))

func _draw() -> void:
	buttons.clear()
	draw_menu()
	if fade>0: draw_rect(FULL,Color(0.04,.1,.1,fade*2.6))
	if toast_time>0:
		var y:=127 if mode=="world" else 10
		box(Rect2(284,y,712,44),DARK,7,GOLD)
		words(toast,300,y+9,18,CREAM,bold,680,1)
