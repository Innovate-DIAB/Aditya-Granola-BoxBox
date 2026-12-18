extends Node2D

const BrickScene = preload("res://brick.tscn")
const BallScene = preload("res://ball.tscn")
const PowerupScene = preload("res://powerup.tscn")

const NORMAL_SPEED = 350.0
const SLOW_SPEED = 220.0
const PADDLE_WIDTH = 100.0
const WIDE_WIDTH = 160.0
const DROP_CHANCE = 0.15

const POWERUP_NAMES = {
	"wide": "DRS OPEN",
	"multi": "DOUBLE STACK",
	"slow": "SAFETY CAR",
}

# digits are hits to break a brick, dots are gaps
const LEVELS = [
	[
		"1111111111",
		"1111111111",
		"1111111111",
	],
	[
		"2222222222",
		"1111111111",
		"1.1.1.1.1.",
		".1.1.1.1.1",
	],
	[
		"3333333333",
		"2222222222",
		"1111111111",
		"1.1.1.1.1.",
	],
]

var score = 0
var lives = 3
var level = 0
var bricks_left = 0
var ball_speed = NORMAL_SPEED
var serve_ball = null
var game_over = false

func _ready():
	$KillZone.body_entered.connect(_on_kill_zone_body_entered)
	$WideTimer.timeout.connect(_on_wide_timeout)
	$SlowTimer.timeout.connect(_on_slow_timeout)
	$BannerTimer.timeout.connect(_on_banner_timeout)
	start_level()

func _process(_delta):
	if serve_ball:
		serve_ball.position.x = $Paddle.position.x
	if not Input.is_action_just_pressed("ui_accept"):
		return
	if game_over:
		get_tree().reload_current_scene()
	elif serve_ball:
		serve_ball.launch()
		serve_ball = null
		$HUD/Lights.lit = false
		$HUD/MessageLabel.text = ""

func start_level():
	$HUD/LevelLabel.text = "Lap %d/%d" % [level + 1, LEVELS.size()]
	var rows = LEVELS[level]
	for row in rows.size():
		for col in 10:
			var hits = rows[row][col].to_int()
			if hits == 0:
				continue
			var brick = BrickScene.instantiate()
			brick.position = Vector2(58 + col * 76, 80 + row * 30)
			brick.broken.connect(_on_brick_broken)
			$Bricks.add_child(brick)
			brick.set_hits(hits)
			bricks_left += 1
	serve("Lap %d\nPress Enter for lights out" % (level + 1))

func next_level():
	get_tree().call_group("balls", "queue_free")
	get_tree().call_group("powerups", "queue_free")
	serve_ball = null
	level += 1
	if level == LEVELS.size():
		end_game("Chequered flag!")
		return
	start_level()

func spawn_ball(pos):
	var ball = BallScene.instantiate()
	ball.speed = ball_speed
	ball.position = pos
	add_child(ball)
	return ball

func serve(text):
	serve_ball = spawn_ball(Vector2($Paddle.position.x, 520))
	$HUD/Lights.lit = true
	$HUD/MessageLabel.text = text

func lose_life():
	lives -= 1
	$HUD/LivesLabel.text = "Lives: " + str(lives)
	if lives == 0:
		end_game("Retired from the race")
	else:
		serve("Box, box!\nPress Enter")

func end_game(text):
	game_over = true
	$HUD/Lights.lit = false
	$HUD/MessageLabel.text = text + "\nPress Enter to restart"

func drop_powerup(pos):
	var powerup = PowerupScene.instantiate()
	powerup.kind = ["wide", "multi", "slow"].pick_random()
	powerup.position = pos
	powerup.collected.connect(_on_powerup_collected)
	add_child(powerup)

func apply_powerup(kind):
	$HUD/BannerLabel.text = POWERUP_NAMES[kind]
	$BannerTimer.start()
	if kind == "wide":
		$Paddle.set_width(WIDE_WIDTH)
		$WideTimer.start()
	elif kind == "slow":
		set_ball_speed(SLOW_SPEED)
		$SlowTimer.start()
	else:
		split_balls()

func set_ball_speed(value):
	ball_speed = value
	get_tree().set_group("balls", "speed", value)

func split_balls():
	for ball in get_tree().get_nodes_in_group("balls"):
		if not ball.moving:
			continue
		for angle in [-0.4, 0.4]:
			var extra = spawn_ball(ball.position)
			extra.velocity = ball.velocity.rotated(angle)
			extra.moving = true

func _on_brick_broken(pos):
	score += 10
	bricks_left -= 1
	$HUD/ScoreLabel.text = "Score: " + str(score)
	if randf() < DROP_CHANCE:
		drop_powerup(pos)
	if bricks_left == 0:
		next_level()

# physics callbacks can't add bodies directly, so the work is deferred
func _on_kill_zone_body_entered(body):
	if not body.is_in_group("balls"):
		return
	body.remove_from_group("balls")
	body.queue_free()
	if get_tree().get_nodes_in_group("balls").is_empty():
		lose_life.call_deferred()

func _on_powerup_collected(kind):
	apply_powerup.call_deferred(kind)

func _on_wide_timeout():
	$Paddle.set_width(PADDLE_WIDTH)

func _on_slow_timeout():
	set_ball_speed(NORMAL_SPEED)

func _on_banner_timeout():
	$HUD/BannerLabel.text = ""
