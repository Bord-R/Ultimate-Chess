extends CanvasLayer

signal mudouVez(_brancas : bool)
signal pecaMorreu(_peca_morta : Pecas.PECAS, _peca_matou : Pecas.PECAS, _tabuleiro : Array, _posicao : Vector2i, _vez_brancas : bool, _comerciantes_morrer : Array[Vector2i])
signal comercianteTroca(_ponto_inicial : Vector2, _tabuleiro : Array, _largura_celula : int, _pos_comerciante : Vector2i, _vez_brancas : bool,  _cena_textura : PackedScene, _pai : Node2D, _inverter_visao : bool)

enum ESTADO_JOGO {JOGANDO, PROMOVENDO, TROCANDO, FIM_DE_JOGO}

#dados das peças
@export var PecasData : Pecas = null

#efeitos
@export var EfeitosPecas : Efeitos = null

#gerador de sons
@export var SonsPeca : Sons = null

#Tabuleiro do jogo
@export var Tabuleiro : Sprite2D = null
@export var MolduraTabuleiro : Sprite2D = null
@export var PontoInicio : Marker2D = null

#onde as peças ficaram
@export var PecasTabuleiro : Node2D = null

#local onde ficará os pontos de movimentação das peças
@export var Pontos : Node2D = null

#promoções para o soldado e para o peão
@export var Promo : Promocoes = null

#cena base para peças e pontos
@export var TexturaCena : PackedScene = null

#Status
@export var StatusBrancas : StatusPlayer = null
@export var StatusPretas : StatusPlayer = null

@export var vitoriaTela : Vitoria = null

#posição
@export var posicao : Label = null

const ALTURA_TABULEIRO : int = 10

const LARGURA_TABULEIRO : int = 9

#largura de cada célula
const LARGURA_CELULA : int = 64

#pecaSelecionadaAtiva atual do jogo
var estadoAtual : ESTADO_JOGO = ESTADO_JOGO.JOGANDO

#local onde vou guardar os dados das peças
var tabuleiroMatriz : Array[Array] = []

#vez das brancas
var brancas : bool = true

#pecaSelecionadaAtiva da peça
	#pecaSelecionadaAtiva = falso, peça selecionado movimento
	#esado = verdadeiro, peça confirma o movimento
var pecaSelecionadaAtiva : bool = false

#possiveis movimentos que a peça pode ter
var movimentos : Array = []

#pega a posição da peça selecionada
var pecaSelecionada : Vector2i = Vector2i.ZERO

#promoção do peão ou do soldado
var promocao : Vector2i = Vector2i(-1, -1)

#se comerciante pode trocar
var podeComercianteTrocar : bool = false

#posição do comerciante que chegou ao topo
var posComercianteFinalista : Vector2i = Vector2i(-1, -1)

#comerciantes que não são mais imortais
var comerciantesQuePodemMorrer : Array[Vector2i] = []

#comerciantes que perderam o passo extra
var comerciantesSemPasso : Array[Vector2i] = []

var inverterVisao : bool = false

func _ready() -> void:
	inverterVisao = rede and rede.modoOnline and not rede.brancasPlayer
	if inverterVisao: Tabuleiro.flip_v = true

	MolduraTabuleiro.frame = 0 if inverterVisao else 1

	mudouVez.connect(StatusBrancas.mostraAVez)
	mudouVez.connect(StatusPretas.mostraAVez)
	pecaMorreu.connect(PecasData.pecaMorreu)
	pecaMorreu.connect(StatusBrancas.mostrarPecasCapturadas)
	pecaMorreu.connect(StatusPretas.mostrarPecasCapturadas)
	Promo.pecaEscolhida.connect(aplicandoPromoPeca)
	mudouVez.emit(brancas)
	comercianteTroca.connect(PecasData.mostrarPecas)

	PecasData.definiTabuleiro(tabuleiroMatriz) 
	atualizaReisPos()
	atualizandoEfeitos()
	PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)
	
