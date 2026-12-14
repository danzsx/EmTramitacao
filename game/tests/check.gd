extends SceneTree

var g
var failed:=0
var checked:=0

func check(value:bool,why:String) -> void:
	checked+=1
	if not value:
		failed+=1
		push_error(why)

func _initialize() -> void:
	create_timer(40).timeout.connect(func(): push_error("Timeout in campaign tests"); quit(2))
	await process_frame
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.session.folder="user://test_"
	g.cfg["Texto imediato"]=true
	g.cfg.Som=0
	g.dispatch("create")
	g.dispatch("begin")
	check(g.docs.cases.size()==45,"Document count")
	check(sweep(),"Campaign sweep")
	check(g.d.docs.size()==45,"Missing documents")
	check(g.mode=="final","Did not reach 0001")
	check(g.session.secret(),"Missing secret ending "+str(g.d.friends))
	for index in 4:
		g.dispatch("end"+str(index))
		g.dispatch("finish")
		check(g.choice_end==index and g.mode=="ending","Ending "+str(index))
		g.change("final")
	g.dispatch("create")
	g.dispatch("begin")
	check(sweep(2),"Alternate route sweep")
	for event in g.Choices.MOMENTS.values():
		check(g.session.flag(event[2][1]),"Option skipped "+event[2][1])
		check(not g.session.flag(event[1][1]),"Option leak "+event[1][1])
	check(g.session.secret(),"Alternate route secret")
	g.d.practice=0
	check(not g.session.secret(),"Secret unlocked without dream")
	g.d.day=2
	g.d.step=0
	g.d.docs.clear()
	check(g.session.stamp("201",0,false,true) and g.session.flag("podado"),"Tree effect")
	var funds=g.d.money
	check(not g.session.stamp("201",1,false,false) and g.d.money==funds,"Duplicate stamp")
	g.session.reset()
	check(g.session.stamp("201",1,false,true) and g.session.flag("ipe"),"Save tree")
	check(g.session.save("backup"),"Write save")
	g.d.money+=1
	check(g.session.save("backup"),"Overwrite save")
	var f:=FileAccess.open("user://test_backup.json",FileAccess.WRITE)
	f.store_string("{")
	f.close()
	var s=g.session.read_slot("backup")
	check(s.get("money")==g.d.money-1,"Recover backup")
	check(g.session.craft("Lanterna de scanner") and not g.session.craft("Lanterna de scanner"),"Duplicate inventory")
	for i in 3:
		g.d.dream=i
		g.d.practice=0
		g.session.data.flags={}
		g.travel(6)
		g.world.focus="Sonho"
		g.interact()
		for stage in 3:
			check(g.mode=="practice","Practice "+str(i))
			for tone in g.Dreams.SOLUTIONS[i][stage]: g.dispatch("note"+tone)
			check(g.mode=="talk" and g.d.practice==stage+1,"Dream "+str(i))
			while g.mode=="talk": g.speak()
			if stage<2:
				g.d.day+=1
				g.world.focus="Sonho"
				g.interact()
	for id in 5:
		g.dispatch("game"+str(id))
		var gold=g.d.money
		for j in 5:
			var contest=g.contest
			match id:
				0:
					contest.time=1.6
					g.dispatch("tap")
				1:
					contest.choose((contest.target+1)%3)
					g._process(1.75)
				3:
					contest.time=.92+contest.seed_value*.014
					g.dispatch("tap")
				_: g.dispatch("pick"+str(contest.target))
			g._process(.5)
		check(g.mode=="world" and g.d.money==gold+5,"Contest "+str(id))
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	print("CHECKS ",checked,"    FAILED ",failed)
	quit(1 if failed else 0)

func accessible(k:String) -> bool:
	var world=g.world
	var seen:Dictionary={}
	var todo:Array=[Vector2(480,565)]
	while todo:
		var v:Vector2=todo.pop_back()
		if seen.has(v) or not world.valid(v): continue
		seen[v]=true
		if v.distance_to(world.points[k])<97:
			world.pos=v
			world.pick()
			if world.focus==k: return true
		for a in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			todo.append(v+a*15)
	return false

func sweep(route:int=1) -> bool:
	var i:=0
	while i<600:
		i+=1
		var key:String=str(g.d.day)+"."+str(g.d.step)
		match g.mode:
			"chapter": g.dispatch("start")
			"choice": g.dispatch("reply"+str(route))
			"practice":
				for tone in g.Dreams.SOLUTIONS[g.d.dream][g.dream_stage]: g.dispatch("note"+tone)
			"talk": g.speak()
			"clock":
				g.t=5.
				g._process(.01)
			"craft": g.dispatch("makeCarimbo de chumbo")
			"doors": g.dispatch("door")
			"desk":
				g.dispatch("stamp3" if route==1 else ("stamp1" if g.doc.rule==4 else "stamp"+str(g.docs.ANSWERS[g.doc.rule])))
				g.dispatch("forward")
			"combat":
				var enc=g.world.combat
				if not enc.foes.is_empty():
					g.world.pos=enc.foes[0].p
					enc.strike(g.world.pos)
				g._process(.4)
			"world":
				if g.d.day in [2,3,4] and not g.session.flag(g.session.daily("praticou")):
					g.travel(6)
					g.world.focus="Sonho"
					g.interact()
					continue
				if key=="1.6" and not g.session.flag("extraCida"):
					g.world.focus="Cida"
					g.interact()
					continue
				if key=="1.6" and not g.session.flag("extraTéo"):
					g.world.focus="Téo"
					g.interact()
					continue
				if g.d.lucid<50 and (g.goal[0]==2 or g.goal[1]=="Arquivo" or g.goal[3]=="@fight"):
					g.travel(1)
					g.world.focus="Café"
					g.interact()
					continue
				check(g.Story.UNLOCK[g.goal[0]]<=g.d.day,"Room locked "+key)
				g.travel(g.goal[0])
				if not g.world.points.has(g.goal[1]) or not accessible(g.goal[1]):
					push_error("Unreachable "+key+" "+str(g.goal))
					return false
				var before=g.session.read_slot("auto")
				check(before.get("step")==g.d.step and before.get("day")==g.d.day,"Save "+key)
				g.interact()
			"final": return true
			_:
				push_error("Unexpected "+g.mode)
				return false
	return false
