extends CanvasLayer
class_name Promocoes

signal pecaEscolhida(_peca : int)

@export var Jogo : Node2D = null

@export var Anim : AnimationPlayer = null

@export var BotoesPeao : Array[TextureButton] = []

@export var BotoesSoldado : Array[TextureButton] = []

var textura : TextureRect = null

var atlasTextura : AtlasTexture = null

var pecaPromovida : Pecas.PECAS = Pecas.PECAS.VAZIO

const PEAO_BRANCAS_PROMOS : Dictionary = {
	"5" : preload("res://Items/sprites/Peças/Brancas/Sprite-Torre-Brancas.png"),
	"6" : preload("res://Items/sprites/Peças/Brancas/Sprite-Bispo-Brancas.png"),
	"7" : preload("res://Items/sprites/Peças/Brancas/Sprite-Cavalo-Brancas.png"),
	"12" : preload("res://Items/sprites/Peças/Brancas/Sprite-Rainha-Brancas.png")
}

const SOLDADO_BRANCAS_PROMOS : Dictionary = {
	"4" : preload("res://Items/sprites/Peças/Brancas/Sprite-Algoz-Brancas.png"),
	"6" : PEAO_BRANCAS_PROMOS["6"],
	"11" : preload("res://Items/sprites/Peças/Brancas/Sprite-Principe-Brancas.png"),
	"12" : PEAO_BRANCAS_PROMOS["12"]
}

const PEAO_PRETAS_PROMOS : Dictionary = {
	"-5" : preload("res://Items/sprites/Peças/Pretas/Sprite-Torre-Pretas.png"),
	"-6" : preload("res://Items/sprites/Peças/Pretas/Sprite-Bispo-Pretas.png"),
	"-7" : preload("res://Items/sprites/Peças/Pretas/Sprite-Cavalo-Pretas.png"),
	"-12" : preload("res://Items/sprites/Peças/Pretas/Sprite-Rainha-Pretas.png")
}

const SOLDADO_PRETAS_PROMOS : Dictionary = {
	"-4" : preload("res://Items/sprites/Peças/Pretas/Sprite-Algoz-Pretas.png"),
	"-6" : PEAO_PRETAS_PROMOS["-6"],
	"-11" : preload("res://Items/sprites/Peças/Pretas/Sprite-Principe-Pretas.png"),
	"-12" : PEAO_PRETAS_PROMOS["-12"]
}

const CORTE_SPRITE : float = 96

func _ready() -> void:
	for _lista in [BotoesPeao, BotoesSoldado]:
		for _botao : TextureButton in _lista:
			_botao.pressed.connect(aplicarPromocao.bind(_botao))

func MudaPromoção(_peca : Pecas.PECAS, _vez_brancas : bool):
	if _peca == Pecas.PECAS.PEAO_B and _vez_brancas:
		mudaIcones(BotoesPeao, PEAO_BRANCAS_PROMOS, _vez_brancas)

	elif _peca == Pecas.PECAS.PEAO_P and not _vez_brancas:
		mudaIcones(BotoesPeao, PEAO_PRETAS_PROMOS, _vez_brancas)

	elif _peca == Pecas.PECAS.SOLDADO_B and _vez_brancas:
		mudaIcones(BotoesSoldado, SOLDADO_BRANCAS_PROMOS, _vez_brancas)

	elif _peca == Pecas.PECAS.SOLDADO_P and not _vez_brancas:
		mudaIcones(BotoesSoldado, SOLDADO_PRETAS_PROMOS, _vez_brancas)

func mudaIcones(_peca_promovida : Array[TextureButton], _promocoes : Dictionary, _vez_brancas : bool):
	for _botao in _peca_promovida:
			if _botao.get_children() == []: continue
			textura =  _botao.get_child(-1)
			atlasTextura = AtlasTexture.new()
			atlasTextura.atlas = _promocoes[_botao.name] if _vez_brancas else _promocoes["-"+_botao.name]
			atlasTextura.region = Rect2(0.0, 0.0, CORTE_SPRITE, 0.0)
			textura.texture = atlasTextura

func rodaAnim(_anim : StringName):
	if Anim.current_animation != _anim:
		Anim.current_animation = _anim
		return
	Anim.play(Anim.current_animation)

func aplicarPromocao(_botao : TextureButton):
	pecaPromovida = _botao.name.to_int() as Pecas.PECAS
	if BotoesPeao.has(_botao):rodaAnim("reset_promo_peao")
	else:rodaAnim("reset_promo_soldado")
	pecaEscolhida.emit(pecaPromovida)
	pecaPromovida = Pecas.PECAS.VAZIO
