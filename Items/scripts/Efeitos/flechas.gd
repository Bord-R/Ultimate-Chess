extends Sprite2D
class_name Flecha

enum ROTACAO {
    CIMA = 0,
    DIAGONAL_DIR_SUP = 45,
    DIR = 90,
    DIAGONAL_DIR_IN = 135,
    BAIXO = 180,
    DIAGONAL_ESQ_IN = -135,
    ESQ = -90,
    DIAGONAL_ESQ_SUP = -45
}

var AlocadorEfeitos : Node2D = null

var tempoVoo : float = 0.0

var comeca : Vector2 = Vector2(-1, -1)

var destino : Vector2 = Vector2(-1, -1)

var brancas : bool = true

var rotacao : ROTACAO = ROTACAO.CIMA

func _physics_process(_delta: float) -> void:
        rastroTween()

func definiValores(_comeca : Vector2, _destino : Vector2, _tempo_voo : float, _brancas : bool, _rotacao : ROTACAO, _alocador_efeitos : Node2D) -> void:
    comeca = _comeca
    destino = _destino
    tempoVoo = _tempo_voo
    brancas = _brancas
    rotacao = _rotacao
    AlocadorEfeitos = _alocador_efeitos

func inicializarVoo():
    global_position = comeca
    rotation_degrees = float(rotacao)
    frame = 0 if brancas else 2
    var tweenVoo : Tween = create_tween().bind_node(self)

    tweenVoo.tween_property(self, "global_position", destino, tempoVoo)

    await tweenVoo.finished

    queue_free()

func rastroTween():
    var rastro : RastroFlecha = RastroFlecha.new(hframes, texture, brancas)
    AlocadorEfeitos.add_child(rastro)
    rastro.global_position = global_position
    rastro.rotation_degrees = float(rotacao)
