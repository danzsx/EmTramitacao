extends SceneTree

var g
func _initialize() -> void:
	await process_frame
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.cfg["Texto imediato"]=true
	g.cfg["Som"]=0
	await capture("capa")
	g.dispatch("create")
	await capture("ficha")
	g.dispatch("begin")
	g.play()
	await capture("protocolo")
	g.talk(g.goal[3])
	await capture("fala")
	g.d.step=2
	g.open_doc()
	await capture("mesa")
	g.dispatch("stamp0")
	await capture("selo")
	g.d.step=4
	g.travel(1)
	await capture("copa")
	g.change("map")
	await capture("mapa")
	g.d.lucid=85
	g.d.step=9
	g.travel(2)
	g.try_goal()
	await capture("arquivo")
	g.world.combat=null
	g.d.day=11
	g.d.step=0
	g.travel(7)
	await capture("praca")
	g.change("map")
	await capture("mapainteiro")
	g.cfg["Texto maior"]=true
	g.d.day=7
	g.d.step=2
	g.travel(2)
	g.try_goal()
	await capture("fichas")
	g.change("choice")
	await capture("escolha")
	g.d.day=12
	g.d.step=3
	g.change("final")
	await capture("despacho")
	g.change("ending")
	await capture("epilogo")
	g.change("settings")
	await capture("opcoes")
	g.d.day=4
	g.d.step=0
	g.travel(6)
	g.change("practice")
	await capture("estudo")
	for id in range(5):
		g.dispatch("game"+str(id))
		await capture("jogo"+str(id))
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()

func capture(name:String) -> void:
	await create_timer(.55).timeout
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var err:=image.save_png(ProjectSettings.globalize_path("res://../build/"+name+".png"))
	print(name,"  ",err)
