# Piloto Zero

Jogo idle de corrida para Android: o carro corre sozinho e você toma as decisões. Feito em Godot 4.5.1, com modelos, ícones, trilha e efeitos gerados por código (fontes Barlow sob licença OFL, em `assets/fonts`).

## Como se joga
- **Na corrida:** escolha cartas, toque nas cartas ativas na hora certa (+40%), alterne Poupar / Normal / Ataque, pare no box, responda ao rádio e use o Rebobinar (volta 7 s, uma vez por corrida).
- **Fora dela:** a colocação rende moedas, que viram peças. Três peças iguais se fundem em uma melhor.

## Comandos
Precisam de `godot` 4.5.1 no PATH; o APK precisa também dos modelos de exportação, Java e SDK do Android configurados no editor.

| Comando | O que faz |
|---|---|
| `tools/apk.sh` | gera e confere o APK em `dist/` |
| `godot --headless --path . res://tests/sim.tscn -- pista` | confere as 6 pistas |
| `godot --headless --path . res://tests/sim.tscn -- eq <liga> <0, 1 ou 2>` | mede o equilíbrio (auto, aleatório, jogando bem) |
| `tools/tela.sh telas.tscn <pasta> menus` | percorre os menus e tira fotos (`corrida <pista> [chuva]` e `fluxo` também) |
| `godot --headless --path . res://tests/salva.tscn` | confere salvar e carregar (apaga o progresso local) |

O equilíbrio e o conteúdo ficam em `src/core/dados.gd`; a corrida, em `src/core/corrida.gd`.

## Antes de publicar
1. `Dados.MODO_TESTE := false` remove os botões de dinheiro grátis.
2. Criar uma chave de assinatura própria e guardá-la fora do repositório. A de `assinatura/` é só de teste.
3. Gerar AAB (a Play não aceita APK em app novo), o que exige a compilação por Gradle.
4. Anúncios por AdMob (AdSense é para sites) e Firebase, com política de privacidade.
