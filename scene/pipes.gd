extends Area2D

signal score_point
signal hit_player

func _on_body_entered(body: Node2D) -> void:
	if body is Bird:
		body.die()

func _on_score_area_body_entered(body: Node2D) -> void:
	if body is Bird:
		score_point.emit()
