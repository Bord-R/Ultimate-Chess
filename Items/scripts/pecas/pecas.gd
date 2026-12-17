extends Node
class_name Pecas

enum PECAS {
	VAZIO,
	COMER_B,
	PEAO_B,
	SOLDADO_B,
	ALGOZ_B,
	TORRE_B,
	BISPO_B,
	CAVALO_B,
	BALESTRA_B,
	MAGO_B,
	BOBO_B,
	PRINC_B,
	RAINHA_B,
	REI_B,
	
	COMER_P		= -1,
	PEAO_P		= -2,
	SOLDADO_P	= -3,
	ALGOZ_P		= -4,
	TORRE_P		= -5,
	BISPO_P		= -6,
	CAVALO_P	= -7,
	BALESTRA_P	= -8,
	MAGO_P		= -9,
	BOBO_P		= -10,
	PRINC_P		= -11,
	RAINHA_P	= -12,
	REI_P		= -13
}

#imagens das Peças
const PECAS_IMAGENS : Dictionary = {

	#Peças brancas
	
	"COMERCIANTE_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Comerciante-Brancas.png"),
	"PEAO_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Peao-Brancas.png"),
	"SOLDADO_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Soldado-Brancas.png"),
	"ALGOZ_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Algoz-Brancas.png"),
	"TORRE_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Torre-Brancas.png"),
	"BISPO_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Bispo-Brancas.png"),
	"CAVALO_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Cavalo-Brancas.png"),
	"BALESTRA_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Balestra-Brancas.png"),
	"MAGO_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Mago-Brancas.png"),
	"BOBO_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Bobo-Brancas.png"),
	"PRINCIPE_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Principe-Brancas.png"),
	"RAINHA_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Rainha-Brancas.png"),
	"REI_BRANCO" : preload("res://Items/sprites/Peças/Brancas/Sprite-Rei-Brancas.png"),

	#Peças pretas

	"COMERCIANTE_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Comerciante-Pretas.png"),
	"PEAO_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Peao-Pretas.png"),
	"SOLDADO_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Soldado-Pretas.png"),
	"ALGOZ_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Algoz-Pretas.png"),
	"TORRE_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Torre-Pretas.png"),
	"BISPO_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Bispo-Pretas.png"),
	"CAVALO_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Cavalo-Pretas.png"),
	"BALESTRA_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Balestra-Pretas.png"),
	"MAGO_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Mago-Pretas.png"),
	"BOBO_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Bobo-Pretas.png"),
	"PRINCIPE_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Principe-Pretas.png"),
	"RAINHA_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Rainha-Pretas.png"),
	"REI_PRETO" : preload("res://Items/sprites/Peças/Pretas/Sprite-Rei-Pretas.png"),
}

const PONTO_IMAGE : CompressedTexture2D = preload("res://Items/sprites/Peças/Sprite-Ponto.png") 
const PONTO_MATA_IMAGE : CompressedTexture2D = preload("res://Items/sprites/Peças/Sprite-PontoKill.png")

const FONTE : FontFile = preload("res://Game/Fonts/PressStart2P-Regular.ttf")

var boboBrancoMov : PECAS = PECAS.REI_B
var boboPretoMov : PECAS = PECAS.REI_B

var ReiBrancoPos : Vector2i = Vector2i(-1, -1)
var ReiPretoPos : Vector2i = Vector2i(-1, -1)

var enPassantAlvo : Vector2i = Vector2i(-1, -1)
var enPassantPeaoPos : Vector2i = Vector2i(-1, -1)

var pecasMovidasRoque : Array[Vector2i] = []

var balestrasRecarga : Array[Vector2i] = []

