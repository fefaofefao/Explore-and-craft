# Piloto Zero

Jogo idle de corrida para Android: o carro corre sozinho e você toma as decisões. Feito em Godot 4.5.1, com modelos, ícones, trilha e efeitos gerados por código (fontes Barlow e Kanit sob licença OFL, em `assets/fonts`). Retratos, emblemas e itens são esculpidos por código e renderizados no Blender.

## Como se joga
- **Na corrida:** escolha cartas, toque nas cartas ativas na hora certa (+40% ou mais), alterne Poupar / Normal / Ataque, pare no box, responda ao rádio e use o Rebobinar (volta 7 s, uma vez por corrida).
- **Fora dela:** a colocação rende moedas, que viram peças. Duas peças do mesmo tipo e grau se fundem em uma melhor, e você escolhe um de três projetos.
- **Marcas:** cada peça tem uma de 4 marcas; 2 ou 4 da mesma no carro ligam um bônus de conjunto.
- **Acerto:** antes da corrida, asa baixa, equilibrado ou asa alta. O melhor depende da pista, da condição do dia e da chuva.
- **Carreira:** 25 degraus em 5 ligas até o Mestre. Cada degrau dá prêmio; para trocar de liga é preciso vencer a final contra o chefe. O grau máximo das peças sobe junto com a liga.
- **Pilotos:** 14, de comum a lendário, cada um com habilidade e até 5 estrelas (figurinhas repetidas + moedas).
- **Equipes:** no começo o pai banca tudo e não há salário; a partir de Bronze III chegam contratos de 8 corridas com salário, meta e bônus.

## Comandos
Precisam de `godot` 4.5.1 no PATH; o APK precisa também dos modelos de exportação, Java e SDK do Android configurados no editor.

| Comando | O que faz |
|---|---|
| `tools/apk.sh` | gera e confere o APK em `dist/` |
| `godot --headless --path . res://tests/sim.tscn -- pista` | simula uma corrida em cada uma das 12 pistas |
| `godot --headless --path . res://tests/sim.tscn -- eq <liga> <0, 1 ou 2>` | mede o equilíbrio (auto, aleatório, jogando bem) |
| `tools/tela.sh telas.tscn <pasta> menus` | percorre os menus e tira fotos (`novas`, `fusao`, `final`, `corrida <pista> [chuva]` e `fluxo` também) |
| `godot --headless --path . res://tests/pistas.tscn` | confere o traçado das 12 pistas (cruzamento, comprimento, tempo de volta) |
| `godot --headless --path . res://tests/porpista.tscn -- 2 16 0 12` | colocação média em cada pista, para nenhuma ser fácil demais |
| `tools/retoma.sh` | fecha o jogo à força no meio da corrida, abre e continua |
| `node tools/loja.js <pasta>` | monta as artes da loja com as fotos de `telas.tscn <pasta> vitrine_loja` |
| `tools/economia.sh [carreiras]` | simula carreiras inteiras e mostra quantas corridas cada perfil leva até o Mestre |
| `godot --headless --path . res://tests/medir.tscn -- <liga> <0, 1 ou 2>` | mede as colocações que alimentam a simulação acima |
| `godot --headless --path . res://tests/acerto.tscn` | mede em segundos cada acerto por pista; com `-- <marca> <peças> [semente]`, a colocação média do conjunto |
| `tools/macaco.sh [toques]` | toca botões ao acaso em todas as telas e na corrida, atrás de erros |
| `godot --headless --path . res://tests/migra.tscn -- $PWD/tests/save_1.0.json` | abre um save da versão 1.0 |
| `python tools/carroceiro.py` | modela o carro e grava `assets/carro/carro.glb`; `gera_decalque.py` faz os números e as letras do pneu |
| `tools/tela.sh vitrine.tscn <pasta>` | fotos do carro de perto |
| `python tools/escultor.py`, `joalheiro.py`, `ferreiro.py` | renderizam retratos, emblemas e itens (`pip install bpy numpy scipy scikit-image fonttools brotli`) |
| `godot --headless --path . res://tests/salva.tscn` | confere salvar e carregar (apaga o progresso local) |

O equilíbrio e o conteúdo ficam em `src/core/dados.gd`; a corrida, em `src/core/corrida.gd`.

## Antes de publicar
A lista completa está em `loja/PUBLICAR.md`, com textos, imagens e a política de privacidade em `loja/`. Enquanto `Dados.MODO_TESTE` for `true`, o jogo tem moedas grátis e "Dobrar" sem anúncio.

## Ciclo de melhorias
A lista de próximas tarefas e o que entrou em cada rodada estão em `TAREFAS.md`.
Mecânicos do box: `tools/mecanicos.py`. Teste de som e do ajuste de gráficos: `tests/som.tscn -- saida.wav`. Economia com e sem os prêmios diários: `tools/economia.sh 6 com|sem`.
