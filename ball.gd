extends CharacterBody2D

var speed = 350.0
var moving = false

func _ready():
	add_to_group("balls")

# a tyre seen from the front: white sidewall, dark centre
func _draw():
	draw_circle(Vector2.ZERO, 6, Color.WHITE)
	draw_circle(Vector2.ZERO, 3, Color(0.1, 0.1, 0.12))

func launch():
	moving = true
	velocity = Vector2(randf_range(-0.5, 0.5), -1).normalized() * speed

func _physics_process(delta):
	if not moving:
		return
	velocity = velocity.normalized() * speed
	var hit = move_and_collide(velocity * delta)
	if hit == null:
		return
	var other = hit.get_collider()
	if other.name == "Paddle":
		# where the ball lands on the paddle sets the bounce angle
		var offset = clamp((global_position.x - other.global_position.x) / other.half, -1.0, 1.0)
		velocity = Vector2(offset, -1).normalized() * speed
	else:
		velocity = velocity.bounce(hit.get_normal())
	if other.has_method("hit"):
		other.hit()