func definiTabuleiro(_tabuleiro : Array) -> Array:

	_tabuleiro.append([PECAS.TORRE_B, PECAS.CAVALO_B, PECAS.BISPO_B, PECAS.RAINHA_B, PECAS.PRINC_B, PECAS.REI_B, PECAS.BISPO_B, PECAS.CAVALO_B, PECAS.TORRE_B])
	_tabuleiro.append([PECAS.COMER_B, PECAS.ALGOZ_B, PECAS.PEAO_B, PECAS.SOLDADO_B, PECAS.BOBO_B, PECAS.SOLDADO_B, PECAS.PEAO_B, PECAS.ALGOZ_B, PECAS.COMER_B])
	_tabuleiro.append([PECAS.VAZIO, PECAS.BALESTRA_B, PECAS.VAZIO, PECAS.PEAO_B, PECAS.MAGO_B, PECAS.PEAO_B, PECAS.VAZIO, PECAS.BALESTRA_B, PECAS.VAZIO])
	_tabuleiro.append([PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO])
	_tabuleiro.append([PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO])
	_tabuleiro.append([PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO])
	_tabuleiro.append([PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO, PECAS.VAZIO])
	_tabuleiro.append([PECAS.VAZIO, PECAS.BALESTRA_P, PECAS.VAZIO, PECAS.PEAO_P, PECAS.MAGO_P, PECAS.PEAO_P, PECAS.VAZIO, PECAS.BALESTRA_P, PECAS.VAZIO])
	_tabuleiro.append([PECAS.COMER_P, PECAS.ALGOZ_P, PECAS.PEAO_P, PECAS.SOLDADO_P, PECAS.BOBO_P, PECAS.SOLDADO_P, PECAS.PEAO_P, PECAS.ALGOZ_P, PECAS.COMER_P])
	_tabuleiro.append([PECAS.TORRE_P, PECAS.CAVALO_P, PECAS.BISPO_P, PECAS.REI_P, PECAS.PRINC_P, PECAS.RAINHA_P, PECAS.BISPO_P, PECAS.CAVALO_P, PECAS.TORRE_P])

	return _tabuleiro

func colocaPecas( _largura_celula : int, _cena_textura : PackedScene, _pai : Node2D, _tabuleiro : Array, _local_inicio : Vector2i, _peca_selecionada : Vector2i = Vector2i(-1, -1), _inverter_visao : bool = false, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10):
	for _filho in _pai.get_children():
		_filho.queue_free()
	
	for x in _largura_tabuleiro:
		for y in _altura_tabuleiro:
			var _espaco : Sprite2D = _cena_textura.instantiate()
			_pai.add_child(_espaco)

			var xVisao : int = _largura_tabuleiro -1 -x if _inverter_visao else x
			var yVisao : int = _altura_tabuleiro -1 -y if _inverter_visao else y

			_espaco.global_position = _local_inicio + Vector2i(int(xVisao * _largura_celula + (float(_largura_celula)/2)), int(-yVisao * _largura_celula - (float(_largura_celula)/2)))
			_espaco.hframes = 2
			_espaco.frame = 1 if Vector2i(y, x) == _peca_selecionada else 0
			_espaco.scale = Vector2(0.75, 0.75)

			if Vector2i(y, x) == _peca_selecionada and _tabuleiro[y][x] != PECAS.VAZIO: mostrarNomePeca(_tabuleiro[y][x], _espaco.global_position, _largura_celula, _pai)

			match _tabuleiro[y][x]:
				PECAS.REI_P: _espaco.texture = PECAS_IMAGENS.REI_PRETO
				PECAS.RAINHA_P: _espaco.texture = PECAS_IMAGENS.RAINHA_PRETO
				PECAS.PRINC_P: _espaco.texture = PECAS_IMAGENS.PRINCIPE_PRETO
				PECAS.BOBO_P: _espaco.texture = PECAS_IMAGENS.BOBO_PRETO
				PECAS.MAGO_P: _espaco.texture = PECAS_IMAGENS.MAGO_PRETO
				PECAS.BALESTRA_P: _espaco.texture = PECAS_IMAGENS.BALESTRA_PRETO
				PECAS.CAVALO_P: _espaco.texture = PECAS_IMAGENS.CAVALO_PRETO
				PECAS.BISPO_P: _espaco.texture = PECAS_IMAGENS.BISPO_PRETO
				PECAS.TORRE_P: _espaco.texture = PECAS_IMAGENS.TORRE_PRETO
				PECAS.ALGOZ_P: _espaco.texture = PECAS_IMAGENS.ALGOZ_PRETO
				PECAS.SOLDADO_P: _espaco.texture = PECAS_IMAGENS.SOLDADO_PRETO
				PECAS.PEAO_P: _espaco.texture = PECAS_IMAGENS.PEAO_PRETO
				PECAS.COMER_P: _espaco.texture = PECAS_IMAGENS.COMERCIANTE_PRETO
				PECAS.VAZIO: _espaco.texture = null
				PECAS.REI_B: _espaco.texture = PECAS_IMAGENS.REI_BRANCO
				PECAS.RAINHA_B: _espaco.texture = PECAS_IMAGENS.RAINHA_BRANCO
				PECAS.PRINC_B: _espaco.texture = PECAS_IMAGENS.PRINCIPE_BRANCO
				PECAS.BOBO_B: _espaco.texture = PECAS_IMAGENS.BOBO_BRANCO
				PECAS.MAGO_B: _espaco.texture = PECAS_IMAGENS.MAGO_BRANCO
				PECAS.BALESTRA_B: _espaco.texture = PECAS_IMAGENS.BALESTRA_BRANCO
				PECAS.CAVALO_B: _espaco.texture = PECAS_IMAGENS.CAVALO_BRANCO
				PECAS.BISPO_B: _espaco.texture = PECAS_IMAGENS.BISPO_BRANCO
				PECAS.TORRE_B: _espaco.texture = PECAS_IMAGENS.TORRE_BRANCO
				PECAS.ALGOZ_B: _espaco.texture = PECAS_IMAGENS.ALGOZ_BRANCO
				PECAS.SOLDADO_B: _espaco.texture = PECAS_IMAGENS.SOLDADO_BRANCO
				PECAS.PEAO_B: _espaco.texture = PECAS_IMAGENS.PEAO_BRANCO
				PECAS.COMER_B: _espaco.texture = PECAS_IMAGENS.COMERCIANTE_BRANCO				

