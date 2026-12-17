extends Node

const Tabuleiro : PackedScene = preload("res://Game/scenes/Tabuleiro.tscn")

const SUPABASE_URL : String = "wss://jafgcdqochsobrhyzuxn.supabase.co/realtime/v1/websocket?apikey=sb_publishable_goVBRXSqBPPLpCU3YoglJw_cW0zACRp&vsn=1.0.0"

@onready var jogo : Node = $"/root/Game"
@onready var menu : CanvasLayer = $"/root/Game/Menu"
@onready var buscar : Button = get_node("/root/Game/Menu/BuscarSala")
@onready var sair : Button = get_node("/root/Game/Menu/Sair")

var ws : WebSocketPeer = WebSocketPeer.new()
var rtcPeer : WebRTCMultiplayerPeer = WebRTCMultiplayerPeer.new()
var conexaoRTC : WebRTCPeerConnection = WebRTCPeerConnection.new() 

var meuId : String = ""
var InimigoId : String = ""
var brancasPlayer : bool = true
var modoOnline :  bool = false
var buscandoPartida : bool = false
var entrouCanal : bool = false
var heartbeatTimer : float = 0.0

func _ready() -> void:
	randomize()
	meuId = str(randi() % 1_000_000) + "_" + str(Time.get_ticks_msec())

	buscar.pressed.connect(iniciarBusca)
	sair.pressed.connect(sairJogo)

	multiplayer.peer_connected.connect(jogadorConectado)
	multiplayer.peer_disconnected.connect(abortaPartida)
	multiplayer.server_disconnected.connect(abortaPartida)

func iniciarBusca():
	buscar.disabled = true
	buscar.text = "Buscando Oponente..."
	buscandoPartida = true
	entrouCanal = false
	heartbeatTimer = 0.0
	InimigoId = ""
	
	ws = WebSocketPeer.new()
	var erro = ws.connect_to_url(SUPABASE_URL)
	if erro != OK:
		push_error("Erro ao entrar na fila: ", erro)
		abortaPartida()

func _process(_delta: float) -> void:
	if not buscandoPartida: return

	ws.poll()
	var estado : int = ws.get_ready_state()

	if estado == WebSocketPeer.STATE_OPEN:
		if not entrouCanal:
			entrouCanal = true
			enviaSinal("realtime:lobby_chess", "phx_join", {
				"config" : {
					"broadcast"	: {"ack": false, "self" : false},
					"private"	: false
				}
			})
		
		heartbeatTimer += _delta

		if heartbeatTimer >= 25.0:
			heartbeatTimer = 0.0
			enviaSinal("phoenix", "heartbeat", {})

		while ws.get_available_packet_count() > 0:
			var texto : String = ws.get_packet().get_string_from_utf8()
			var data : Variant = JSON.parse_string(texto)

			if data is Dictionary:
				processaMensagemSupaBase(data)
		
	elif estado == WebSocketPeer.STATE_CLOSED:
		abortaPartida()

func enviaSinal(_topico : String, _evento : String, _payload : Dictionary):
	if ws.get_ready_state() != WebSocketPeer.STATE_OPEN:return

	var msg : Dictionary = {
		"topic" 	: _topico,
		"event" 	: _evento,
		"payload" 	: _payload,
		"ref" 		: "1",
		"join_ref" 	: "1"
	}

	ws.send_text(JSON.stringify(msg))

func processaMensagemSupaBase(_data : Dictionary):
	var evento : String = _data.get("event", "")
	var payload : Dictionary = _data.get("payload", {})

	if evento == "phx_reply" and payload.get("status") == "ok" and InimigoId == "":
		enviaSinal("realtime:lobby_chess", "broadcast", {
			"type" : "broadcast",
			"event" : "procurando",
			"payload" : {"id" : meuId}
		})
	
	elif evento == "broadcast":
		var inner : Dictionary = payload.get("payload", {})
		var tipo : String = payload.get("event", "")
		var remetente : String = inner.get("id", "")

		if remetente == "" or remetente == meuId: return

		if tipo == "procurando" and InimigoId == "":
			InimigoId = remetente
			brancasPlayer = true
			configurarWebRTC(true)
			conexaoRTC.create_offer()
		
		elif tipo == "offer" and inner.get("para") == meuId and InimigoId == "":
			InimigoId = remetente
			brancasPlayer = false
			configurarWebRTC(false)
			conexaoRTC.set_remote_description("offer", inner["sdp"])

		elif tipo == "answer" and inner.get("para") == meuId and remetente == InimigoId:
			conexaoRTC.set_remote_description("answer", inner["sdp"])

		elif tipo == "ice" and inner.get("para") == meuId and remetente == InimigoId:
			conexaoRTC.add_ice_candidate(inner["media"], inner["index"], inner["name"])

func configurarWebRTC(_host : bool):
	rtcPeer = WebRTCMultiplayerPeer.new()
	conexaoRTC = WebRTCPeerConnection.new()

	var stunCloundFlare : String = "stun:stun." + "cloundflare" + ".com:3478"
	var stunGoogle : String = "stun:" + "stun1.l.google" + ".com:19302"

	conexaoRTC.initialize({
		"iceServers" : [{"urls" : [stunCloundFlare, stunGoogle]}]
	})

	conexaoRTC.session_description_created.connect(func(_tipo : String, _sdp  :String):
		conexaoRTC.set_local_description(_tipo, _sdp)
		enviaSinal("realtime:lobby_chess", "broadcast", {
			"type"	: "broadcast",
			"event" : _tipo,
			"payload" : {"id" : meuId, "para" : InimigoId, "sdp" : _sdp}
		})
	)

	conexaoRTC.ice_candidate_created.connect(func(_media : String, _index : int, _nome : String):
		enviaSinal("realtime:lobby_chess", "broadcast", {
			"type" : "broadcast",
			"event" : "ice",
			"payload" : {"id" : meuId, "para" : InimigoId, "media" : _media, "index" : _index, "name" : _nome}
		})
	)

	if _host:
		rtcPeer.create_server()
		rtcPeer.add_peer(conexaoRTC, 2)
	
	else:
		rtcPeer.create_client(2)
		rtcPeer.add_peer(conexaoRTC, 1)
	
	multiplayer.multiplayer_peer = rtcPeer
	modoOnline = true

func jogadorConectado(_id : int):
	buscandoPartida = false
	ws.close()
	if multiplayer.is_server():
		iniciarPartida.rpc()

@rpc("authority", "call_local", "reliable")
func iniciarPartida():
	var tabuleiroNovo : CanvasLayer = Tabuleiro.instantiate()
	tabuleiroNovo.name = "Tabuleiro"
	jogo.add_child(tabuleiroNovo)
	menu.visible = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if multiplayer.multiplayer_peer != null:
			multiplayer.multiplayer_peer.close()
		ws.close()

func abortaPartida(_id : int = 0):
	modoOnline = false
	buscandoPartida = false
	entrouCanal = false
	brancasPlayer = true
	InimigoId = ""

	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	
	if ws.get_ready_state() != WebSocketPeer.STATE_CLOSED: ws.close()
	
	if jogo.has_node("Tabuleiro"):
		jogo.get_node("Tabuleiro").queue_free()

	menu.visible = true
	buscar.disabled = false
	buscar.text = "Buscar Partida"

func sairJogo():
	get_tree().quit()
