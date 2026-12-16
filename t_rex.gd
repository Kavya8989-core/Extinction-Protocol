extends CharacterBody2D
@onready var dino: AnimatedSprite2D = $AnimatedSprite2D
@onready var idle_detect_right: RayCast2D = $"idle detect right"
@onready var idle_detect_left: RayCast2D = $"idle detect left"



var is_mc = false
var is_ground = false
var can_attack = false
var attack_cout = 0
const SPEED = 200
const JUMP_VELOCITY = -400.0
var direction = ""
enum dino_state  {
	RUN,
	JUMB,
	STOP,
	ATTACK
}
var current_state = dino_state.STOP


func _physics_process(delta: float) -> void:
	print(current_state)
	var distance = Vector2.ZERO
	if idle_detect_left.is_colliding() and idle_detect_right.is_colliding():
		is_ground = true
	else:
		is_ground = false
	if is_mc and is_ground and can_attack == false:
		current_state = dino_state.RUN
	elif can_attack == true:
		current_state = dino_state.ATTACK
	else:
		current_state = dino_state.STOP
	handle_state()

func handle_state():
	var direction
	match current_state:
		dino_state.STOP:
			velocity = Vector2.ZERO
		dino_state.RUN:
			handle_run()
		dino_state.ATTACK:
			handle_attack()

func handle_attack():
	var distance = (get_tree().get_first_node_in_group("mc").global_position - global_position).normalized()
	velocity = distance * SPEED
	move_and_slide()
	can_attack = false
	if direction == "right":
		dino.play("attack")
		dino.flip_h = false
	elif direction == "left":
		dino.play("attack")
		dino.flip_h = true

func handle_run():
	var distance = (get_tree().get_first_node_in_group("mc").global_position - global_position).normalized()
	velocity = distance * SPEED
	move_and_slide()
	if velocity.x > 0:
		dino.play("running")
		dino.flip_h = false
		direction = "right"
	if velocity.x < 0 :
		dino.play("running")
		dino.flip_h = true
		direction = "left"
	
	
	

func _on_attack_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("mc"):
		is_mc = true


func _on_attack_range_body_exited(body: Node2D) -> void:
	if body.is_in_group("mc"):
		is_mc = false




func _on_dodge_rang_body_entered(body: Node2D) -> void:
	if body.is_in_group("mc"):
		can_attack = true
	if body.is_in_group("mc") and body.current_stat == body.mc_state.SLIDE  :
		add_collision_exception_with(body)
	elif body.is_in_group("mc") and body.current_stat != body.mc_state.SLIDE:
		print("died")


func _on_dodge_rang_body_exited(body: Node2D) -> void:
	if body.is_in_group("mc")   :
		remove_collision_exception_with(body)
