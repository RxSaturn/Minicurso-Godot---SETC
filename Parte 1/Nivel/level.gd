extends Node2D

@export var inimigo_scene : PackedScene
@onready var torres: Node2D = %Torres

func _ready() -> void:
	var path_follow = PathFollow2D.new()
	var inimigo = inimigo_scene.instantiate()
	
	inimigo.setup(path_follow)
	path_follow.add_child(inimigo)
	%Caminho.add_child(path_follow)
	
	for torre in torres.get_children():
		_connectar_torre(torre)

func _process(delta: float) -> void:
	pass
	
func _connectar_torre(torre: Node2D) -> void:
	if not torre.has_signal("atirar"):
		return
	if not torre.atirar.is_connected(_projetil_pronto):
		torre.atirar.connect(_projetil_pronto)

func _projetil_pronto(projetil: Node2D) -> void:
	%Projetils.add_child(projetil)
