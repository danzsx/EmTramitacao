extends Control
const Story=preload("res://narrative/story.gd")
const World=preload("res://world/rooms.gd")
const Session=preload("res://core/session.gd")
const Docs=preload("res://systems/documents.gd")
const COVER=preload("res://assets/cover.png")
const DESK=preload("res://assets/desk.png")
const OBJECTS=preload("res://assets/objects.png")
const SEAL=preload("res://assets/seal.svg")
const INK=Color("183437")
const DARK=Color("10282a")
const PAPER=Color("faebca")
const CREAM=Color("fff4d9")
const GOLD=Color("f9c47a")
const RUST=Color("a34730")
const GREEN=Color("34665a")
const FADE=Color("091918bd")
const MUTED=Color("b7cfbf")
const FULL=Rect2(0,0,1280,720)
var session:=Session.new()
var world:=World.new()
var sound:=preload("res://audio/director.gd").new()
var docs:=Docs.new()
var buttons:Array=[]
var selected:=0
var mode:="title"
var previous:="title"
var elapsed:=0.
var t:=0.
var toast:=""
var toast_time:=0.
var fade:=0.
var gamepad:=false
var serif:=SystemFont.new()
var body:=SystemFont.new()
var mono:=SystemFont.new()
var bold:=SystemFont.new()
var d:Dictionary:
	get: return session.data
var goal:Array:
	get: return Story.DAYS[d.day-1][d.step]
var cfg:Dictionary:
	get: return session.settings

func fonts() -> void:
	serif.font_names=PackedStringArray(["Georgia","Cambria","DejaVu Serif"])
	serif.font_weight=700
	body.font_names=PackedStringArray(["Segoe UI","Arial","DejaVu Sans"])
	bold.font_names=body.font_names
	bold.font_weight=700
	mono.font_names=PackedStringArray(["Courier New","Consolas","DejaVu Sans Mono"])
	mono.font_weight=700

func box(r:Rect2,col:Color,radius:int=5,border:Color=Color.TRANSPARENT,width:int=1) -> void:
	var style:=StyleBoxFlat.new()
	style.bg_color=col
	style.set_corner_radius_all(radius)
	if border.a>0.0:
		style.border_color=border
		style.set_border_width_all(width)
	draw_style_box(style,r)

func words(s:String,x:float,y:float,n:int=20,color:Color=CREAM,font:Font=null,w:float=-1,align:int=0) -> void:
	if font==null: font=body
	if cfg["Alto contraste"] and color==INK: color=Color.BLACK
	if w>0:
		while n>12 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w: n-=1
	draw_string(font,Vector2(x,y+font.get_ascent(n)),s,align,w,n,color)

func para(s:String,x:float,y:float,w:float,n:int=21,color:Color=INK,font:Font=null) -> float:
	if not font: font=body
	if cfg["Texto maior"]: n+=3
	var line:=""
	for token in s.split(" "):
		var attempt:=line+" "+token if line else token
		if font.get_string_size(attempt,0,-1,n).x>w and line:
			words(line,x,y,n,color,font)
			y+=n+8
			line=token
		else: line=attempt
	words(line,x,y,n,color,font)
	return y+n+8

func button(label:String,key:String,r:Rect2,style:int=0) -> void:
	var chosen:=buttons.size()==selected if mode!="world" else (key=="interact" or r.has_point(get_local_mouse_position()))
	buttons.append([r,key])
	var col:=INK if style!=1 else Color("eddcb7")
	var fg:=CREAM if style!=1 else INK
	if chosen:
		col=GOLD if style!=1 else RUST
		fg=INK if style!=1 else CREAM
	box(r,col,5,Color("e6cb9252") if style!=1 else Color("b496695e"))
	if chosen:
		var a:=r.position+Vector2(14,r.size.y*.5)
		draw_colored_polygon(PackedVector2Array([a+Vector2(0,-5),a+Vector2(6,0),a+Vector2(0,5)]),fg)
	var n:=21 if cfg["Texto maior"] else 19
	words(label,r.position.x+24,r.position.y+(r.size.y-bold.get_height(n))*.5,n,fg,bold,r.size.x-45,1)

