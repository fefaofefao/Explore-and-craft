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

## Próximas (em ordem)
1. Conferir no celular: quadros por segundo em Ajustes, volumes que o jogador escolheu e tamanho dos textos.
2. Carro do jogador: usar malha intermediária nos níveis mínimo e leve.
3. Liga Mestre: objetivo para quem já chegou ao topo.
4. Rivais: tela de cada um com história, retrospecto e fala conforme o humor.
5. Loja: vitrine com as peças 3D no lugar da lista de caixas.
6. Troféus das Copas expostos na maquete da sede.
7. Fala curta dos rivais no pódio.
8. Tamanho do APK (63 MB): ver o que pesa e cortar.
