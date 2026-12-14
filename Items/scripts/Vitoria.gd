extends CanvasLayer
class_name Vitoria

@export var texto : Label = null

@export var fundoBorrado : ColorRect = null

const FUNDO_POS_INI : Vector2 = Vector2(0.0, 0.0)

const FUNDO_POS_FIN : Vector2 = Vector2(0.0, 750.0)

const TEXTO_POS_INI : Vector2 = Vector2(40.0, 260.0)

const TEXTO_POS_FIN : Vector2 = Vector2(40.0, 1010.0)

const TEMPO : Dictionary = {
    "CURTO" : 0.25,
    "NORMAL": 0.5
}

var tweenEntrar : Tween = null

func mostrarVitoria(_afogamento : bool, _brancas : bool = true):
    if not _afogamento:
        texto.text = "Vitória das " + ("brancas" if _brancas else "pretas")
    else: texto.text = "Empate por afogamento"
    entrarCena()

func entrarCena():
    fundoBorrado.position = FUNDO_POS_FIN
    texto.position = TEXTO_POS_FIN
    if tweenEntrar: tweenEntrar.kill()

    tweenEntrar = create_tween().bind_node(self).set_parallel()

    tweenEntrar.chain().tween_property(fundoBorrado, "position", FUNDO_POS_INI, TEMPO.CURTO).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
    tweenEntrar.tween_property(texto, "position", TEXTO_POS_INI, TEMPO.NORMAL).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
    
func sairCena():
    fundoBorrado.position = FUNDO_POS_INI
    texto.position = TEXTO_POS_INI
    if tweenEntrar: tweenEntrar.kill()

    tweenEntrar = create_tween().bind_node(self).set_parallel()

    tweenEntrar.chain().tween_property(fundoBorrado, "position", FUNDO_POS_FIN, TEMPO.NORMAL).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
    tweenEntrar.tween_property(texto, "position", TEXTO_POS_FIN, TEMPO.CURTO).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
    