func card(title:String,sub:String="") -> void:
	draw_rect(FULL,FADE)
	box(Rect2(190,60,910,618),Color("131b1bb0"),10)
	box(Rect2(183,48,910,618),PAPER,9)
	box(Rect2(194,59,888,596),Color.TRANSPARENT,4,Color("cbb791"))
	words(title,228,83,37,INK,serif,710)
	words(sub,229,137,18,RUST,mono,810)
	draw_line(Vector2(228,171),Vector2(1052,171),Color("ceb48e"),1.4)
	draw_texture_rect(SEAL,Rect2(975,86,56,56),false)

func prop(index:int,r:Rect2) -> void:
	var size:=OBJECTS.get_size()/Vector2(4,2)
	draw_texture_rect_region(OBJECTS,r,Rect2(Vector2(index%4,index/4)*size,size))

func backdrop() -> void:
	draw_texture_rect(COVER,FULL,false)
	draw_rect(Rect2(0,0,1280,720),Color("06181924"))
	if not cfg["Movimento reduzido"]:
		for i in 45:
			draw_circle(Vector2(fposmod(593+i*67+elapsed*3,1280),fposmod(800+i*91-elapsed*5,720)),1.5,Color(1,.85,.55,.19+.14*sin(i+elapsed)))

func change(next:String) -> void:
	mode=next
	selected=0
	t=0.
	buttons.clear()
	world.active=next=="world"
	world.visible=next not in ["title","create","ending","credits"] and not (next in ["settings","keys"] and previous=="title")
	queue_redraw()

func notify(s:String) -> void:
	toast=s
	toast_time=3.2

func title(has_save:bool,manual:bool) -> void:
	backdrop()
	draw_texture_rect(SEAL,Rect2(88,80,48,48),false)
	words("SÃO BENTO DO PROTOCOLO",151,93,18,GOLD,mono)
	words("Em",86,140,66,CREAM,serif)
	words("Tramitação",81,204,83,CREAM,serif)
	draw_line(Vector2(90,325),Vector2(506,325),Color("eaba76a6"),1.2)
	var y:=366
	if has_save:
		button("Continuar","continue",Rect2(91,y,303,50))
		y+=58
	button("Novo expediente","new",Rect2(91,y,303,50))
	y+=58
	if manual:
		button("Carregar registro","manual",Rect2(91,y,303,50))
		y+=58
	button("Preferências","settings",Rect2(91,y,303,50))
	button("Sair","quit",Rect2(91,y+58,303,50))
	words("PREFEITURA MUNICIPAL     /     0001",91,665,15,MUTED,mono)

func create_screen() -> void:
	backdrop()
	card("Ficha de admissão","DEPARTAMENTO DE PESSOAL     /     PRIMEIRA VIA")
	box(Rect2(233,196,281,375),Color("decba7"),4)
	box(Rect2(246,208,255,344),Color("b6c5ad"),2)
	draw_texture_rect_region(world.tint_cast,Rect2(275,219,196,331),World.frame(0))
	words("ALEX   /   PROTOCOLO",237,584,19,INK,mono,276,1)
	for i in 4:
		var label:String=["Cabelo","Pele","Tratamento","Sonho deixado de lado"][i]
		var value:String=[["Castanho","Escuro","Acobreado"][d.look],["Claro","Médio","Escuro"][d.skin],Session.FORMS[d.form],Session.DREAMS[d.dream]][i]
		words(label,559,187+88*i,17,GREEN,bold)
		button(value+"     ›",["look","skin","form","dream"][i],Rect2(557,213+88*i,475,49),1)
	button("Voltar","back",Rect2(555,566,150,52),1)
	button("Assinar a posse","begin",Rect2(722,566,310,52))

