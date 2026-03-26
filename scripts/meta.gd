extends Area2D

func _on_body_entered(body):
	if body.has_method("celebrar_victoria"):
		body.celebrar_victoria()
		queue_free()
