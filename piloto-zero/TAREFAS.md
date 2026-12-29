# Tarefas do Piloto Zero

Lista viva do ciclo de melhorias. Cada rodada: escolher itens daqui, fazer, testar, entregar um APK e atualizar este arquivo.
Fora do ciclo (só com decisão do dono do jogo): publicação na Play Store, anúncios, Firebase, pagamentos, apagar progresso salvo, mudar a direção do jogo.

## Feito na 1.4.0
- Desempenho: qualidade automática em 4 níveis, medida durante a corrida; menos vegetação, sombra e detalhe nos níveis baixos.
- Visual: mecânicos em 3D com a pintura do jogador, boxes abertos com letreiro, montanhas facetadas, árvores novas, capim e flores, ícones das peças feitos com as malhas do carro.
- Voltar ao jogo: presente diário, 3 tarefas, baú, Copa de sexta a domingo com 4 regras, 13 conquistas de 3 níveis.
- Menos linear: Sede com 3 ramos e 15 obras; rivais com memória, humor, falas e trégua pelo rádio.
- Som: música em camadas, motor com marchas, rival passando, torcida, pneu cantando, abafado na hora de decidir.

## Feito na 1.5.0
- Rivais com malha leve de longe e sombra de uma malha só: a cena caiu de 470 para cerca de 390 mil triângulos no nível alto e de 327 para 276 mil no mínimo.
- Copa com classificação dos 12 rivais e prêmio na segunda-feira.
- Rival furioso vira conta a acertar (moedas); respeito conquistado dá 1 ficha, uma vez por rival.
- Pódio animado, torcida em 3D nas primeiras fileiras, explicação na primeira visita de Desafios e Sede.
- 16 sons de carta, um por carta; a fusão toca os dois juntos.

## Feito na 1.6.0
- Sede em 3D: maquete com as 15 obras, que aparecem ao construir, e o carro treinando no circuito.
- Selos de pista (pódio, vitória e um desafio próprio); com os três, +1 troca de cartas naquela pista. "Outra pista" por 5 gemas.
- Capa ilustrada em cada Copa e foto real em cada pista (`tests/capas.tscn` + `tools/capas.py`).
- Perfil do piloto: nome, título ganho com medalhas e números da carreira.
- Provador na garagem, presente do rival parceiro no rádio e "melhor decisão" no resultado.
- Marco e som ambiente próprios em cada pista; ronco do motor muda com o grau da peça.
- Volumes separados de efeitos, motores e música.
- Economia com 30 carreiras por perfil: prêmios encurtam a carreira de 1% a 8%.

## Feito na 1.7.0
- Duelos: ficha de cada rival (história, estilo, pista de casa, retrospecto) e três níveis de desafio. A Rixa dá a pintura do rival; as 12 Lendas dão pintura e título. É o objetivo da liga Mestre.
- Oficina muda a cada liga, da garagem de madeira ao Salão das Lendas.
- Vitrine do dia na loja: 3 peças à vista, com o ganho em relação à sua.
- Troféus das Copas expostos na sede; fala do rival no pódio.
- Nível mínimo de gráficos com 29% menos triângulos (Lago de Gelo: 258 para 182 mil).
- Testes: `regras` cobre duelos e vitrine; `duelos.tscn` mede a chance de vencer (Amistoso e Rixa perto de 50%, Lenda 8% a 33%, 24 corridas por caso).

## Feito na 1.8.0
- Replay da melhor ultrapassagem depois da chegada, com câmera de TV e câmera lenta. Um toque pula; dá para desligar em Ajustes e não aparece no modo 2x.
- Gazeta do Grid: jornal da semana (segunda a domingo) com manchete, números, freguês, pedra no sapato e volta recorde. Sai com 3 corridas ou mais, dá 10 gemas e fica na coleção do perfil (12 edições).
- Peça da vitrine pode ser provada no carro antes da compra.
- Recorde da pista aparece antes da corrida, a diferença para ele é mostrada ao vivo e cada volta é comparada. Volta desfeita pelo Rebobinar não conta mais como recorde.
- Vinhetas próprias para duelo, pódio e jornal (`tools/gera_audio.py vinhetas`).

