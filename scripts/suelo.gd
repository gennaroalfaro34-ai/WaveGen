extends StaticBody2D

var jugador = null

func _process(_delta):
	if jugador == null:
		jugador = get_tree().current_scene.find_child("Player", true, false)
	
	if jugador:
		global_position.x = jugador.global_position.x
