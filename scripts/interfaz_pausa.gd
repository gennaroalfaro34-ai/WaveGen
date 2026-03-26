extends CanvasLayer

func _input(event):
	if event.is_action_pressed("ui_cancel"): 
		alternar_pausa()

func alternar_pausa():
	var nuevo_estado = !get_tree().paused
	get_tree().paused = nuevo_estado
	$MenuPausa.visible = nuevo_estado

func _on_continuar_pressed():
	alternar_pausa()

func _on_reiniciar_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_salir_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenas/lobby.tscn")
