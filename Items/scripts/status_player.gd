extends Node2D
class_name StatusPlayer

enum TIME {BRANCAS, PRETAS}

@export var TimeStatus : TIME = TIME.BRANCAS

@export var Vez : Sprite2D = null

@export var GuardadorPecasCapturadas : Node2D = null

const DURACAO : float = 1.2

const ALTURA : float = 10.0

const FONTE : FontFile = preload("res://Game/Fonts/PressStart2P-Regular.ttf")

var PecasCapturadas : Dictionary = {
	"1" : 0,	 "5" : 0,	 "9" : 0,
	"2" : 0,	 "6" : 0,	 "10" : 0,
	"3" : 0,	 "7" : 0,	 "11" : 0,
	"4" : 0,	 "8" : 0,	 "12" : 0,
}

var variacao : float = randf_range(0.25, -0.25)

var tweenFlutuando : Tween = null

func _ready() -> void:
	if not GuardadorPecasCapturadas.get_children().is_empty():   
		for _peca : Sprite2D in GuardadorPecasCapturadas.get_children():
			_peca.frame = 0 if TimeStatus == TIME.BRANCAS else 1
			_peca.visible = false

	flutuando()

func flutuando():
	if tweenFlutuando: tweenFlutuando.kill()

	var y = position.y + variacao

	tweenFlutuando = create_tween().bind_node(self).set_loops().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)

	tweenFlutuando.tween_property(self, "position:y", y - ALTURA, DURACAO + variacao)
	tweenFlutuando.tween_property(self, "position:y", y + ALTURA, DURACAO + variacao)
	
func mostraAVez(_brancas : bool):
	if _brancas and TimeStatus == TIME.BRANCAS:
		Vez.frame = 0

	elif not _brancas and TimeStatus == TIME.PRETAS:
		Vez.frame = 1
		
	else:
		Vez.frame = 2

func mostrarPecasCapturadas(_peca_morta : Pecas.PECAS, _peca_matou : Pecas.PECAS, _tabuleiro : Array, _posicao : Vector2i, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]):
	if _peca_morta < 0 and TimeStatus == TIME.BRANCAS or _peca_morta > 0 and TimeStatus == TIME.PRETAS: return

	var chave : String = str(abs(_peca_morta))

	for _peca : Sprite2D in GuardadorPecasCapturadas.get_children():
		
		if _peca.name == chave:
			if not _peca.visible: _peca.visible = true 

			if _peca.name in PecasCapturadas.keys():
				PecasCapturadas[_peca.name] += 1	

			var texto : Label = null

			if _peca.get_children().is_empty():
				texto = Label.new()

				var definicoesTexto : LabelSettings = LabelSettings.new()
				definicoesTexto.font = FONTE
				definicoesTexto.font_size = 10
				definicoesTexto.outline_color = Color.BLACK
				definicoesTexto.outline_size = 5
				texto.label_settings = definicoesTexto

				texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

				_peca.add_child(texto)

			else:
				texto = _peca.get_child(0) as Label
				
			texto.text = str(PecasCapturadas[chave])
			texto.reset_size()
			texto.position = -texto.size/2.0 
			
