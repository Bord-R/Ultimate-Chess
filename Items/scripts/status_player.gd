extends Node2D
class_name StatusPlayer

enum TIME {BRANCAS, PRETAS}

@export var TimeStatus : TIME = TIME.BRANCAS

@export var Vez : Sprite2D = null

const DURACAO : float = 1.2

const ALTURA : float = 10.0

var variacao : float = randf_range(0.25, -0.25)

var tweenFlutuando : Tween = null

func _ready() -> void:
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
