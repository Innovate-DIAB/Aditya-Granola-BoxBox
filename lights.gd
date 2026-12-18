extends Node2D

var lit = true:
	set(value):
		lit = value
		queue_redraw()

func _draw():
	var color = Color.RED if lit else Color(0.25, 0.25, 0.28)
	for i in 5:
		var center = Vector2(300 + i * 50, 215)
		draw_circle(center, 16, Color(0.05, 0.05, 0.06))
		draw_circle(center, 13, color)