func removePontos(_pai : Node2D):
	for _filhos in _pai.get_children():
		_filhos.queue_free()

func pegaMovimentos(_tabuleiro : Array, _posicao: Vector2, _brancas : bool, _comerciantes_morrer : Array[Vector2i] = [], _comerciantes_sem_passo : Array[Vector2i] = [], _verificando_ataque : bool = false) -> Array:

	var tipoMov : PECAS = abs(_tabuleiro[_posicao.x][_posicao.y])

	if pertoDoMago(_posicao, _tabuleiro): return []

	var bobo : bool = tipoMov == PECAS.BOBO_B
	
	if bobo:
		tipoMov = abs(boboBrancoMov) if _brancas else abs(boboPretoMov)

	match tipoMov:
		PECAS.COMER_B:		return pegaMovComerciante(_posicao, _tabuleiro, _brancas,  _comerciantes_sem_passo, bobo)
		PECAS.PEAO_B:		return pegaMovPeao(_posicao,  _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.SOLDADO_B:	return pegaMovSoldado(_posicao, _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.ALGOZ_B:		return pegaMovAlgoz(_posicao, _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.TORRE_B:		return pegaMovTorre(_posicao,  _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.BISPO_B:		return pegaMovBispo(_posicao, _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.CAVALO_B: 	return pegaMovCavalo(_posicao,  _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.BALESTRA_B:	return pegaMovBalestra(_posicao, _tabuleiro, _brancas, _comerciantes_morrer, bobo)
		PECAS.MAGO_B: 		return pegaMovMago(_posicao, _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.PRINC_B:		return pegaMovPrincipe(_posicao, _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.RAINHA_B: 	return pegaMovRainha(_posicao, _tabuleiro, _brancas, _comerciantes_morrer)
		PECAS.REI_B:		return pegaMovRei(_posicao, _tabuleiro, _brancas, _comerciantes_morrer, _verificando_ataque)
	return []

func pecaMorreu(_peca_morta : Pecas.PECAS, _peca_matou : Pecas.PECAS, _tabuleiro : Array, _posicao : Vector2i, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]):
	if abs(_peca_morta) == PECAS.COMER_B:
		_comerciantes_morrer.erase(_posicao)

	if abs(_peca_morta) == PECAS.BALESTRA_B:
		balestrasRecarga.erase(_posicao)

	if abs(_peca_matou) == PECAS.BOBO_B:
		if abs(_peca_morta) == PECAS.BOBO_B: return

		if _peca_matou == PECAS.BOBO_B: boboBrancoMov = abs(_peca_morta)
		elif _peca_matou == PECAS.BOBO_P: boboPretoMov = abs(_peca_morta)

###MOVIMENTOS

func pegaMovTorre(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoes : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	
	for i in direcoes:
		var pos = _posicao
		pos += i
		while validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			elif verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer):
				movimentos.append(pos)
				break
			else: break
			pos += i
	return movimentos

func pegaMovBispo(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoes : Array = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
	
	for i in direcoes:
		var pos = _posicao
		pos += i
		while validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			elif verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer):
				movimentos.append(pos)
				break
			else: break
			pos += i
	return movimentos

func pegaMovRainha(_posicao : Vector2i,  _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoes : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
	
	for i in direcoes:
		var pos = _posicao
		pos += i
		while validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			elif verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer):
				movimentos.append(pos)
				break
			else: break
			pos += i
	return movimentos

func pegaMovRei(_posicao : Vector2i,  _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i], _verificando_ataque : bool) -> Array:
	var movimentos : Array = []
	var direcoes : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
	
	for i in direcoes:
		var pos = _posicao + i
		if validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			elif verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer): movimentos.append(pos)

	var reiLeal : bool = abs(_tabuleiro[_posicao.x][_posicao.y]) == PECAS.REI_B

	if reiLeal and not _verificando_ataque and not (_posicao in pecasMovidasRoque):
		if not emXeque(_posicao, _vez_brancas, _tabuleiro, _comerciantes_morrer):
			var linha : int = _posicao.x
			var torreEsperada : PECAS = PECAS.TORRE_B if _vez_brancas else PECAS.TORRE_P

			for _coluna_torre in [0, 8]:
				var posTorre : Vector2i = Vector2i(linha, _coluna_torre)

				if _tabuleiro[linha][_coluna_torre] == torreEsperada and not (posTorre in pecasMovidasRoque) and not pertoDoMago(posTorre, _tabuleiro):
					var direcao : int = -1 if _coluna_torre < _posicao.y else 1
					var caminhoLivre : bool = true

					for _y in range(_posicao.y + direcao, _coluna_torre, direcao):
						if _tabuleiro[linha][_y] != PECAS.VAZIO:
							caminhoLivre = false
							break
					
					if caminhoLivre:
						var possoRoque : bool = true

						for _dist in [1, 2]:
							var casaTeste : Vector2i = Vector2i(linha, _posicao.y + (direcao * _dist))
							var tabuleiroSimulado : Array = _tabuleiro.duplicate(true)

							tabuleiroSimulado[casaTeste.x][casaTeste.y] = _tabuleiro[_posicao.x][_posicao.y]
							tabuleiroSimulado[_posicao.x][_posicao.y] = PECAS.VAZIO

							if emXeque(casaTeste, _vez_brancas, tabuleiroSimulado, _comerciantes_morrer):
								possoRoque = false
								break

						if possoRoque:
							movimentos.append(Vector2i(linha, _posicao.y + (direcao * 2)))						
				
	return movimentos

func pegaMovPrincipe(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoesHV : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	var direcoesDiagonais : Array = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
	
	for i in direcoesHV:
		var pos = _posicao 
		pos += i
		if validaPosicaoPeca(pos):
			if verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer): movimentos.append(pos)
		while validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			else: break
			pos += i

	for i in direcoesDiagonais:
		var pos = _posicao 
		pos += i
		if validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			if verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer): movimentos.append(pos)

	return movimentos

func pegaMovAlgoz(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoesHV : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	var direcoesDiagonais : Array = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]

	for i in direcoesHV:
		var pos = _posicao + i
		if validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)

	for i in direcoesDiagonais:
		for j in range(1, 3):
			var pos = _posicao + (i * j)
			if validaPosicaoPeca(pos):
				if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
				elif verificaOponente(pos, _tabuleiro, _vez_brancas, j == 2 and not verificaEspacoVazio(_posicao + i, _tabuleiro), PECAS.REI_B, _comerciantes_morrer):
						movimentos.append(pos)
				elif j == 1: break

	return movimentos

func pegaMovCavalo(_posicao : Vector2i,  _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoes : Array = [Vector2i(2, 1), Vector2i(2, -1), Vector2i(1, 2), Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(-2, -1), Vector2i(1, -2), Vector2i(-1, -2)]
	
	for i in direcoes:
		var pos = _posicao + i
		if validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			elif verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer): movimentos.append(pos)
	return movimentos

func pegaMovSoldado(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcao : Vector2i = Vector2i(1, 0) if _vez_brancas else Vector2i(-1, 0)
	var dirOponente : Array[Vector2i] = [direcao, Vector2i(direcao.x, -1), Vector2i(direcao.x, 1), Vector2i(0, 1), Vector2i(0, -1)]

	var maxPassos : int = 3 if possuiAvancoReal(_posicao, _tabuleiro, _vez_brancas) else 1

	for i in range(1, maxPassos + 1):
		var posAvanco = _posicao + (direcao * i)
		if validaPosicaoPeca(posAvanco) and verificaEspacoVazio(posAvanco, _tabuleiro): movimentos.append(posAvanco)
		else: break

	for i in dirOponente:
			var pos = _posicao + i
			if validaPosicaoPeca(pos):
				if verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer):
					movimentos.append(pos)

	for _lado in [1, -1]:
		var posDiagonal : Vector2i = _posicao + Vector2i(direcao.x, _lado)
		if validaPosicaoPeca(posDiagonal):
			if posDiagonal == enPassantAlvo: movimentos.append(posDiagonal)

	return movimentos

func pegaMovPeao(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcao : Vector2i = Vector2i.ZERO
	var PrimeiraJogada : bool = false

	if _vez_brancas: direcao = Vector2i(1, 0)
	else: direcao = Vector2i(-1, 0)

	if _vez_brancas and (_posicao.x == 2 or _posicao.x == 1) or !_vez_brancas and (_posicao.x == 7 or _posicao.x == 8): PrimeiraJogada = true

	var pos = _posicao + direcao
	if validaPosicaoPeca(pos) and verificaEspacoVazio(pos, _tabuleiro):
		movimentos.append(pos)
		
		var pos2 : Vector2i = _posicao + direcao * 2
		if (PrimeiraJogada or possuiAvancoReal(_posicao, _tabuleiro, _vez_brancas)) and validaPosicaoPeca(pos2) and verificaEspacoVazio(pos2, _tabuleiro):
			movimentos.append(pos2)

	for _lado in [1, -1]:
		var posDiagonal : Vector2i = _posicao + Vector2i(direcao.x, _lado)
		if validaPosicaoPeca(posDiagonal):
			if verificaOponente(posDiagonal, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer): movimentos.append(posDiagonal)
			elif posDiagonal == enPassantAlvo: movimentos.append(posDiagonal)

	return movimentos

func pegaMovComerciante(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_sem_passo : Array[Vector2i], _perdeu_alcance_longo : bool = false) -> Array:
	var movimentos : Array = []

	var direcoes : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]

	for i in direcoes:
		var pos = _posicao + i
		if validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)

	if _perdeu_alcance_longo or (_posicao in _comerciantes_sem_passo):
			return movimentos

	var posicaoIntermediaria : Vector2i = (Vector2i(1, 0) if _vez_brancas else Vector2i(-1, 0))
	var maiorPos : Vector2i = _posicao + ((posicaoIntermediaria) * 2)

	posicaoIntermediaria += _posicao

	if validaPosicaoPeca(maiorPos) and validaPosicaoPeca(posicaoIntermediaria):
		if verificaEspacoVazio(maiorPos, _tabuleiro) and verificaEspacoVazio(posicaoIntermediaria, _tabuleiro):
			movimentos.append(maiorPos)

	return movimentos	

func pegaMovMago(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i]) -> Array:
	var movimentos : Array = []
	var direcoesHV : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	var direcoesDiagonais : Array = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]

	for i in direcoesHV:
		var pos = _posicao + i
		if validaPosicaoPeca(pos):
			if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
			elif verificaOponente(pos, _tabuleiro, _vez_brancas, true, PECAS.REI_B, _comerciantes_morrer, true): movimentos.append(pos)

	for i in direcoesDiagonais:
		for j in range(1, 4):
			var pos = _posicao + (i * j)
			if validaPosicaoPeca(pos):
				if verificaEspacoVazio(pos, _tabuleiro): movimentos.append(pos)
				else: break

	return movimentos

