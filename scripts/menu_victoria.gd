extends CanvasLayer

func _ready():
	$".".hide()

func aparecer():
	$".".show()

func _on_boton_reintentar_pressed():
	get_tree().reload_current_scene()

func _on_boton_menu_pressed():
	get_tree().change_scene_to_file("res://escenas/MenuPrincipal.tscn")
