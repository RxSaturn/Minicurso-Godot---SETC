class_name Projetil
extends Area2D

@export_range(0,500,10) var velocidade: int = 200
@export_range(0,100,10) var dano: int = 10
@export_range(0.5, 10.0, 0.5) var tempo: float = 2.0

@onready var sprite_2d: Sprite2D = %Sprite2D

var direcao: Vector2 = Vector2.ZERO

func setup(posicao: Vector2, angulo: float) -> void:
	global_position = posicao
	direcao = Vector2.UP.rotated(angulo)
	rotation = angulo

func _process(delta: float) -> void:
	position += direcao * velocidade * delta
	