func pegaMovBalestra(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i], _bobo : bool = false) -> Array:
	var movimentos : Array = []
	var direcoesHV : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	var direcoesAtaque : Array = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]

	for i in direcoesHV:
		for j in range(1, 3):
			var pos : Vector2i = _posicao + (i * j)
			if validaPosicaoPeca(pos):
				if verificaEspacoVazio(pos, _tabuleiro):
					movimentos.append(pos)
				else: break
			else: break
	
	if _bobo or (_posicao in balestrasRecarga):
		return movimentos

	for i in direcoesAtaque:
		for j in range(1, 4):
			var pos = _posicao + (i * j)
			if validaPosicaoPeca(pos):
				if not verificaEspacoVazio(pos, _tabuleiro): 
					if verificaOponente(pos, _tabuleiro, _vez_brancas, false, PECAS.VAZIO, _comerciantes_morrer): 
						movimentos.append(pos)
					break

	return movimentos

###ESPECIAIS

func possuiAvancoReal(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas) -> bool:
	var direcoes : Array[Vector2i] = [Vector2i.DOWN, Vector2i.UP]

	for _dir in direcoes:
		var pos : Vector2i = _posicao + _dir
		if validaPosicaoPeca(pos):
			var peca : PECAS = _tabuleiro[pos.x][pos.y]
			var aliada : bool = (peca > 0) if _vez_brancas else (peca < 0)

			if aliada and (abs(peca) in [PECAS.RAINHA_B, PECAS.PRINC_B, PECAS.REI_B]):
				return true
	return false