func _input(_event: InputEvent) -> void:

	if not Tabuleiro.get_rect().has_point(Tabuleiro.get_local_mouse_position()): return

	var posX : int = snapped(PontoInicio.get_local_mouse_position().x, 0) / LARGURA_CELULA
	var posY : int = abs(snapped(PontoInicio.get_local_mouse_position().y, 0) / LARGURA_CELULA)
	
	if inverterVisao:
		posX = LARGURA_TABULEIRO -1 - posX
		posY = ALTURA_TABULEIRO -1 - posY

	if posicao: posicao.text = "(" + char(65 + posX) + ", " + str(posY + 1) + ")"

	if rede != null and rede.modoOnline and brancas != rede.brancasPlayer: return
	if _event is InputEventMouseButton and _event.pressed:
		if _event.button_index == MOUSE_BUTTON_LEFT:
			if estadoAtual == ESTADO_JOGO.PROMOVENDO or estadoAtual == ESTADO_JOGO.FIM_DE_JOGO: return
			
			match estadoAtual:

				ESTADO_JOGO.TROCANDO:
					trocandoComercianteLugar(posY, posX)
				
				ESTADO_JOGO.JOGANDO:
					if not pecaSelecionadaAtiva and (brancas and tabuleiroMatriz[posY][posX] > 0 or !brancas and tabuleiroMatriz[posY][posX] < 0):
						pecaSelecionada = Vector2i(posY, posX)
						pecaSelecionadaAtiva = true
						PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, pecaSelecionada, inverterVisao)
						apresentarOpcoes()
					
					elif pecaSelecionadaAtiva:
						definirMovimentos(posY, posX)
						if not podeComercianteTrocar: PecasData.removePontos(Pontos)
						pecaSelecionadaAtiva = false
						pecaSelecionada = Vector2i(-1, -1)
						if estadoAtual == ESTADO_JOGO.JOGANDO: PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)

