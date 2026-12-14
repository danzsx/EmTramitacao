extends SceneTree

func _initialize() -> void:
	var f:=FileAccess.open("res://../build/Godot-LICENSES.txt",FileAccess.WRITE)
	f.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		f.store_line(component.name)
		for part in component.parts:
			f.store_line("\n".join(part.copyright))
			f.store_line(part.license)
	var licenses:=Engine.get_license_info()
	for key in licenses:
		f.store_line(key)
		f.store_line(licenses[key])
	f.close()
	quit()