func adjacenteAMagoInimigo(_posicao : Vector2i, _tabuleiro : Array) -> bool:
	var peca : PECAS = _tabuleiro[_posicao.x][_posicao.y]
	if peca == PECAS.VAZIO: return false
	var posicoes : Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]

	for i in posicoes:
		var pos : Vector2i = _posicao + i

		if validaPosicaoPeca(pos):
			if (peca < 0 and _tabuleiro[pos.x][pos.y] == PECAS.MAGO_B) or (peca < 0 and _tabuleiro[pos.x][pos.y] == PECAS.BOBO_B and boboBrancoMov == PECAS.MAGO_B):
				return true

			elif (peca > 0 and _tabuleiro[pos.x][pos.y] == PECAS.MAGO_P) or (peca > 0 and _tabuleiro[pos.x][pos.y] == PECAS.BOBO_P and boboPretoMov == PECAS.MAGO_B):
				return true

	return false

func protecaoClero(_posicao : Vector2i, _tabuleiro : Array) -> bool:
	var peca : PECAS = _tabuleiro[_posicao.x][_posicao.y]
	if peca == PECAS.VAZIO: return false
	var branca : bool = peca > 0
	var posicoes : Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]

	for i in posicoes:
		var pos : Vector2i = _posicao + i

		if validaPosicaoPeca(pos):
			var casa : PECAS = _tabuleiro[pos.x][pos.y]

			if (branca and casa == PECAS.BISPO_B) or (not branca and casa == PECAS.BISPO_P):
				if not adjacenteAMagoInimigo(pos, _tabuleiro):
					return true

	return false

