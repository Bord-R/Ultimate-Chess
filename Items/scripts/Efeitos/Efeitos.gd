extends Node
class_name Efeitos

@export var TexturaCena : PackedScene = null

@export var AlocadorEfeitos : Node2D = null

@export var FlechaEfeito : PackedScene = null

@export var SonsEfeito : Sons = null

const IMAGEM_EFEITO : CompressedTexture2D = preload("res://Items/sprites/Peças/Sprite-Efeito.png")

const IMAGEM_LUZ : CompressedTexture2D = preload("res://Items/sprites/Peças/Sprite-Luz_Efeito.png")

var efeitosAtivos : Dictionary = {}

var efeitosContador : Dictionary = {
	"balestra" : 0,
	"comerciante" : 0,
	"mago" : 0,
	"xeque" : 0
}

func atualizaEfeitos(_pos_xeque : Vector2i, _pecas_congeladas : Array[Vector2i], _comer_mortais : Array[Vector2i], _balestras_recar : Array[Vector2i], _ponto_inicio : Vector2, _largura_celula : int, _inverter_visao : bool):
	var desejados : Dictionary = {}

	for _pos in _balestras_recar:
		desejados[_pos] = "balestra"

	for _pos in _comer_mortais:
		desejados[_pos] = "comerciante"

	for _pos in _pecas_congeladas:
		desejados[_pos]  = "mago"
	
	if _pos_xeque != Vector2i(-1, -1): desejados[_pos_xeque] = "xeque"

	var contagemAtual : Dictionary = {"balestra" : 0, "comerciante" : 0, "mago" : 0, "xeque" : 0}

	for _tipo : String in desejados.values():
		contagemAtual[_tipo] += 1

	for _pos_antiga : Vector2i in efeitosAtivos.keys():
		if not desejados.has(_pos_antiga) or efeitosAtivos[_pos_antiga]["tipo"] != desejados[_pos_antiga]:
			removerEfeito(_pos_antiga)

	for _pos_nova : Vector2i in desejados.keys():
		if not efeitosAtivos.has(_pos_nova):
			var tocoSom : bool = contagemAtual[desejados[_pos_nova]] > efeitosContador[desejados[_pos_nova]]
			criarEfeito(_pos_nova, desejados[_pos_nova], _ponto_inicio, _largura_celula, tocoSom, _inverter_visao)
	
	efeitosContador = contagemAtual.duplicate()
		
