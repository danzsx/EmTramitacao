extends Node2D

const Story=preload("res://narrative/story.gd")
const SCALE=4.0/3.0
const PHOTOS=[preload("res://assets/protocolo.jpeg"),preload("res://assets/copa.jpeg"),preload("res://assets/inside.png"),preload("res://assets/town.png"),preload("res://assets/extra.png")]
const CAST=preload("res://assets/cast.png")
const WALK=preload("res://assets/walk.png")
const FLOOR=[
{"Vera":Vector2(777,473),"Mesa":Vector2(468,477),"Marli":Vector2(515,334),"Jurandir":Vector2(213,510),"Arquivo":Vector2(167,349),"Calendário":Vector2(273,286),"Água":Vector2(786,304)},
{"Cida":Vector2(381,397),"Téo":Vector2(674,484),"Bancada":Vector2(611,331),"Café":Vector2(452,330),"Horta":Vector2(787,478),"Rádio":Vector2(237,344)},
{"Estante":Vector2(479,342),"Folha":Vector2(725,483),"Sucata":Vector2(205,412)},
{"Téo":Vector2(614,435),"Bancada":Vector2(491,351),"Servidor":Vector2(206,382)},
{"Fichário":Vector2(246,371),"Vera":Vector2(670,458),"Retratos":Vector2(452,356)},
{"Pauta":Vector2(478,369),"Vera":Vector2(681,474),"Relógio":Vector2(210,412)},
{"Janela":Vector2(241,391),"Cama":Vector2(165,478),"Sonho":Vector2(428,350),"Horta":Vector2(108,522),"Celular":Vector2(650,368)},
{"Banco":Vector2(157,369),"Jurandir":Vector2(273,445),"Competir":Vector2(722,421),"Fonte":Vector2(538,321)},
{"Marli":Vector2(631,448),"Pão":Vector2(407,376),"Café":Vector2(215,374)},
{"Margem":Vector2(439,404),"Cida":Vector2(643,476),"Barco":Vector2(232,411)},
{"Caixa":Vector2(422,386),"Comprar":Vector2(681,377)},
{"Guichê":Vector2(460,380),"Balança":Vector2(735,393)},
{"Portas":Vector2(671,362),"Croqui":Vector2(234,366),"Sucata":Vector2(436,398)},
{"Osvaldo":Vector2(567,415),"Dominó":Vector2(272,371),"Competir":Vector2(761,469)}]
const BLOCKS=[
[Rect2(294,287,75,180),Rect2(319,412,400,65),Rect2(607,602,195,48),Rect2(119,280,90,55),Rect2(768,252,64,46)],
[Rect2(151,434,190,122),Rect2(194,557,72,40),Rect2(187,280,547,40),Rect2(813,361,69,115),Rect2(82,281,52,105)]]
const CUTS=[
[[Rect2(297,230,70,218),449],[Rect2(312,353,407,116),470],[Rect2(608,547,193,94),638]],
[[Rect2(163,405,148,154),553],[Rect2(187,495,80,101),594]]]
const TOPS=[274,278,345,351,355,369,352,351,377,400,377,374,353,382]
var session
var target:String
var clock:=0.0
var velocity:=Vector2.ZERO
var face:=0
var left:=false
var stride:=0.0
var cam:=150.0
var focus:=""
var points:Dictionary
var pos:=Vector2.ZERO
var tint_cast:Texture2D=CAST
var tint_walk:Texture2D=WALK
var perception:=0.45
var fx:ColorRect
var clock_scene:=0.0
var combat
var active:=false
var zone:=0
var day:=1
var extra_npc:=""
var old_style:=-1

func setup(s) -> void:
	session=s
	fx=ColorRect.new()
	fx.size=Vector2(1280,720)
	fx.material=ShaderMaterial.new()
	fx.material.shader=preload("res://shaders/perception.gdshader")
	fx.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(fx)

func refresh_style() -> void:
	var look:int=session.data.look
	var skin:int=session.data.skin
	if old_style==look*3+skin: return
	old_style=look*3+skin
	tint_cast=palette(CAST,look,skin,416)
	tint_walk=palette(WALK,look,skin,1024)