func desk(doc:Dictionary,result:String,verdict:int,final:bool=false) -> void:
	draw_texture_rect(DESK,FULL,false)
	draw_rect(FULL,Color("27130830"))
	box(Rect2(190,62,532,590),Color("21131186"),4)
	box(Rect2(173,51,540,590),Color("d7bb88"),4)
	var b:=0. if cfg["Movimento reduzido"] else 20.*exp(-15*t)
	draw_set_transform(Vector2(0,b))
	box(Rect2(185,43,526,589),PAPER,3)
	box(Rect2(200,59,495,556),Color.TRANSPARENT,0,Color("c7ae86"))
	words("SÃO BENTO DO PROTOCOLO",222,78,18,GREEN,mono)
	words("Nº "+str(doc.id).pad_zeros(4),559,77,20,RUST,mono)
	draw_line(Vector2(220,118),Vector2(670,118),INK,1.5)
	words(doc.title,222,145,31,INK,serif,447)
	words("REQUERENTE",223,213,16,GREEN,mono)
	words(doc.person,222,236,23,INK,bold,450)
	para(doc.body,222,295,442,21)
	draw_line(Vector2(220,473),Vector2(670,473),Color("bda47b"))
	words("VIA",225,490,15,GREEN,mono)
	words("DATA",362,490,15,GREEN,mono)
	words("ASSINATURA",501,490,15,GREEN,mono)
	words("Cópia" if doc.rule==2 else "Original",225,517,19,INK,bold)
	words("Amanhã" if doc.rule==3 else ("Após a cheia" if final else "Hoje"),361,517,18,INK,bold)
	words("Ausente" if doc.rule==1 else "Presente",501,517,19,INK,bold)
	words("AUTUAÇÃO     /     MESA  01",224,574,15,RUST,mono)
	draw_set_transform(Vector2.ZERO)
	box(Rect2(753,98,349,228),Color("fae2a2"),4)
	box(Rect2(884,89,95,20),Color("eadfbdad"),1)
	words("DESPACHO FINAL" if final else "CIRCULAR   /   03",777,123,19,RUST,mono)
	if final:
		para("Esta decisão encerra a tramitação. Seu registro anterior permanecerá disponível.",777,169,302,19)
	else:
		para("1. Sem assinatura, devolva. 2. Cópias também voltam. 3. Data futura, indefira. Demais pedidos, defira.",776,165,304,19)
	if result!="":
		var scale_stamp:=1.0 if cfg["Movimento reduzido"] else 1.+exp(-18*t)*.7
		draw_set_transform(Vector2(513,442),-.115,Vector2.ONE*scale_stamp)
		box(Rect2(-114,-27,228,54),Color("f9ebc9ba"),3,RUST,3)
		words(Docs.MARKS[verdict],-108,-21,35,RUST,mono,216,1)
		draw_set_transform(Vector2.ZERO)
		box(Rect2(752,346,350,132),DARK)
		para(result,774,361,309,18,CREAM)
		button("Encaminhar","forward",Rect2(754,500,347,54))
	else:
		var names:Array=["Deferir","Indeferir","Arquivar","Devolver para correção"] if final else ["Deferir","Devolver","Indeferir","Automático   ·   −2 lucidez" if "Espada-de-são-jorge" in d.items else "Automático   ·   −3 lucidez"]
		for i in names.size():
			if final and i==3 and not session.secret():
				words("4ª via indisponível",760,528,19,CREAM,bold)
			else: button(names[i],"end"+str(i) if final else "stamp"+str(i),Rect2(754,347+56*i,347,48))
		button("Guardar pasta","back",Rect2(754,579,347,45),1)

func portrait(person:String) -> void:
	if Story.PEOPLE.has(person):
		var index:int=Story.PEOPLE[person]
		var f:=World.frame(index)
		f.size.y=236
		draw_texture_rect_region(world.tint_cast if index==0 else World.CAST,Rect2(143,479,183,177),f)
	else:
		prop(6,Rect2(172,501,125,125))

func speech(line:Array,shown:int) -> void:
	draw_rect(FULL,Color("071c2035"))
	box(Rect2(112,467,1056,217),Color("061a1d9f"),10)
	box(Rect2(112,459,1056,217),PAPER,10)
	box(Rect2(123,470,1034,195),Color.TRANSPARENT,6,Color("c7b189"))
	portrait(line[0])
	words(line[0],352,480,26,RUST,serif)
	para(line[1].left(shown),352,522,755,21)
	words("A   Avançar   ›" if gamepad else "Avançar    ›",957,626,17,GREEN,bold,156,2)
	buttons.append([FULL,"speak"])