func definirMovimentos(_pos_y : int, _pos_x : int):
	for i : Vector2i in movimentos:
		if i.x == _pos_y and i.y == _pos_x:
			var destino : Vector2i = Vector2i(_pos_y, _pos_x)
			var pecaMovida : Pecas.PECAS = tabuleiroMatriz[pecaSelecionada.x][pecaSelecionada.y]
			var pecaAlvo : Pecas.PECAS = tabuleiroMatriz[_pos_y][_pos_x]

			liberarBalestras()

			var balestraAtirou : bool = abs(pecaMovida) == PecasData.PECAS.BALESTRA_B and pecaAlvo != PecasData.PECAS.VAZIO
			
			if balestraAtirou:
				pecaMorreu.emit(pecaAlvo, pecaMovida, tabuleiroMatriz, destino, brancas, comerciantesQuePodemMorrer)
				tabuleiroMatriz[_pos_y][_pos_x] = PecasData.PECAS.VAZIO
				if not (pecaSelecionada in PecasData.balestrasRecarga):
					PecasData.balestrasRecarga.append(pecaSelecionada)
				EfeitosPecas.disparaFlecha(pecaSelecionada, destino, 0.25, brancas, LARGURA_CELULA, PontoInicio.global_position, inverterVisao)
			
			else:
				if pecaAlvo != PecasData.PECAS.VAZIO:
					pecaMorreu.emit(pecaAlvo, pecaMovida, tabuleiroMatriz, destino, brancas, comerciantesQuePodemMorrer)

				elif abs(pecaMovida) in [PecasData.PECAS.PEAO_B, PecasData.PECAS.SOLDADO_B] and destino == PecasData.enPassantAlvo:
					var pecaEnPassant : Pecas.PECAS = tabuleiroMatriz[PecasData.enPassantPeaoPos.x][PecasData.enPassantPeaoPos.y]
					
					pecaMorreu.emit(pecaEnPassant, pecaMovida, tabuleiroMatriz, PecasData.enPassantPeaoPos, brancas, comerciantesQuePodemMorrer)
					tabuleiroMatriz[PecasData.enPassantPeaoPos.x][PecasData.enPassantPeaoPos.y] = PecasData.PECAS.VAZIO

				tabuleiroMatriz[_pos_y][_pos_x] = pecaMovida
				tabuleiroMatriz[pecaSelecionada.x][ pecaSelecionada.y] = PecasData.PECAS.VAZIO

				if abs(pecaMovida) == PecasData.PECAS.REI_B and abs(_pos_x - pecaSelecionada.y) == 2:
					var colunaTorreOrigem : int = 0 if _pos_x < pecaSelecionada.y else 8
					var colunaTorreDestino : int = pecaSelecionada.y - 1 if _pos_x < pecaSelecionada.y else pecaSelecionada.y + 1
					
					tabuleiroMatriz[_pos_y][colunaTorreDestino] = tabuleiroMatriz[_pos_y][colunaTorreOrigem]
					tabuleiroMatriz[_pos_y][colunaTorreOrigem] = PecasData.PECAS.VAZIO

					PecasData.pecasMovidasRoque.append(Vector2i(_pos_y, colunaTorreDestino))

				if pecaSelecionada in PecasData.balestrasRecarga:
					PecasData.balestrasRecarga.erase(pecaSelecionada)
					PecasData.balestrasRecarga.append(destino)

				if not (destino in PecasData.pecasMovidasRoque):
					PecasData.pecasMovidasRoque.append(destino)

			PecasData.enPassantAlvo = Vector2i(-1, -1)
			PecasData.enPassantPeaoPos = Vector2i(-1, -1)

			if abs(pecaMovida) in [PecasData.PECAS.PEAO_B, PecasData.PECAS.SOLDADO_B]:
				if abs(_pos_y - pecaSelecionada.x) >= 2:
					var dir : int = 1 if brancas else -1
					PecasData.enPassantAlvo = Vector2i(_pos_y - dir, _pos_x)
					PecasData.enPassantPeaoPos = destino

			if pecaSelecionada in comerciantesQuePodemMorrer:
				comerciantesQuePodemMorrer.erase(pecaSelecionada)
				comerciantesQuePodemMorrer.append(Vector2i(_pos_y, _pos_x))

			if pecaSelecionada in comerciantesSemPasso:
				comerciantesSemPasso.erase(pecaSelecionada)
				comerciantesSemPasso.append(Vector2i(_pos_y, _pos_x))

			match pecaMovida:
				PecasData.PECAS.PEAO_B, PecasData.PECAS.PEAO_P:
					if brancas and i.x == ALTURA_TABULEIRO -1:
						promovendo(i)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.PEAO_B, brancas)
							Promo.rodaAnim("promo_peao")

					if not brancas and i.x == 0:
						promovendo(i)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.PEAO_P, brancas)
							Promo.rodaAnim("promo_peao")

				PecasData.PECAS.SOLDADO_B, PecasData.PECAS.SOLDADO_P:
					if brancas and i.x ==  ALTURA_TABULEIRO -1:
						promovendo(i)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.SOLDADO_B, brancas)
							Promo.rodaAnim("promo_soldado")

					if not brancas and i.x == 0:
						promovendo(i)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.SOLDADO_P, brancas)
							Promo.rodaAnim("promo_soldado")

				PecasData.PECAS.COMER_B, PecasData.PECAS.COMER_P:
					if (i.x ==  ALTURA_TABULEIRO -1 if brancas else i.x == 0):
						if rede.modoOnline and brancas == rede.brancasPlayer:
							movimentoRemoto.rpc(pecaSelecionada, Vector2i(_pos_y, _pos_x))
						PecasData.removePontos(Pontos)
						posComercianteFinalista = Vector2i(_pos_y, _pos_x)
						estadoAtual = ESTADO_JOGO.TROCANDO
						podeComercianteTrocar = true
						atualizaReisPos()
						atualizandoEfeitos()
						PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							comercianteTroca.emit(PontoInicio.global_position, tabuleiroMatriz, LARGURA_CELULA, posComercianteFinalista, brancas, TexturaCena, Pontos, inverterVisao)

						return
						
					elif (i.x > 4 if brancas else i.x < 5):
						if not Vector2i(_pos_y, _pos_x) in comerciantesQuePodemMorrer: 
							comerciantesQuePodemMorrer.append(Vector2i(_pos_y, _pos_x))

			if rede.modoOnline and brancas == rede.brancasPlayer:
				movimentoRemoto.rpc(pecaSelecionada, Vector2i(_pos_y, _pos_x))
			brancas = not brancas
			mudouVez.emit(brancas)
			PecasData.boboConfessaAoRei(tabuleiroMatriz, LARGURA_CELULA, TexturaCena, PecasTabuleiro, PontoInicio.global_position, inverterVisao)
			PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)
			atualizaReisPos()
			atualizandoEfeitos()
			if estadoAtual == ESTADO_JOGO.JOGANDO: verificaFimDeJogo()
			SonsPeca.geraSom(Sons.SONS.PECA_MOVIDA, 5)
			break

