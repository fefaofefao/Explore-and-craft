# Lista para publicar

Regras da Play conferidas em 29/12/2026; confira de novo no dia, porque mudam.

## 1. Decisões e contas (só o dono do jogo pode fazer)
- [ ] Conta de desenvolvedor na Play Console. Conta pessoal criada depois de 13/11/2023 precisa de teste fechado com pelo menos 12 pessoas inscritas por 14 dias seguidos antes de pedir o lançamento.
- [ ] Conferir se o nome "Piloto Zero" está livre (Play, INPI). Ainda não foi pesquisado.
- [ ] Conta AdMob (AdSense é para sites) e projeto Firebase.
- [ ] Faixa etária do público, e-mail de contato e página para a política de privacidade.
- [ ] `com.pilotozero.jogo` é definitivo? Depois do primeiro envio não muda mais.

## 2. No jogo
- [ ] `Dados.MODO_TESTE := false`: tira moedas grátis e "Abrir agora" da copa. Sem o AdMob, os prêmios por vídeo também somem.
- [ ] AdMob, vídeo premiado: a entrada é `Jogo.ver_video`, e `video_disponivel()` diz se há vídeo carregado. Prêmio só depois do aviso de vídeo completo. Durante o desenvolvimento, usar os blocos de teste do Google, nunca os reais.
- [ ] Pedido de consentimento (UMP) antes do primeiro anúncio e botão para rever a escolha em Ajustes.
- [ ] Firebase: Analytics e Crashlytics. Crashlytics ajuda a achar o travamento relatado na 1.10.2, cuja causa nunca foi confirmada.
- [ ] Trocar o texto de "Sobre e licenças", que hoje diz que o jogo não coleta dados.
- [ ] Testar num celular comum: quadros por segundo e temperatura após 10 minutos. Até hoje só rodou num aparelho muito acima da média.

## 3. Pacote
- [ ] Compilação por Gradle (`gradle_build/use_gradle_build=true`), exigida pelo AdMob, pelo Firebase e pelo AAB.
- [ ] Alvo Android 16 (API 36), obrigatório para app novo desde 31/08/2026. O APK atual aponta para a API 35.
- [ ] Permissões INTERNET, ACCESS_NETWORK_STATE e AD_ID.
- [ ] Chave de envio própria, guardada fora do repositório e com cópia. A de `assinatura/` é só de teste e está no repositório.
- [ ] A chave nova não atualiza a versão de teste: quem já joga copia o código em Ajustes, instala a versão da Play e cola.

## 4. Página da loja (pronto em `loja/`)
- [x] Textos: `textos.md`
- [x] Ícone 512x512, destaque 1024x500, 8 capturas 1080x1920
- [x] Rascunho da política de privacidade: `privacidade.md`
- [ ] Vídeo (opcional)

## 5. Formulários da Play Console
- [ ] Segurança dos dados: mudar conforme AdMob e Firebase.
- [ ] Classificação indicativa: sem violência realista; há sorteio com moeda do jogo.
- [ ] Sorteios: as chances aparecem na Garagem e em Pilotos. Isso é obrigatório se algum dia for possível pagar por eles com dinheiro.
- [ ] Declarar que tem anúncios.

Fontes: [API alvo](https://developer.android.com/google/play/requirements/target-sdk) e [teste fechado](https://support.google.com/googleplay/android-developer/answer/14151465).
