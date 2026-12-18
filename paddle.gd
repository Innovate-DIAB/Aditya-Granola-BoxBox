extends CharacterBody2D

const SPEED = 500.0
const ROW_Y = 560.0
const BODY_RED = Color(0.88, 0.02, 0.0)

var half = 50.0

func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

func _physics_process(_delta):
	var dir = Input.get_axis("ui_left", "ui_right")
	velocity.x = dir * SPEED
	move_and_slide()
	position = Vector2(clamp(position.x, half, 800 - half), ROW_Y)

# front wing: main plane, upper flap, two endplates and the nose
func _draw():
	draw_rect(Rect2(-half, 0, half * 2, 8), BODY_RED)
	draw_rect(Rect2(-half + 6, -4, half * 2 - 12, 4), BODY_RED.darkened(0.35))
	draw_rect(Rect2(-half, -8, 5, 16), Color.WHITE)
	draw_rect(Rect2(half - 5, -8, 5, 16), Color.WHITE)
	draw_rect(Rect2(-8, -8, 16, 10), BODY_RED)

func set_width(width):
	half = width / 2.0
	$CollisionShape2D.shape.size.x = width
	queue_redraw()
