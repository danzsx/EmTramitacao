extends RefCounted

const ART=preload("res://assets/objects.png")
const NAMES=["Traças de arquivo","Formulários vivos","Grampeador selvagem","Fila","A Reunião"]
var kind:int
var foes:Array=[]
var hp:=5
var invul:=0.
var cooldown:=0.
var age:=0.
var hit:=0.
var dash:=0.
var delay:=6.
var closed:=0
var radius:=108.
var assist:=false
var gear:Array
var status:=""
var origin:=Vector2.ZERO

func start(k:int,items:Array,easy:bool) -> void:
	kind=k
	gear=items
	assist=easy
	radius=205. if "Estilingue administrativo" in gear else 113.
	if easy: radius+=45
	for i in (3 if k in [0,4] else 1):
		spawn(Vector2(213+257*i,410+i%2*128))

func spawn(at:Vector2,small:bool=false) -> void:
	foes.append({"p":at,"life":1 if small else [1,2,4,4,1][kind],"timer":0.,"tiny":small,"goal":at})

func dodge() -> void:
	if dash<=-.53:
		dash=.16
		invul=.37

func strike(p:Vector2) -> bool:
	if cooldown>0: return false
	cooldown=.33
	hit=.19
	origin=p
	for f in foes.duplicate():
		if f.p.distance_to(p)>radius: continue
		f.life-=2 if "Carimbo de chumbo" in gear else 1
		if f.life<=0:
			foes.erase(f)
			closed+=1
			if kind==1 and not f.tiny:
				for i in 3: spawn(f.p+Vector2.from_angle(i*TAU/3)*46,true)
	return true

func update(p:Vector2,dt:float) -> String:
	age+=dt
	invul-=dt
	cooldown-=dt
	hit-=dt
	dash-=dt
	delay-=dt
	if foes.is_empty(): return "done"
	if delay<0 and kind>=3:
		delay=7.
		if foes.size()<6: spawn(Vector2(randf_range(150,800),randf_range(395,592)),true)
	if kind==4: return ""
	for f in foes:
		f.timer+=dt
		var speed:float=[81,54,21,42][kind]
		if kind==2:
			if f.timer<1.35: f.goal=p
			elif f.timer>2.0: f.p=f.p.move_toward(f.goal,dt*555)
			if f.timer>2.69: f.timer=0
		if kind!=2: f.p=f.p.move_toward(p,speed*dt*(.55 if assist else 1.))
		if f.p.distance_to(p)<39 and invul<=0:
			invul=1.18
			if not assist: hp-=1
			f.p=(f.p+Vector2.from_angle(age)*78).clamp(Vector2(110,380),Vector2(835,614))
	return "lost" if hp<=0 else ""

func paint(canvas:Node2D) -> void:
	if hit>0:
		canvas.draw_arc(origin,radius*(1-hit*2),0,TAU,52,Color(1,.87,.53,hit*5),5,true)
	if invul>0:
		canvas.draw_arc(canvas.pos,37,0,TAU,36,Color("f2bf7a"),3,true)
	var size:=ART.get_size()/Vector2(4,2)
	for f in foes:
		var at:Vector2=f.p
		if kind==2 and f.timer>1.35: canvas.draw_arc(f.goal,38,0,TAU,32,Color("fa6c41"),4,true)
		var s:=63. if f.tiny else 85.
		canvas.draw_texture_rect_region(ART,Rect2(at-Vector2(s/2,s+4*sin(f.timer*5)),Vector2(s,s)),Rect2(Vector2(kind%4,kind/4)*size,size))
