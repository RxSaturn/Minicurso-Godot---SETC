class_name Inimigo
extends Area2D

signal base_alcancada

@export_range(0, 100) var velocidade: int = 20
@export_range(0, 500, 10) var vida_max: int = 100

var vida_atual: int = 0
var path_follow : PathFollow2D = null

func _ready() -> void:
	vida_atual = vida_max

func setup(new_path: PathFollow2D):
	path_follow = new_path
	
func _process(delta: float) -> void:
	if path_follow == null:
		return

	path_follow.progress += velocidade * delta
	
	if path_follow.progress_ratio >= 0.998:
		_ao_chegar_no_final()
		
func recebe_dano(qnt: int) -> void:
	vida_atual -= qnt
	if vida_atual <= 0:
		queue_free()

func _ao_chegar_no_final() -> void:
	print("DANO!")
	base_alcancada.emit()
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area is Projetil:
		recebe_dano(area.dano)
		area.queue_free()