## Feito na 1.12.0 (pedido do jogador: 12 pistas e tudo pronto para publicar)
- Seis pistas novas (Campos Dourados, Porto Ferrugem, Vale das Cerejeiras, Vulcão Brasa, Parque, Mar da Lua), cada uma com cenário, som, capa, regra própria e selo. O sorteio evita as pistas das últimas corridas e a semana tem no máximo 6 desafios.
- Corrida interrompida: gravada a cada 6 s e na pausa; ao abrir, o jogo oferece continuar. Teste `tools/retoma.sh` mata o jogo de verdade.
- Cópia do progresso por código em Ajustes; backup do Android ligado.
- Aulas da Lívia nas primeiras 5 corridas, uma por vez, quando o botão passa a fazer falta.
- Chances de cada piloto e da garantia na tela de Pilotos; "Sobre e licenças" em Ajustes.
- `loja/`: textos, política de privacidade (rascunho), ícone, imagem de destaque, 8 capturas e a lista `PUBLICAR.md`.

## Feito na 1.11.0 (pedido do jogador: subir de liga dava só 1 upgrade por peça)
- Reforço de peça: 5 níveis por peça, do grau 4 em diante, pagos com moedas e peças que sobram. Fundir abre o grau seguinte e o reforço recomeça, sem perder força.
- Janela "Reforçar" com as 5 peças, o que cada nível gasta e "Reforçar tudo"; pinos do reforço nas peças e nas fichas do carro.
- Economia (24 carreiras por perfil): jogador médio com 198 corridas e 33% de vitórias, como antes. Reforços por liga: 49, 28, 23, 16 e 16.
- Limites de peça por liga continuam os da 1.10.5; `FORCA` ajustada.

## Feito na 1.10.5 (pedido do jogador: "cheguei muito rápido no nível 4 dos itens")
- Fusão chega um grau mais longe em cada liga: Bronze 5, Prata 6, Ouro 7, Platina 8, Diamante 9, Mestre 10. Caixas, passe e olheiro não entregam o último grau.
- Rivais reajustados (`FORCA`) para manter o ritmo: carreira média de 204 para cerca de 200 corridas, vitórias em 32%.
- Carro completo no limite do Bronze: da corrida 6 para a 12 (`tools/economia.sh` agora mostra isso por liga).

## Feito na 1.10.4 (ronda de bugs)
- Armazenamento cheio apagava o progresso ao salvar duas vezes: agora o arquivo novo é conferido antes de trocar, e o jogo avisa (`tools/disco.sh`).
- Pausa na corrida: botão, Voltar do Android e automática ao sair do app (roteiro `pausa` em `telas.tscn`).
- Prêmio entra assim que a corrida acaba, se o app for para segundo plano, ou no começo do pódio.
- Voltar fecha janelas pelo mesmo caminho do X (perfil perdia o nome digitado).
- Relógio do celular que volta no tempo não prende mais o cofre nem a sequência de dias.

## Feito na 1.10.3 (o jogador relatou: "lag e travou no meio da partida", na 1.10.2)
- Causa NÃO confirmada: 30 corridas simuladas sem crescimento de memória, nós ou tempo por quadro. Só um relatório do aparelho diz.
- Caixa-preta (`src/core/diario.gd`): se a corrida cair ou congelar, a abertura seguinte mostra o relatório com "Copiar". Teste `diario.tscn`.
- Fantasma e safety car são montados na carga, não mais no meio da corrida.
- Tela da corrida: de cerca de 500 para 185 redesenhos por segundo (`desenha.tscn`).
- Telas de 1440: o 3D para em 1080 de largura. A sombra não é recriada durante a corrida.
- `vida.tscn`: corridas seguidas, automáticas ou manuais, medindo o que cresce.