func palette(tex:Texture2D,look:int,skin:int,rows:int) -> Texture2D:
	if not look and not skin: return tex
	var im:=tex.get_image()
	if im.is_compressed(): im.decompress()
	var dyes:=[Color.WHITE,Color(.42,.57,.69),Color(1.46,1.19,.86)]
	var tones:=[Color.WHITE,Color(.76,.62,.55),Color(.49,.38,.35)]
	for y in rows:
		for x in im.get_width():
			var c:=im.get_pixel(x,y)
			if c.a<.12: continue
			if c.r>c.b*1.17 and c.r>c.g*1.08:
				if c.r>.76 and c.g>.39: c*=tones[skin]
				elif (y%341 if rows==1024 else y)<133: c*=dyes[look]
				im.set_pixel(x,y,c)
	return ImageTexture.create_from_image(im)

func enter(room:int,p:Vector2=Vector2(504,589)) -> void:
	zone=room
	day=session.data.day
	session.data.room=room
	pos=p
	velocity=Vector2.ZERO
	face=0
	left=false
	cam=camera_target()
	refresh()
	save_position()

func refresh() -> void:
	points=FLOOR[zone].duplicate()
	if zone==0 and day==1 and session.data.step<8: points.erase("Arquivo")
	if zone==7 and day>2: points.erase("Jurandir")
	if zone==1 and day>=2: points.erase("Téo")
	if zone==4 and day!=7: points.erase("Vera")
	if zone==9 and day!=10: points.erase("Cida")
	if zone==1 and day==10 and target=="Margem": points.erase("Cida")
	if zone==0 and day==1 and session.data.step>=11:
		points["Cida"]=Vector2(334,594)
		points["Téo"]=Vector2(699,555)
	for k in points.keys():
		if hidden(k): points.erase(k)
	pick()
	queue_redraw()

func hidden(k:String) -> bool:
	if k=="Folha" and session.flag(session.daily("folha")): return true
	if k=="Sucata" and session.flag(session.daily("sucata")): return true
	return k in ["Arquivo","Folha"] and session.data.lucid<50

func save_position() -> void:
	session.data.x=roundi(pos.x)
	session.data.y=roundi(pos.y)

func valid(p:Vector2) -> bool:
	if p.x<96 or p.x>848 or p.y<TOPS[zone] or p.y>641: return false
	if zone<2:
		for r in BLOCKS[zone]:
			if r.grow(6).has_point(p): return false
	if zone==7 and p.x<191 and p.y<366: return false
	if zone==6 and p.x<262 and p.y<360: return false
	return true

func pick() -> void:
	focus=""
	var nearest:=100.0
	for k in points:
		var dist:=pos.distance_to(points[k])
		if dist<nearest:
			nearest=dist
			focus=k

func camera_target() -> float:
	return 176. if session.settings["Movimento reduzido"] else clampf((pos.y-435)*SCALE,15,233)

func move(dir:Vector2,delta:float,running:bool) -> void:
	velocity=velocity.move_toward(dir*(271 if running else 174),delta*1700)
	var old:=pos
	var v:=velocity*minf(delta,.04)
	if valid(pos+Vector2(v.x,0)): pos.x+=v.x
	if valid(pos+Vector2(0,v.y)): pos.y+=v.y
	if dir.length()>.1:
		face=1 if absf(dir.x)>.4 else (2 if dir.y<0 else 0)
		left=dir.x<0 and face==1
	stride+=pos.distance_to(old)*.052
	if old.is_equal_approx(pos): velocity=Vector2.ZERO
	save_position()
	pick()
	var desired:=camera_target()
	cam=lerpf(cam,desired,1.0-exp(-delta*6))

func tick(delta:float) -> void:
	clock+=delta
	perception=lerpf(perception,session.data.lucid/100.0,1-exp(-delta*2.8))
	fx.material.set_shader_parameter("perception",perception)
	fx.material.set_shader_parameter("dusk",.68 if zone==6 and session.data.step>0 else (.36 if day>=8 and day<=10 else .0))
	queue_redraw()

func screen(p:Vector2) -> Vector2:
	return p*SCALE-Vector2(0,cam)

func source_rect() -> Rect2:
	if zone<=1: return Rect2(Vector2.ZERO,PHOTOS[zone].get_size())
	var i:int=(zone-2)%4
	return Rect2(2+(i%2)*724,2+floori(i/2.0)*543,720,539)

func background() -> Texture2D:
	return PHOTOS[zone] if zone<2 else PHOTOS[2+floori((zone-2)/4.0)]

static func frame(i:int) -> Rect2:
	var x:int=[235,612,1015,241,619,1018,227,628,1017][i]
	return Rect2(x-122,floori(i/3.0)*418,244,418)

