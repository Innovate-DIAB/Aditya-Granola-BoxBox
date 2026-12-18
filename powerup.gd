extends Area2D

signal collected(kind)

const COLORS = {
	"wide": Color.DEEP_SKY_BLUE,
	"multi": Color.LIME_GREEN,
	"slow": Color.ORANGE,
}
const LETTERS = {"wide": "D", "multi": "x3", "slow": "SC"}
const FALL_SPEED = 130.0

var kind = "wide"

func _ready():
	add_to_group("powerups")
	$ColorRect.color = COLORS[kind]
	$Letter.text = LETTERS[kind]
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.y += FALL_SPEED * delta
	if position.y > 640:
		queue_free()

func _on_body_entered(body):
	if body.name == "Paddle":
		collected.emit(kind)
		queue_free()
