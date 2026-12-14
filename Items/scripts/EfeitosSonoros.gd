extends Node
class_name Sons

@export var guardadorSom : Node2D = null

const SONS : Dictionary[String, AudioStream] = {
    "XEQUE" : preload("res://Items/sons/Xeque.wav"),
    "COMERCIANTE" : preload("res://Items/sons/ComercianteMortal.wav"),
    "CONGELADO" : preload("res://Items/sons/MagoEfeito.wav"),
    "PECA_MOVIDA" : preload("res://Items/sons/pecaMovida.wav")
}

func geraSom(_som : AudioStream, _volume : float = 1.0, _min_pitch : float = 0.95, _max_pitch : float = 1.08):
    var som : AudioStreamPlayer = AudioStreamPlayer.new()
    som.stream  = _som
    som.pitch_scale = randf_range(_min_pitch, _max_pitch)
    som.volume_db = linear_to_db(_volume)
    som.finished.connect(som.queue_free)
    guardadorSom.add_child(som)
    som.play()