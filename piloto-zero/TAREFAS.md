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

## Próximas (em ordem)
1. Conferir no celular: quadros por segundo mostrados em Ajustes e volume de cada som. Ajustar os níveis com esse número.
2. Sede: mostrar as obras em 3D no fundo da tela.
3. Carro do jogador: metade do peso que sobra; testar contorno só em volta da silhueta.
4. Fim de semana: capa própria para cada Copa na tela de preparação.
5. Conquistas: título para mostrar ao lado do nome do jogador.
6. Rival parceiro: carta de presente na corrida quando ele está logo à frente.
7. Garagem: mostrar no carro a peça que está sendo comparada.
8. Economia: repetir `tools/economia.sh 6 com` e `sem` depois de mexer em prêmios (meta: diferença menor que 15%).
