extends RefCounted

const TITLES=["Campeonato de scroll","Corrida de cadeiras","Duelo de carimbos","Enrolação sincronizada","Torneio de plantas"]
const HOW=["Acerte o círculo dourado quando cada mensagem cruzar a linha. A partida custa 8 de lucidez.","Troque de faixa antes de esbarrar nas cinco pilhas de papel. Use esquerda e direita ou toque numa faixa.","Carimbe apenas a ficha com a via original antes que a mesa mude.","Quando Vera se virar, toque para parecer ocupado. Não desperte suspeitas enquanto ela estiver de costas.","A folha maior dá mais pontos. Cultive a samambaia para aumentar seu valor. Escolha uma folha por rodada."]
const TAP=["Rolar","Trocar de faixa","Carimbar","Trabalhar","Exibir"]
var id:int
var round_id:=0
var wins:=0
var time:=0.
var lane:=1
var target:=0
var window:=1.
var easy:bool
var seed_value:=0
var last_win:=false
var hold:=0.
var plant_size:int
var sound

func _init(activity:int,game) -> void:
	id=activity
	easy=game.cfg["Assistência"]
	plant_size=game.d.plant
	sound=game.sound
	pick()

func pick() -> void:
	target=randi_range(0,2)
	seed_value=randi_range(0,99)
	window=1.1 if easy else .74
	time=0.

func choose(index:int) -> void:
	if hold>0: return
	match id:
		0: answer(absf(time-1.6)<(.34 if easy else .22))
		1: lane=index if index>=0 else (lane+1)%3
		2: answer(index==target)
		3: answer(time>=.84+seed_value*.014 and time<=.84+seed_value*.014+window)
		4: answer(index==target or plant_size>=5)

func answer(win:bool) -> void:
	last_win=win
	if win: wins+=1
	hold=.42
	sound.play("bell" if win else "paper",1.3 if win else .8)

func tick(dt:float) -> bool:
	if hold>0:
		hold-=dt
		if hold<=0:
			round_id+=1
			if round_id>=5: return true
			pick()
		return false
	time+=dt*(.68 if easy else 1.)
	match id:
		0:
			if time>=1.99: answer(false)
		1:
			if time>=1.7: answer(lane!=target)
		2:
			if time>=3.35: answer(false)
		3:
			if time>.84+seed_value*.014+window: answer(false)
	return false

func paint(g) -> void:
	g.card(TITLES[id],"RODADA %d DE 5     /     %d ACERTOS"%[round_id+1,wins])
	g.para(HOW[id],235,191,794,19)
	match id:
		0:
			g.box(Rect2(254,289,775,152),g.INK,8)
			g.draw_line(Vector2(843,294),Vector2(843,437),g.GOLD,4)
			var cx:=279+352*time
			g.draw_circle(Vector2(cx,364),30,g.GOLD)
			g.words(str(round_id+1),cx-19,346,24,g.INK,g.bold,38,1)
			g.button(TAP[id],"tap",Rect2(481,482,300,55))
		1:
			for i in 3:
				var x:=296+i*240
				g.box(Rect2(x,279,204,211),Color("d4be94"),5)
				if target==i:
					for j in 4:
						g.box(Rect2(x+47+j*3,277+time*78+j*4,101,36),g.CREAM,2,g.RUST)
				if lane==i:
					g.box(Rect2(x+57,434,94,39),g.INK)
					g.draw_circle(Vector2(x+69,475),8,g.DARK)
					g.draw_circle(Vector2(x+139,475),8,g.DARK)
					g.words("Alex",x+57,438,20,g.CREAM,g.bold,94,1)
				g.button(["Esquerda","Meio","Direita"][i],"pick"+str(i),Rect2(x,496,204,46),1)
		2:
			for i in 3:
				var x:=261+263*i
				g.box(Rect2(x,294,217,152),g.CREAM,3,g.INK)
				g.words("Nº  "+str(seed_value+i+100),x+19,311,19,g.INK,g.mono)
				g.draw_line(Vector2(x+19,351),Vector2(x+189,351),g.INK)
				g.words("ORIGINAL" if target==i else "CÓPIA",x+19,376,23,g.RUST,g.mono)
				g.button("Carimbar","pick"+str(i),Rect2(x,473,217,52))
			g.box(Rect2(260,552,742*clampf(1-time/3.35,0,1),5),g.RUST)
		3:
			var visible:=time>=.84+seed_value*.014
			if visible: g.draw_texture_rect_region(g.World.CAST,Rect2(389,264,116,197),g.World.frame(5))
			else: g.prop(7,Rect2(362,312,148,133))
			g.words("Vera está olhando!" if visible else "Passos no corredor…",530,338,28,g.RUST if visible else g.INK,g.serif)
			g.button(TAP[id],"tap",Rect2(481,482,300,55))
		4:
			for i in 3:
				var x:=251+264*i
				var h:=194 if i==target else (143+((seed_value+i*11)%28))
				g.prop(5,Rect2(x+(218-h)*.5,454-h,h,h))
				g.button("Exibir","pick"+str(i),Rect2(x,480,218,49))
	if hold>0: g.words("Ponto!" if last_win else "Quase…",239,590,23,g.GREEN if last_win else g.RUST,g.serif)
	else: g.words("Marque 3 pontos para vencer.",239,592,17,g.INK,g.bold)
	g.button("Sair","back",Rect2(817,574,218,53))