func criarEfeito(_posicao : Vector2i, _tipo : String, _ponto_inicial : Vector2, _largura_celula : int, _toco_som : bool, _inverter_visao : bool = false, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10):
	var Efeito : Sprite2D = TexturaCena.instantiate()
	AlocadorEfeitos.add_child(Efeito)
	var Luz : PointLight2D = Efeito.get_child(0) if not Efeito.get_children().is_empty() else null

	if not Luz:
		Efeito.queue_free()
		return

	Efeito.texture = IMAGEM_EFEITO
	Luz.texture = IMAGEM_LUZ
	var xVisao = _altura_tabuleiro -1 - _posicao.x if _inverter_visao else _posicao.x
	var yVisao = _largura_tabuleiro -1 - _posicao.y if _inverter_visao else _posicao.y

	Efeito.global_position = _ponto_inicial + Vector2(
		yVisao * _largura_celula + float(_largura_celula) / 2.0,
		-xVisao * _largura_celula - float(_largura_celula) / 2.0
	)

	var corAlvo : Color = Color.WHITE
	var velocidadeRotacao : float = 8.0
	var escalaBase : Vector2 = Vector2(0.75, 0.75)
	var som : AudioStream = null


	match _tipo:
		"xeque":
			corAlvo = Color(1.0, 0.22, 0.22)
			velocidadeRotacao = 4.0
			som = SonsEfeito.SONS.XEQUE

		"comerciante":
			corAlvo = Color(1.0, 1.0, 0.58)
			velocidadeRotacao = 9.0
			som = SonsEfeito.SONS.COMERCIANTE
		
		"balestra":
			corAlvo = Color(0.59, 0.57, 0.88)
			velocidadeRotacao = 15.0

		"mago":
			corAlvo = Color(0.35, 1.0, 1.0)
			velocidadeRotacao = 7.0
			som = SonsEfeito.SONS.CONGELADO
			
	Efeito.modulate = Color(corAlvo.r, corAlvo.g, corAlvo.b, 0)
	Luz.color = Color(corAlvo.r, corAlvo.g, corAlvo.b, 0)
	Efeito.scale = Vector2.ZERO
	Luz.energy = 0.0
	Efeito.rotation_degrees = -45.0

	if _toco_som and som: SonsEfeito.geraSom(som, 5)

	### ANIMAÇÃO ENTRADA

	var tweenEntrada : Tween = create_tween().bind_node(Efeito).set_parallel(true)

	tweenEntrada.tween_property(Efeito, "scale", escalaBase, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tweenEntrada.tween_property(Luz, "energy", 1.5, 0.28)
	tweenEntrada.tween_property(Efeito, "rotation_degrees", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tweenEntrada.tween_property(Efeito, "modulate:a", 1, 0.2)
	tweenEntrada.tween_property(Luz, "color:a", 1.0, 0.2)

	tweenEntrada.finished.connect(fimTweenEntrada.bind(Efeito, Luz, velocidadeRotacao, escalaBase, _posicao))

	efeitosAtivos[_posicao] = {
		"no" : Efeito,
		"tipo" : _tipo,
		"tweens" : [tweenEntrada]
	}

func fimTweenEntrada(_node : Sprite2D, _luz : PointLight2D, _vel : float, _escala : Vector2, _posicao : Vector2i):
	if not is_instance_valid(_node) or not efeitosAtivos.has(_posicao): return

	var tweenRotacao : Tween = create_tween().bind_node(_node).set_loops()

	tweenRotacao.tween_property(_node, "rotation_degrees", 360.0, _vel).from(0.0)

	var tweenPulso : Tween = create_tween().bind_node(_node).set_loops()

	tweenPulso.tween_property(_node, "scale", _escala * 1.08, 0.65).set_trans(Tween.TRANS_SINE)
	tweenPulso.tween_property(_luz, "scale", Vector2.ONE * 0.95, 0.65).set_trans(Tween.TRANS_SINE)
	tweenPulso.chain().tween_property(_node, "scale", _escala * 0.95, 0.65).set_trans(Tween.TRANS_SINE)
	tweenPulso.tween_property(_luz, "scale", Vector2.ONE * 1.08, 0.65).set_trans(Tween.TRANS_SINE)

	efeitosAtivos[_posicao]["tweens"] = [tweenRotacao, tweenPulso]

func removerEfeito(_posicao : Vector2i):
	if not efeitosAtivos.has(_posicao):
		return
	
	var dataEfeito : Dictionary = efeitosAtivos[_posicao]
	efeitosAtivos.erase(_posicao)

	var Efeito : Sprite2D = dataEfeito["no"]

	for _tween : Tween in dataEfeito["tweens"]:
		if _tween and _tween.is_valid():
			_tween.kill()

	if not is_instance_valid(Efeito):
		return

	### ANIMAÇÃO SAIDA

	var tweenSaida : Tween = create_tween().bind_node(Efeito).set_parallel(true)

	tweenSaida.tween_property(Efeito, "scale", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tweenSaida.tween_property(Efeito, "modulate:a", 0.0, 0.2)

	tweenSaida.finished.connect(Efeito.queue_free)

func disparaFlecha(_posicao_inicio : Vector2i, _destino : Vector2i, _tempo : float, _brancas : bool, _largura_celula : int, _ponto_inicial : Vector2, _inverter_visao : bool = false, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10):
	var posX : float = _altura_tabuleiro -1 -_posicao_inicio.x if _inverter_visao else _posicao_inicio.x
	var posY : float = _largura_tabuleiro -1 -_posicao_inicio.y if _inverter_visao else _posicao_inicio.y

	var pos : Vector2 = _ponto_inicial +  Vector2(
		posY * _largura_celula + float(_largura_celula)/ 2.0,
		-posX * _largura_celula - float(_largura_celula)/ 2.0
	)

	var posXFinal : float = _altura_tabuleiro -1 -_destino.x if _inverter_visao else _destino.x
	var posYFinal : float = _largura_tabuleiro -1 -_destino.y if _inverter_visao else _destino.y

	var posDestino : Vector2 = _ponto_inicial + Vector2(
		posYFinal * _largura_celula + float(_largura_celula) / 2.0,
		-posXFinal * _largura_celula - float(_largura_celula)/ 2.0
	)

	var flecha : Flecha = FlechaEfeito.instantiate() 
	if not flecha: return
	flecha.definiValores(pos, posDestino, _tempo, _brancas, calculaRotacaoFlecha(pos, posDestino), AlocadorEfeitos)
	AlocadorEfeitos.add_child(flecha)
	flecha.inicializarVoo()

func calculaRotacaoFlecha(_pos : Vector2, _destino : Vector2) -> Flecha.ROTACAO:
	var direcao = _destino - _pos
	var rotacao : Flecha.ROTACAO = Flecha.ROTACAO.CIMA

	if not direcao.is_zero_approx():
		var anguloGraus : int = snappedi(rad_to_deg(direcao.rotated(PI/2).angle()), 45)

		if anguloGraus == -180: anguloGraus = 180

		match anguloGraus:
			0: 		rotacao = Flecha.ROTACAO.CIMA
			45: 	rotacao = Flecha.ROTACAO.DIAGONAL_DIR_SUP
			90: 	rotacao = Flecha.ROTACAO.DIR
			135:	rotacao = Flecha.ROTACAO.DIAGONAL_DIR_IN
			180: 	rotacao = Flecha.ROTACAO.BAIXO
			-135: 	rotacao = Flecha.ROTACAO.DIAGONAL_ESQ_IN
			-90: 	rotacao = Flecha.ROTACAO.ESQ
			-45: 	rotacao = Flecha.ROTACAO.DIAGONAL_ESQ_SUP
		
	return rotacao




	
