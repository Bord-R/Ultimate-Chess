extends Sprite2D
class_name RastroFlecha

var tweenRastro : Tween = null

func _init(_hframes : int, _texture : Texture2D, _brancas : bool) -> void:

    texture = _texture
    hframes = _hframes
    frame = 1 if _brancas else 3
    z_index = 2
    scale = Vector2.ONE * 2
    modulate = Color.WHITE

func _ready() -> void:
    sumir()

func sumir():
    tweenRastro = create_tween().bind_node(self)

    tweenRastro.tween_property(self, "modulate:a", 0.0, 0.25)

    await tweenRastro.finished

    queue_free()