## Feito na 1.10.2
- Barra de baixo com objetos 3D (loja, caixa de ferramentas, bandeira, capacete, mapa) e a aba aberta subindo em uma placa lima. Modelos `nav_*` em `tools/ferreiro.py`.

## Feito na 1.10.1
- Tela inicial: atalhos com objeto 3D (cofre, presente, alvo, medalha, sede, taça, retrato da nêmesis), plaquinha de estado e contorno claro quando há prêmio (`UI.Atalho`). Modelos em `tools/ferreiro.py`.
- Barra do topo: placa do piloto, saldos com moeda e gema 3D, engrenagem 3D; moedas voam do cofre até o saldo.
- Gráficos em Auto: depois de baixar de nível, volta a tentar subir em outro dia.

## Feito na 1.10.0
- Safety car: entra em cerca de 3 de cada 10 corridas (a partir da 5ª), sem ultrapassar, com box barato e relargada no toque. Teste `safety.tscn`.
- Carro fantasma: a volta recorde de cada pista corre com o jogador da 2ª volta em diante. O primeiro fantasma nasce na próxima corrida em cada pista (os recordes antigos não guardavam o trajeto).
- Quatro cartas (Mergulho, Volta final, Chupa-cabra, Remendo) e duas fusões (Vampiro, Grande final), com ícone e som próprios.
- Narrador em texto na última volta, na troca de líder, no safety car e no replay.
- Pilotos: "Subir todas as estrelas" e quanto falta para a próxima estrela no resumo do sorteio.
- Sequência de dias (3, 7, 14, 30 e depois a cada 30) e desafio da semana por pista, com baú.
- Telas: ícone próprio em cada obra da Sede, abas dos Desafios com ícone, contagem em bolinha vermelha, Ajustes compacto, números II e III dos emblemas legíveis.
- Leveza: a primeira abertura escolhe o nível de gráficos pela placa de vídeo do aparelho (`Main.nivel_da_gpu`).
- APK só de 64 bits: de 63 para 39 MB. Para voltar com 32 bits, `architectures/armeabi-v7a=true` em `export_presets.cfg`.

## Feito na 1.9.1 (pedido do jogador)
- Sorteio de pilotos: repetido no nível máximo mostra o valor com a moeda e o selo NÍVEL MÁX; figurinha tem ícone e cor próprios; o resumo soma os dois.

## Feito na 1.9.0 (pedido do jogador)
- Fundir tudo num toque, em cascata, com três estilos (Equilibrado, Força, Herança), Desfazer e a opção de fazer uma a uma. Também aparece depois de sortear 10.
- Garagem reorganizada: peças do carro dos lados, filtro por tipo com contagem, ordem por grau ou por tipo, +5 espaços dentro da grade.
- Corrigido o texto do sorteio que empurrava Pintura, Fundir e a quinta coluna para fora da tela.
- Perfil refeito: 28 rostos livres com cor de fundo (não muda a habilidade do titular), 49 títulos em três níveis (Comum, Épico, Lendário) com o progresso do que falta, e números com voltas recordes.
- Corrigido o mapa que saía da tela na corrida: uma notícia comprida esticava a coluna da direita para fora. Roteiro `telas mapa` confere.
- Teste `tools/cabe.sh`: mede em 4 momentos da carreira se algo passa da largura da tela.

## Próximas (em ordem)
0. Quando o jogador avisar que vai publicar: `loja/PUBLICAR.md` (AdMob, Firebase, AAB, Android 16).
1. Conferir em um celular comum (Android de entrada, 64 bits): quadros por segundo em Ajustes e temperatura depois de 10 minutos.
2. Ouvir do jogador: frequência do safety car, força das cartas novas, volumes escolhidos e tamanho dos textos.
3. Se o jogador mandar um relatório de travamento, ler antes de qualquer outra coisa.

## Ideias à espera da escolha do jogador
Sair da corrida contando como último lugar; faixas decoradas em tablet e celular 16:9; metas longas depois do Mestre; clima e trechos que mudam a pista; textos maiores e modo para daltônicos.
