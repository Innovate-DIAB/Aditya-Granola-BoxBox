extends Node2D

func _draw():
	draw_rect(Rect2(0, 0, 800, 600), Color(0.1, 0.1, 0.12))
	for i in 30:
		var kerb = Color.RED if i % 2 == 0 else Color.WHITE
		draw_rect(Rect2(0, i * 20, 8, 20), kerb)
		draw_rect(Rect2(792, i * 20, 8, 20), kerb)
	for i in 15:
		draw_rect(Rect2(398, 20 + i * 40, 4, 20), Color(1, 1, 1, 0.08))