@rpc("any_peer", "call_remote", "reliable")
func movimentoRemoto(_origem : Vector2i, _destino: Vector2i):
	pecaSelecionada = _origem
	movimentos = pegaMovimentosPermitidos(_origem)
	definirMovimentos(_destino.x, _destino.y)
	pecaSelecionada = Vector2i(-1, -1)

func liberarBalestras():
	var restantes : Array[Vector2i] = []

	for _pos in PecasData.balestrasRecarga:
		var peca : Pecas.PECAS = tabuleiroMatriz[_pos.x][_pos.y]
		var turnoAtual : bool = (peca == PecasData.PECAS.BALESTRA_B) if brancas else (peca == PecasData.PECAS.BALESTRA_P)
		
		if not turnoAtual and peca != PecasData.PECAS.VAZIO:
			restantes.append(_pos)

	PecasData.balestrasRecarga = restantes

func promovendo(_posicao : Vector2i):
	promocao = _posicao
	estadoAtual = ESTADO_JOGO.PROMOVENDO

func trocandoComercianteLugar(_posy : int, _posx : int):
	var posicaoFinal : Vector2i = Vector2i(_posy, _posx)
	
	if posicaoFinal == posComercianteFinalista: return

	var pecaSubstituida : Pecas.PECAS = tabuleiroMatriz[_posy][_posx]
	var aliada : bool = (pecaSubstituida > 0) if brancas else (pecaSubstituida < 0)

	if aliada:
		var comerciante : Pecas.PECAS = tabuleiroMatriz[posComercianteFinalista.x][posComercianteFinalista.y]
		var casaPromocao : Vector2i = posComercianteFinalista

		tabuleiroMatriz[casaPromocao.x][casaPromocao.y] = pecaSubstituida
		tabuleiroMatriz[posicaoFinal.x][posicaoFinal.y] = comerciante

		if posicaoFinal in comerciantesQuePodemMorrer:
			comerciantesQuePodemMorrer.erase(posicaoFinal)

			if not (casaPromocao in comerciantesQuePodemMorrer):
				comerciantesQuePodemMorrer.append(casaPromocao)

		if (casaPromocao in comerciantesQuePodemMorrer) and not (posicaoFinal in comerciantesQuePodemMorrer):
			comerciantesQuePodemMorrer.erase(casaPromocao)

		if not (posicaoFinal in comerciantesQuePodemMorrer):
			comerciantesQuePodemMorrer.append(posicaoFinal)

		if posicaoFinal in comerciantesSemPasso:
			comerciantesSemPasso.erase(posicaoFinal)

			if not (casaPromocao in comerciantesSemPasso):
				comerciantesSemPasso.append(casaPromocao)

		if (casaPromocao in comerciantesSemPasso) and not (posicaoFinal in comerciantesSemPasso):
			comerciantesSemPasso.erase(casaPromocao)

		if not (posicaoFinal in comerciantesSemPasso):
			comerciantesSemPasso.append(posicaoFinal)

		if posicaoFinal in PecasData.balestrasRecarga:
			PecasData.balestrasRecarga.erase(posicaoFinal)
			PecasData.balestrasRecarga.append(casaPromocao)
		
		if not casaPromocao in PecasData.pecasMovidasRoque: PecasData.pecasMovidasRoque.append(casaPromocao)
		if not posicaoFinal in PecasData.pecasMovidasRoque: PecasData.pecasMovidasRoque.append(posicaoFinal)

		podeComercianteTrocar = false
		posComercianteFinalista = Vector2i(-1, -1)
		estadoAtual = ESTADO_JOGO.JOGANDO
		PecasData.removePontos(Pontos)

		match pecaSubstituida:
				PecasData.PECAS.PEAO_B, PecasData.PECAS.PEAO_P:
					if brancas and casaPromocao.x == ALTURA_TABULEIRO -1:
						promovendo(casaPromocao)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.PEAO_B, brancas)
							Promo.rodaAnim("promo_peao")

					if not brancas and casaPromocao.x == 0:
						promovendo(casaPromocao)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.PEAO_P, brancas)
							Promo.rodaAnim("promo_peao")

				PecasData.PECAS.SOLDADO_B, PecasData.PECAS.SOLDADO_P:
					if brancas and casaPromocao.x ==  ALTURA_TABULEIRO -1:
						promovendo(casaPromocao)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.SOLDADO_B, brancas)
							Promo.rodaAnim("promo_soldado")

					if not brancas and casaPromocao.x == 0:
						promovendo(casaPromocao)
						if not rede.modoOnline or brancas == rede.brancasPlayer:
							Promo.MudaPromoção(PecasData.PECAS.SOLDADO_P, brancas)
							Promo.rodaAnim("promo_soldado")

				PecasData.PECAS.REI_B, PecasData.PECAS.REI_P: atualizaReisPos()


		if rede.modoOnline and brancas == rede.brancasPlayer:
			trocaComercianteRemoto.rpc(Vector2i(_posy, _posx))
		brancas = !brancas
		mudouVez.emit(brancas)
		PecasData.boboConfessaAoRei(tabuleiroMatriz, LARGURA_CELULA, TexturaCena, PecasTabuleiro, PontoInicio.global_position, inverterVisao)
		PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)
		if estadoAtual == ESTADO_JOGO.JOGANDO: verificaFimDeJogo()	
		atualizandoEfeitos()	

