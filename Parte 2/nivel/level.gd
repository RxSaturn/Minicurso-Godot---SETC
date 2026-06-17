extends Node2D

signal ondas_completada
signal iniciar_onda(wave_number: int)
signal vidas_mudou(vidas_atuais: int)
signal game_over

@export var tile_size: int = 64
@export var camada_valida: String = "Valido"
@export var torre_scene: PackedScene
@export var inimigo_scene: PackedScene
@export_range(1, 500, 1) var vidas_iniciais: int = 10
@export_range(1, 30, 1) var ondas_max: int = 5

@onready var _tile_map: TileMapLayer = %Terreno
@onready var torres: Node2D = %Torres
@onready var _spawner: Timer = %Spawner

var _esta_colocando: bool = false
var _torre_preview: Node2D = null
var _onda_atual: int = 0
var _vidas: int = 0

enum TipoInimigo { ELITE, STALK, FROST }

const CORES_INIMIGO: Dictionary = {
	TipoInimigo.ELITE:   Color(1.0, 0.0, 0.0, 1.0),
	TipoInimigo.STALK:   Color(0.0, 1.0, 0.0, 1.0),
	TipoInimigo.FROST:   Color(0.0, 0.0, 1.0, 1.0),
}

func _ready() -> void:
	_vidas = vidas_iniciais
	%UI._atualiza_vidas(_vidas)

	var path_follow = PathFollow2D.new()
	var inimigo = inimigo_scene.instantiate()
	
	inimigo.setup(path_follow)
	path_follow.add_child(inimigo)
	%Caminho.add_child(path_follow)
	
	for torre in torres.get_children():
		_conectar_torre(torre)
		
	if %UI.has_signal("colocao_requisitada"):
		%UI.colocao_requisitada.connect(iniciar_colocao)
	

func _process(_delta: float) -> void:
	if _esta_colocando and _torre_preview != null:
		_torre_preview.position = _posicao_no_grid()

func iniciar_colocao(scene: PackedScene) -> void:
	## Ativa o modo de colocação com a cena de torre fornecida.
	## Chamado externamente pelo botão da UI via sinal placement_requested.
	if _esta_colocando:
		_cancelar_colocacao()

	torre_scene = scene
	_esta_colocando = true

	# Cria o preview: instância real da torre, mas sem lógica de jogo.
	_torre_preview = scene.instantiate() as Node2D
	_torre_preview.modulate = Color(1.0, 1.0, 1.0, 0.5)

	# Desabilita timers e áreas de colisão para o preview não interagir com o jogo.
	for child in _torre_preview.get_children():
		if child is Timer or child is Area2D:
			child.process_mode = Node.PROCESS_MODE_DISABLED

	add_child(_torre_preview)

func _unhandled_input(event: InputEvent) -> void:
	if not _esta_colocando:
		return

	if event.is_action_pressed("colocar_torre"):
		_tentar_colocar_torre()
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("cancelar_colocacao"):
		_cancelar_colocacao()
		get_viewport().set_input_as_handled()

func _posicao_no_grid() -> Vector2:
	## Alinha a posição global do mouse ao centro da célula mais próxima.
	var mouse := get_global_mouse_position()
	return (mouse / tile_size).floor() * tile_size + Vector2.ONE * tile_size * 0.5
	
func _tentar_colocar_torre() -> void:
	var pos := _posicao_no_grid()

	var tile_coords := _tile_map.local_to_map(pos)
	var tile_data := _tile_map.get_cell_tile_data(tile_coords)

	if tile_data != null and tile_data.get_custom_data(camada_valida):
		var torre := torre_scene.instantiate() as Node2D
		torre.position = pos
		_conectar_torre(torre)
		%Torres.add_child(torre)

	_cancelar_colocacao()
	
func _cancelar_colocacao() -> void:
	_esta_colocando = false
	if _torre_preview != null:
		_torre_preview.queue_free()
		_torre_preview = null
	
func _conectar_torre(torre: Node2D) -> void:
	if not torre.has_signal("atirar"):
		return
	if not torre.atirar.is_connected(_projetil_pronto):
		torre.atirar.connect(_projetil_pronto)

func _projetil_pronto(projetil: Node2D) -> void:
	%Projetils.add_child(projetil)

func _on_spawner_timeout() -> void:
	_onda_atual += 1

	if _onda_atual > ondas_max:
		_spawner.stop()
		ondas_completada.emit()
		return

	iniciar_onda.emit(_onda_atual)
	_spawnar_inimigo()
	
func _spawnar_inimigo() -> void:
	var path_follow := PathFollow2D.new()
	var inimigo: Inimigo = inimigo_scene.instantiate()

	inimigo.setup(path_follow)
	inimigo.modulate = CORES_INIMIGO.values().pick_random()
	inimigo.velocidade = randi() % 50 + 20

	inimigo.base_alcancada.connect(_on_inimigo_alcanco_base)

	path_follow.add_child(inimigo)
	%Caminho.add_child(path_follow)
	
func _on_inimigo_alcanco_base() -> void:
	_vidas -= 1
	vidas_mudou.emit(_vidas)
	%UI._atualiza_vidas(_vidas)

	if _vidas <= 0:
		_iniciar_game_over()

func _iniciar_game_over() -> void:
	_spawner.stop()

	get_tree().paused = true
	game_over.emit()
	print("Game Over!")