func pertoDoMago(_posicao : Vector2i, _tabuleiro : Array) ->bool:
	var peca : PECAS = _tabuleiro[_posicao.x][_posicao.y]
	if abs(peca) == PECAS.MAGO_B or (peca == PECAS.BOBO_B and boboBrancoMov == PECAS.MAGO_B) or (peca == PECAS.BOBO_P and boboPretoMov == PECAS.MAGO_B): return false
	
	if protecaoClero(_posicao, _tabuleiro):
		return false
	
	return adjacenteAMagoInimigo(_posicao, _tabuleiro)
	
func boboConfessaAoRei(_tabuleiro : Array, _largura_celula : int, _cena_textura : PackedScene, _pai : Node2D, _local_inicio : Vector2i, _inverter_visao : bool):
	if abs(boboBrancoMov) in [PECAS.COMER_B, PECAS.BALESTRA_B]:
		var boboBrancoPos : Vector2i = encontraPeca(PECAS.BOBO_B,_tabuleiro)
		var reiBrancoPos : Vector2i = encontraPeca(PECAS.REI_B, _tabuleiro)

		if abs(boboBrancoPos.x - reiBrancoPos.x) <= 1 and abs(boboBrancoPos.y - reiBrancoPos.y) <= 1:
			_tabuleiro[boboBrancoPos.x][boboBrancoPos.y] = PECAS.BISPO_B
			boboBrancoMov = PECAS.VAZIO
			colocaPecas(_largura_celula, _cena_textura, _pai, _tabuleiro, _local_inicio, Vector2i(-1, -1), _inverter_visao)

	if abs(boboPretoMov) in [PECAS.COMER_B, PECAS.BALESTRA_B]:
		var boboPretoPos : Vector2i = encontraPeca(PECAS.BOBO_P, _tabuleiro)
		var reiPretoPos : Vector2i = encontraPeca(PECAS.REI_P, _tabuleiro)

		if abs(boboPretoPos.x - reiPretoPos.x) <= 1 and abs(boboPretoPos.y - reiPretoPos.y) <= 1:
			_tabuleiro[boboPretoPos.x][boboPretoPos.y] = PECAS.BISPO_P
			boboPretoMov = PECAS.VAZIO
			colocaPecas( _largura_celula, _cena_textura, _pai, _tabuleiro, _local_inicio, Vector2i(-1, -1), _inverter_visao)
	