func actor(i:int,p:Vector2) -> void:
	var moving:=i==0 and velocity.length()>10
	var h:float=[138,138,138,130,148,141,138,138,133][i]
	var bob:=sin(clock*2.6+i)*1.35
	var rec:=frame(i)
	var tex:Texture2D=CAST
	var flip:=false
	if i==0:
		flip=left
		tex=tint_cast
		rec=frame(face)
		if moving or face==1:
			tex=tint_walk
			var f:=floori(stride)%4 if moving else 1
			rec=Rect2([223,579,936,1304][f]-105,[0,341,682][face],210,341)
			bob=sin(stride*PI)*2
	elif clock_scene>1.5 and i!=3 and i!=4:
		p.y-=minf(10,(clock_scene-1.5)*80)
		if not session.settings["Movimento reduzido"] and clock_scene>2.1:
			p=p.lerp(Vector2(480,786),smoothstep(2.1,4.55,clock_scene))
	if session.settings["Movimento reduzido"]: bob=0
	shadow(p,30)
	var w:=h*rec.size.x/rec.size.y
	draw_set_transform(screen(p),0,Vector2(-SCALE if flip else SCALE,SCALE))
	draw_texture_rect_region(tex,Rect2(-w*.5,-h-bob+4,w,h+bob),rec)
	draw_set_transform(Vector2(0,-cam),0,Vector2.ONE*SCALE)

func shadow(p:Vector2,r:float) -> void:
	for j in 6:
		draw_line(p+Vector2(-r+j*2,j-3),p+Vector2(r-j*2,j-3),Color(0.11,.07,.06,.10),4,true)

func _draw() -> void:
	if not session: return
	draw_set_transform(Vector2(0,-cam),0,Vector2.ONE*SCALE)
	var bg:=background()
	draw_texture_rect_region(bg,Rect2(0,0,960,720),source_rect())
	if zone==7 and session.flag("podado"):
		draw_texture_rect_region(bg,Rect2(0,0,145,720),Rect2(1320,2,115,539))
	if zone==0 and session.data.lucid>=50 and (day>1 or session.data.step>=8):
		draw_rect(Rect2(127,152,76,176),Color(.03,.12,.13,.89))
		draw_line(Vector2(164,152),Vector2(164,326),Color("ffda8c"),2)
	if zone==0:
		var sheet=preload("res://assets/objects.png")
		draw_texture_rect_region(sheet,Rect2(417,318,55,54),Rect2(sheet.get_size()*.5*Vector2(.5,1),sheet.get_size()/Vector2(4,2)),Color.WHITE if session.data.lucid>=50 else Color("b28c61"))
	var sprites:Array=[[pos.y,0,pos]]
	for k in points:
		if Story.PEOPLE.has(k): sprites.append([points[k].y,Story.PEOPLE[k],points[k]])
	if zone<2:
		for cut in CUTS[zone]: sprites.append([cut[1],-1,cut[0]])
	sprites.sort_custom(func(a,b):return a[0]<b[0])
	for a in sprites:
		if a[1]>=0: actor(a[1],a[2])
		else:
			var rect:Rect2=a[2]
			draw_texture_rect_region(bg,rect,Rect2(rect.position*bg.get_size()/Vector2(960,720),rect.size*bg.get_size()/Vector2(960,720)))
	if combat: combat.paint(self)
	if not session.settings["Movimento reduzido"]:
		for i in 40:
			var motepos:=Vector2(fposmod(i*71.3+clock*4.2,960),fposmod(i*127-clock*(3+i%4),720))
			draw_circle(motepos,1.25,Color(1,.94,.65,.26+.18*sin(i+clock)),true,-1,true)
	if active and not combat:
		for k in points:
			var p:Vector2=points[k]-Vector2(0,149 if Story.PEOPLE.has(k) else 42)
			p.y=maxf(p.y,(cam+103)/SCALE)
			var big:bool=k==target
			var size:=8 if big else 4
			if big or focus==k:
				draw_circle(p,size+6,Color("142f31"),true,-1,true)
				draw_arc(p,size+6,0,TAU,32,Color("ffdfa1"),1.3,true)
			draw_colored_polygon(PackedVector2Array([p+Vector2.UP*size,p+Vector2.RIGHT*size,p+Vector2.DOWN*size,p+Vector2.LEFT*size]),Color("ffc45d") if big else Color("fff4cc"))
