extends Node

const Tabuleiro : PackedScene = preload("res://Game/scenes/Tabuleiro.tscn")

@onready var jogo : Node = $"/root/Game"

@onready var menu : CanvasLayer = $"/root/Game/Menu"

@onready var criar : Button = get_node("/root/Game/Menu/Criar Sala")

@onready var entrar : Button = get_node("/root/Game/Menu/Entrar em uma Sala")

@onready var sair : Button = get_node("/root/Game/Menu/Sair")

const PORTA : int = 7777
#comentario
var peer : ENetMultiplayerPeer = ENetMultiplayerPeer.new()

var brancasPlayer : bool = true

var modoOnline :  bool = false

func _ready() -> void:
	criar.pressed.connect(criaSala)
	entrar.pressed.connect(entraSala)
	sair.pressed.connect(sairJogo)

	multiplayer.peer_connected.connect(jogadorConectado)
	multiplayer.peer_disconnected.connect(jogadorDesconectado)
	multiplayer.server_disconnected.connect(servidorDesconectado)

func criaSala():
	var erro = peer.create_server(PORTA, 2)

	if erro != OK:
		push_error("deu problema aí em ", erro)
		return

	multiplayer.multiplayer_peer = peer
	brancasPlayer = true
	modoOnline = true

	criar.disabled = true
	entrar.disabled = true

func entraSala(_ip_host : String = "127.0.0.1"):
	var erro = peer.create_client(_ip_host, PORTA)
	
	if erro != OK:
		push_error("cliente não conseguiu entrar", erro)
		return
	
	multiplayer.multiplayer_peer = peer
	brancasPlayer = false
	modoOnline = true

	criar.disabled = true
	entrar.disabled = true

func sairJogo():
	get_tree().quit()

func jogadorConectado(_id : int):
	if multiplayer.is_server():
		iniciarPartida.rpc()

@rpc("authority", "call_local", "reliable")
func iniciarPartida():
	var tabuleiroNovo : Node = Tabuleiro.instantiate()
	tabuleiroNovo.name = "Tabuleiro"
	jogo.add_child(tabuleiroNovo)
	menu.visible = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if multiplayer.multiplayer_peer != null:
			multiplayer.multiplayer_peer.close()

func jogadorDesconectado(_id : int):
	if modoOnline:
		abortaPartida()

func servidorDesconectado():
	if modoOnline:
		abortaPartida()

func abortaPartida():
	modoOnline = false
	brancasPlayer = true

	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	if jogo.has_node("Tabuleiro"):
		var TabuleiroAtual : Node = jogo.get_node("Tabuleiro")
		TabuleiroAtual.queue_free()

	menu.visible = true
	criar.disabled = false
	entrar.disabled = false