func encontraPeca(_peca : PECAS, _tabuleiro : Array, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10) -> Vector2i:
	for x in range(_altura_tabuleiro):
		for y in range(_largura_tabuleiro):
			if _tabuleiro[x][y] == _peca: return Vector2i(x, y)

	return Vector2i(-1, -1)

###VALIDAÇÕES

func validaPosicaoPeca(_posicao : Vector2i, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10) -> bool:
	if _posicao.x >= 0 and _posicao.x < _altura_tabuleiro and _posicao.y >= 0 and _posicao.y < _largura_tabuleiro: return true
	return false

func verificaEspacoVazio(_posicao : Vector2i, _tabuleiro : Array) -> bool:
	if _tabuleiro[_posicao.x][_posicao.y] == PECAS.VAZIO: return true
	return false

func verificaOponente(_posicao : Vector2i, _tabuleiro : Array, _vez_brancas : bool, _verifica_peca : bool = false, _peca : PECAS = PECAS.VAZIO, _comerciantes_morrer : Array[Vector2i] = [], _ignora_area_mago : bool = false) -> bool:
	if not _ignora_area_mago and pertoDoMago(_posicao, _tabuleiro): return false
	
	if abs(_tabuleiro[_posicao.x][_posicao.y]) == PECAS.COMER_B and not (_posicao in _comerciantes_morrer): return false

	if _verifica_peca:
		if  _vez_brancas and _tabuleiro[_posicao.x][_posicao.y] == -_peca or not _vez_brancas and _tabuleiro[_posicao.x][_posicao.y] == _peca: return false

	if (_vez_brancas and _tabuleiro[_posicao.x][_posicao.y] < 0 or not _vez_brancas and _tabuleiro[_posicao.x][_posicao.y] > 0): return true
		
	return false

###VISUAL

func mostrarPecas(_ponto_inicial : Vector2, _tabuleiro : Array, _largura_celula : int, _pos_comerciante : Vector2i, _vez_brancas : bool,  _cena_textura : PackedScene, _pai : Node2D, _inverter_visao : bool, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10):
	var posicoes : Array[Vector2i] = []
	var ponto : PECAS = PECAS.VAZIO
	var aliada : bool = false
	var posPeca : Vector2i = Vector2i(-1, -1) 

	for x in range(_altura_tabuleiro):
		for y in range(_largura_tabuleiro):
			ponto = _tabuleiro[x][y]
			posPeca = Vector2i(x, y)
			if posPeca == _pos_comerciante or abs(ponto) == PECAS.COMER_B: continue
			aliada = (ponto > 0) if  _vez_brancas else (ponto < 0)
			if aliada:
				posicoes.append(posPeca)

	if not posicoes.is_empty(): mostrarMovimentos(_ponto_inicial + Vector2(0.0, 8.0), posicoes, _largura_celula, _cena_textura, _pai, _tabuleiro, _inverter_visao)

