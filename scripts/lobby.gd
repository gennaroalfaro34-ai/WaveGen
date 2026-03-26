extends Control




func _on_niveles_pressed() -> void:
	get_tree().change_scene_to_file("res://scenas/tuto.tscn")


func _on_skines_pressed() -> void:
	pass # Replace with function body.


func _on_ajustes_pressed() -> void:
	pass # Replace with function body.


func _on_salir_pressed() -> void:
	get_tree().quit()
