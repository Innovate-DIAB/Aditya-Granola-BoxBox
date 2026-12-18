extends StaticBody2D

signal broken(pos)

# tyre colours: soft, medium, hard
const COLORS = {
	1: Color.RED,
	2: Color.YELLOW,
	3: Color.WHITE,
}

var hits = 1

func set_hits(count):
	hits = count
	$ColorRect.color = COLORS[hits]

func hit():
	# two balls can reach the same brick in one frame
	if hits == 0:
		return
	hits -= 1
	if hits == 0:
		broken.emit(global_position)
		queue_free()
	else:
		$ColorRect.color = COLORS[hits]