@rpc("any_peer", "call_remote", "reliable")
func trocaComercianteRemoto(_destino_troca : Vector2i):
	trocandoComercianteLugar(_destino_troca.x, _destino_troca.y)

func aplicandoPromoPeca(_peca : int):
	if promocao == Vector2i(-1, -1): return
	tabuleiroMatriz[promocao.x][ promocao.y] = -_peca if brancas else _peca
	promocao = Vector2i(-1, -1)
	estadoAtual = ESTADO_JOGO.JOGANDO
	PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)
	if rede.modoOnline and (not brancas) == rede.brancasPlayer:
		promoveRemoto.rpc(_peca)
	verificaFimDeJogo()
	atualizandoEfeitos()

@rpc("any_peer", "call_remote", "reliable")
func promoveRemoto(_peca : int):
	aplicandoPromoPeca(_peca)

func apresentarOpcoes():
	movimentos = pegaMovimentosPermitidos(pecaSelecionada)

	if movimentos.is_empty():
		pecaSelecionadaAtiva = false
		pecaSelecionada = Vector2i(-1, -1)
		PecasData.colocaPecas(LARGURA_CELULA, TexturaCena, PecasTabuleiro, tabuleiroMatriz, PontoInicio.global_position, Vector2i(-1, -1), inverterVisao)
		return

	PecasData.mostrarMovimentos(PontoInicio.global_position + Vector2(0.0, 8.0), movimentos, LARGURA_CELULA, TexturaCena, Pontos, tabuleiroMatriz, inverterVisao)