func mostrarMovimentos(_ponto_inicial : Vector2, _movimentacao : Array, _largura_celula : int, _cena_textura : PackedScene, _pai : Node2D, _tabuleiro : Array, _inverter_visao : bool = false, _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10):
	for i in _movimentacao:
		var _ponto = _cena_textura.instantiate()
		_pai.add_child(_ponto)
		_ponto.texture = PONTO_IMAGE if verificaEspacoVazio(i, _tabuleiro) and i != enPassantAlvo else PONTO_MATA_IMAGE
		var xVisao : int = _altura_tabuleiro -1 -i.x if _inverter_visao else i.x
		var yVisao : int = _largura_tabuleiro -1 -i.y if _inverter_visao else i.y
		_ponto.global_position = Vector2i(int(_ponto_inicial.x + yVisao * _largura_celula + (float(_largura_celula) / 2)), int(_ponto_inicial.y + -xVisao * _largura_celula - (float(_largura_celula) / 2)))

func mostrarNomePeca(_peca : Pecas.PECAS, _pos_peca : Vector2, _largura_celula : int, _pai : Node2D):
	var nomePeca : Label = Label.new()
	_pai.add_child(nomePeca)

	nomePeca.text = achaNomePeca(_peca)
	nomePeca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nomePeca.z_index = 5

	var definicoesTexto : LabelSettings = LabelSettings.new()
	definicoesTexto.font = FONTE
	definicoesTexto.font_size = 10
	definicoesTexto.outline_color = Color.BLACK
	definicoesTexto.outline_size = 5
	nomePeca.label_settings = definicoesTexto
	definicoesTexto = null

	nomePeca.reset_size()
	nomePeca.global_position = _pos_peca - Vector2(nomePeca.size.x/2.0, (_largura_celula * 0.5) + nomePeca.size.y)

func achaNomePeca(_peca : Pecas.PECAS) -> String:
	if abs(_peca) == PECAS.BOBO_B:

		var movAtual : Pecas.PECAS = boboBrancoMov if _peca == PECAS.BOBO_B else boboPretoMov
		if abs(movAtual) in [PECAS.COMER_B, PECAS.BALESTRA_B]: return "Bobo (Arrependido)"
		return "Bobo (" + achaNomePeca(movAtual) + ")" 

	match abs(_peca):
		PECAS.COMER_B: return "Comerciante"
		PECAS.PEAO_B: return "Peão"
		PECAS.SOLDADO_B: return "Soldado"
		PECAS.TORRE_B: return "Torre"
		PECAS.BISPO_B: return "Bispo"
		PECAS.CAVALO_B: return "Cavalo"
		PECAS.ALGOZ_B: return "Algoz"
		PECAS.BALESTRA_B: return "Balestra"
		PECAS.MAGO_B: return "Mago"
		PECAS.PRINC_B: return "Príncipe"
		PECAS.RAINHA_B: return "Rainha"
		PECAS.REI_B: return "Rei"

	return ""

func emXeque(_posicao_rei : Vector2i, _vez_brancas : bool, _tabuleiro : Array, _comerciantes_morrer : Array[Vector2i] = [], _largura_tabuleiro : int = 9, _altura_tabuleiro : int = 10) -> bool:
	if _posicao_rei == Vector2i(-1, -1) or pertoDoMago(_posicao_rei, _tabuleiro): return false

	for x in range(_altura_tabuleiro):
		for y in range(_largura_tabuleiro):
			var peca : PECAS = _tabuleiro[x][y]
			if peca == PECAS.VAZIO: continue
			var pecaInimiga : bool = (peca < 0) if _vez_brancas else (peca > 0)
			if pecaInimiga:
				var movInimigo : Array = pegaMovimentos(_tabuleiro, Vector2i(x, y), not _vez_brancas, _comerciantes_morrer, [], true)
				if _posicao_rei in movInimigo: return true

	return false
