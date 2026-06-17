class_name Torre
extends Node2D

signal atirar(projetil: Node2D)

@export var projetil_scene: PackedScene

@onready var torreta: Sprite2D = %Torreta
@onready var muzzle: Marker2D = %Muzzle

var inimigos: Array = []

func _ready() -> void:
	pass 

func _process(_delta: float) -> void:
	if inimigos.is_empty():
		return
	else:
		torreta.look_at(inimigos[0].global_position)
		print(inimigos[0].global_position)

		torreta.rotation += PI / 2.0

func _on_enemy_detection_area_entered(area: Area2D) -> void:
	if area not in inimigos:
		inimigos.append(area)
		print("Enemy Entered")

func _on_enemy_detection_area_exited(area: Area2D) -> void:
	if area in inimigos:
		inimigos.erase(area)
		print("Enemy Exited")

func _on_recarregar_timeout() -> void:
	if inimigos.is_empty() or projetil_scene == null:
		return
		
	var projetil: Projetil = projetil_scene.instantiate()
	var angulo_disparo := torreta.rotation
	
	projetil.setup(muzzle.global_position, angulo_disparo)
	
	atirar.emit(projetil)