func pegaMovimentosPermitidos(_posicao : Vector2i) -> Array[Vector2i]:
	var movimentosBrutos = PecasData.pegaMovimentos(tabuleiroMatriz, _posicao, brancas, comerciantesQuePodemMorrer, comerciantesSemPasso)
	var movimentosPermitidos : Array[Vector2i] = []
	
	var pecaSelecionadaValor : Pecas.PECAS = tabuleiroMatriz[_posicao.x][_posicao.y]

	var balestra : bool = abs(pecaSelecionadaValor) == PecasData.PECAS.BALESTRA_B

	for destino in movimentosBrutos:
		var tabuleiroSimulado : Array = tabuleiroMatriz.duplicate(true)
		var disparoBalestra : bool = balestra and tabuleiroMatriz[destino.x][destino.y] != PecasData.PECAS.VAZIO

		if disparoBalestra:
			tabuleiroSimulado[destino.x][destino.y] = PecasData.PECAS.VAZIO
		
		else:
			if abs(pecaSelecionadaValor) in [PecasData.PECAS.PEAO_B, PecasData.PECAS.SOLDADO_B] and destino == PecasData.enPassantAlvo:
				tabuleiroSimulado[PecasData.enPassantPeaoPos.x][PecasData.enPassantPeaoPos.y] = PecasData.PECAS.VAZIO

			tabuleiroSimulado[destino.x][destino.y] = pecaSelecionadaValor
			tabuleiroSimulado[_posicao.x][_posicao.y] = PecasData.PECAS.VAZIO

		var posReiSimulado : Vector2i = destino if abs(pecaSelecionadaValor) == PecasData.PECAS.REI_B else (PecasData.ReiBrancoPos if brancas else PecasData.ReiPretoPos)

		if not PecasData.emXeque(posReiSimulado, brancas, tabuleiroSimulado, comerciantesQuePodemMorrer):
			movimentosPermitidos.append(destino)

	return movimentosPermitidos

func verificaFimDeJogo():
	for x in range(ALTURA_TABULEIRO):
		for y in range(LARGURA_TABULEIRO):
			var peca : Pecas.PECAS = tabuleiroMatriz[x][y]
			var aliada : bool = (peca > 0) if brancas else (peca < 0)
			
			if aliada:
				
				if not pegaMovimentosPermitidos(Vector2i(x, y)).is_empty():
					return

	estadoAtual = ESTADO_JOGO.FIM_DE_JOGO

	var posicaoRei : Vector2i = PecasData.ReiBrancoPos if brancas else PecasData.ReiPretoPos

	if PecasData.emXeque(posicaoRei, brancas,  tabuleiroMatriz, comerciantesQuePodemMorrer):
		vitoriaTela.mostrarVitoria(false, not brancas)
		return

	vitoriaTela.mostrarVitoria(true)


func atualizaReisPos():
	PecasData.ReiBrancoPos = PecasData.encontraPeca(PecasData.PECAS.REI_B, tabuleiroMatriz)
	PecasData.ReiPretoPos = PecasData.encontraPeca(PecasData.PECAS.REI_P, tabuleiroMatriz)

func atualizandoEfeitos():
	var posXeque : Vector2i = Vector2i(-1, -1)

	if PecasData.emXeque(PecasData.ReiBrancoPos, brancas, tabuleiroMatriz, comerciantesQuePodemMorrer):
		posXeque = PecasData.ReiBrancoPos

	elif PecasData.emXeque(PecasData.ReiPretoPos, brancas, tabuleiroMatriz, comerciantesQuePodemMorrer):
		posXeque = PecasData.ReiPretoPos
	
	var congeladosMago : Array[Vector2i] = []

	for x in range(ALTURA_TABULEIRO):
		for y in range(LARGURA_TABULEIRO):
			if tabuleiroMatriz[x][y] != PecasData.PECAS.VAZIO:
				var pos : Vector2i = Vector2i(x, y)

				if PecasData.pertoDoMago(pos, tabuleiroMatriz):
					congeladosMago.append(pos)

	EfeitosPecas.atualizaEfeitos(posXeque, congeladosMago, comerciantesQuePodemMorrer, PecasData.balestrasRecarga, PontoInicio.global_position, LARGURA_CELULA, inverterVisao)
	
