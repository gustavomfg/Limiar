---
name: Limiar — Relógio janela
description: O wallpaper do usuário, desfocado, com o relógio como janela para a imagem nítida.
colors:
  accent: "#FFC9B5"
  accent-ink: "#3A1D14"
  glass: "rgba(29, 23, 51, 0.62)"
  glass-hover: "rgba(62, 52, 96, 0.72)"
  veil: "#1D1733"
  text: "#FBF6FF"
  text-soft: "#F3ECFF"
  placeholder: "#CFC3E3"
  divider: "rgba(251, 246, 255, 0.20)"
  error: "#FFB4AB"
  error-text: "#FFD8D2"
  pastel-a: "#F6CFDC"
  pastel-b: "#D6C6F4"
  pastel-c: "#B8D4F2"
typography:
  clock:
    fontFamily: "Bricolage Grotesque"
    fontSize: "330px"
    fontWeight: 800
  date:
    fontFamily: "Bricolage Grotesque"
    fontSize: "26px"
    fontWeight: 500
  name:
    fontFamily: "Bricolage Grotesque"
    fontSize: "18px"
    fontWeight: 500
  field:
    fontFamily: "Bricolage Grotesque"
    fontSize: "18px"
    fontWeight: 500
  message:
    fontFamily: "Bricolage Grotesque"
    fontSize: "16px"
    fontWeight: 500
  control:
    fontFamily: "Bricolage Grotesque"
    fontSize: "16px"
    fontWeight: 500
rounded:
  pill: "34px"
  menu: "22px"
  control: "24px"
spacing:
  margin-left: "120px"
  controls-top: "44px"
  controls-right: "56px"
  controls-gap: "10px"
  date-gap: "30px"
  pill-gap: "26px"
components:
  login-pill:
    width: "560px"
    height: "68px"
    backgroundColor: "{colors.glass}"
    rounded: "{rounded.pill}"
  avatar:
    size: "48px"
    backgroundColor: "{colors.accent}"
  submit-button:
    size: "48px"
    backgroundColor: "{colors.accent}"
  glass-button:
    height: "48px"
    backgroundColor: "{colors.glass}"
  menu:
    width: "240px"
    itemHeight: "44px"
    backgroundColor: "{colors.glass}"
    rounded: "{rounded.menu}"
---

# Sistema visual: Limiar — Relógio janela

## Visão geral

**Ideia central: "o relógio é uma janela".** A tela inteira é o wallpaper do usuário, desfocado e coberto por um véu violeta escuro. Só os números do relógio deixam ver a mesma imagem nítida. Data, pílula de login e controles flutuam sobre esse vidro, sem cartão nem painel.

O design veio do tema SDDM "relógio janela" e substituiu o visual orbital anterior (planeta com shader GLSL). O contrato de estados continua: repouso, despertar, autenticação, falha e sucesso. No sucesso, a interface sai, o relógio cresce e o véu se dissolve até restar o wallpaper nítido, que é também o primeiro frame da sessão (ver `handoff/`).

Os tokens ficam em `components/theme/Theme.qml`; este documento explica o porquê deles. As medidas valem para uma tela de 1080 linhas, e cada componente multiplica pelo fator `s = max(0.5, altura / 1080)`.

**Características:**

- O wallpaper é o conteúdo; a interface é vidro sobre ele.
- Um único acento (pêssego, ou a cor do tema do desktop) para avatar, botão, foco e cursor.
- Pílulas e círculos; nenhum canto vivo.
- Uma família tipográfica, Bricolage Grotesque, em dois pesos.
- Movimento só quando algo muda; a cena em repouso não redesenha.

## Cena (`ClockWindowScene.qml`)

1. **Camada nítida:** o wallpaper em `PreserveAspectCrop`, decodificado na largura da tela.
2. **Camada de véu:** uma cópia reduzida (`blurSourceWidth` = 480 px) passa por `MultiEffect` com blur máximo (`blurMax` 64, cerca de 30 px na tela) e saturação +25% (`blurSaturation`), recebe o véu `#1D1733` a 45% e um grão em mosaico a 6%. O conjunto é renderizado uma vez em layer.
3. **Máscara:** o texto `HH:mm`, invisível, em layer. Um `MultiEffect` aplica a camada de véu com a máscara invertida: onde há dígito, aparece a camada nítida.
4. **Borda:** um contorno claro de 2 px (`text` a 55%) destaca os dígitos em qualquer wallpaper e some junto com o véu na saída.

O blur é calculado uma vez. Durante a saída, só a passada de máscara roda de novo (o relógio escala e o véu perde opacidade). O relógio só atualiza na virada do minuto.

**Sem wallpaper:** um gradiente horizontal pastel (`pastel-a` → `pastel-b` → `pastel-c`) ocupa o lugar da imagem nas duas camadas e no frame final.

**A regra do grão.** O grão não é textura decorativa: ele faz dithering do gradiente do blur em superfícies de 16 bits (RGB565), onde haveria faixas.

## Cores

- **Accent (`#FFC9B5`):** avatar, botão de entrar, contorno de foco da pílula, cursor e foco dos botões de vidro. É a única cor saturada da interface. O pêssego é o padrão; com `limiar-wallpaper`, o acento é a cor principal do tema do desktop, com a luminosidade limitada entre 80% e 90% para qualquer matiz manter o contraste.
- **Accent ink (`#3A1D14`):** inicial do avatar e seta sobre o acento; acompanha o matiz dele quando o acento vem do tema. (No QML chama-se `accentInk`, porque nomes `on<Algo>` viram handlers de sinal.)
- **Glass / glass hover:** fundo da pílula, dos controles e dos menus; o hover clareia e fica mais opaco.
- **Veil (`#1D1733` a 45%):** escurece o wallpaper desfocado sem esconder as cores dele. Sozinho, não garante contraste em imagens claras; o vidro e a sombra de texto completam.
- **Sombra de texto (`TextShade.qml`):** mancha difusa na cor do véu a 72%, com margem de 13 px e blur de 24 px, atrás dos textos que ficam direto sobre o wallpaper (data, mensagens da pílula e avisos do rodapé). Quase some em imagens escuras. A borda da sombra da data mal alcança a base dos dígitos (até 10 níveis de 255 em fundo branco).
- **Text / text soft:** nome, campo e controles; a data usa o tom suave.
- **Placeholder:** "Senha"/"Password", legendas de menu e avisos neutros (Caps Lock).
- **Error / error text:** contorno da pílula na falha e a mensagem de erro, sempre acompanhados de texto, nunca só cor.

**A regra da luz reservada.** O acento marca o que é acionável ou está em foco. Fundos grandes são sempre a imagem do usuário ou vidro.

## Tipografia

**Bricolage Grotesque** (OFL), empacotada em `assets/fonts/` e carregada por `FontLoader`. Se o arquivo faltar, o Qt cai em `sans-serif`.

- **Relógio:** ExtraBold (800), 330 px, `HH:mm` com dígitos tabulares (`tnum`), para nada se mover na virada do minuto. O `:` tem 8 px extras de cada lado e sobe 28 px, até o centro vertical dos dígitos. Renderizado com `CurveRendering` para a máscara ficar limpa ao crescer 2,4×.
- **Data:** Medium (500), 26 px, 30 px abaixo da linha de base do relógio. Em pt-BR: "Terça-feira, 15 de dezembro"; em inglês: "Tuesday, 15 December".
- **Nome, campo:** Medium, 18 px. O nome é cortado com reticências acima de 150 px.
- **Mensagens e controles:** Medium, 16 px.
- **Debug:** Adwaita Mono 10 px, só com `LIMIAR_DEBUG=1`.

## Layout

- Coluna à esquerda, margem de 120 px. A linha de base do relógio fica em 770 px (de 1080).
- Data logo abaixo do relógio; pílula 26 px abaixo da data; mensagem da pílula embaixo dela, numa área fixa de 44 px (o layout não pula quando a mensagem aparece).
- Controles no canto superior direito: 44 px do topo, 56 px da direita, 10 px entre eles.
- Avisos administrativos (sem usuários, sem sessões, módulo de apresentação ausente) aparecem no rodapé, na cor de erro.

O layout escala só pela altura. Em telas ultralargas, o relógio continua à esquerda e o resto do wallpaper fica livre.

## Componentes

### Pílula de login (`LoginPill.qml`)

560 × 68 px, raio 34, vidro. Da esquerda para a direita: avatar de 48 px (foto do AccountsService recortada em círculo, ou a inicial sobre o acento), nome, divisor, campo e botão circular de 48 px com a seta.

- **Foco:** contorno de 1 px no acento, a 40% com o campo vazio e a 80% quando há texto, com transição de 140 ms. Fica 2 px para dentro da borda, com vidro dos dois lados, para aparecer também em wallpaper claro; o cursor aceso no acento completa o sinal de foco.
- **Erro:** contorno de 2 px na cor de erro, opaco, na borda da pílula.
- **Campo:** pontos `•` com espaçamento de 1,5 px; quando o PAM pede uma resposta visível (OTP), o texto aparece normal. Máximo de 256 caracteres.
- **Cursor próprio:** fica aceso enquanto se digita e volta a piscar 500 ms depois, num ciclo de 1 s com fade. Com movimento reduzido, fica aceso.
- **Botão:** fica a 55% de opacidade com o campo vazio. Em repouso, um clique só desperta a tela.
- **Usuários:** com mais de um usuário, clicar no nome em repouso passa para o próximo.

### Controles do canto (`TopControls.qml`, `GlassButton.qml`, `GlassMenu.qml`)

- **Layout do teclado:** pílula só de leitura com o primeiro layout do XKB (o Cage não troca de grupo pelo greeter).
- **Sessão:** botão com o nome da sessão e uma seta que gira ao abrir. Com uma sessão só, não abre menu.
- **Energia:** botão circular. O menu tem suspender, reiniciar e desligar; sem permissão, os itens ficam a 45% e uma legenda explica o motivo.
- **Menus:** vidro, raio 22, itens de 44 px. Setas e `Home`/`End` movem o destaque, `Enter`/`Espaço` escolhem, `Esc` fecha e devolve o foco ao botão, `Tab` fecha e segue. Só um menu fica aberto por vez; os dois fecham quando a autenticação começa.
- **Ícones:** SVGs próprios em `assets/icons/relogio/`, com traço arredondado, 20 px.

## Movimento

| Momento | O que acontece | Duração |
| --- | --- | --- |
| Hover, mudança de contorno | Cor interpola | 140 ms |
| Menu abre/fecha | Opacidade + 6 px de deslocamento, OutCubic | 160 ms |
| Espera do PAM | A seta do botão pulsa entre 35% e 100% | 420 ms por meia volta |
| Falha | A pílula treme com amplitude decrescente (14 px) e os pontos guardados somem | 450 ms |
| Sucesso: interface | Pílula, data e controles somem e descem 14 px, OutCubic | 300 ms |
| Sucesso: relógio | Cresce 2,4× a partir do centro dos dígitos, `cubic-bezier(.7, 0, .2, 1)` | 1300 ms |
| Sucesso: véu | Começa aos 350 ms e some em InOutSine | 900 ms |
| Reiniciar/desligar | A interface esmaece antes da ação; volta se a máquina continuar ligada após 8 s | 950 ms |

**Movimento reduzido** (`LIMIAR_REDUCED_MOTION=1`): sem zoom do relógio, véu em 400 ms e cursor sem piscar.

**A regra do frame final.** Quando a saída termina, uma camada opaca e imutável (wallpaper nítido, ou o gradiente) cobre tudo e esconde o ponteiro. É esse frame que o `SessionLaunchGate` espera ver apresentado antes de pedir a sessão ao greetd; nada de frames anteriores pode aparecer por baixo.

## Faça e não faça

**Faça:**

- Leia cores, tamanhos e durações de `Theme`; não repita literais nos componentes.
- Mantenha todo texto de interface em `Strings`, em inglês e pt-BR.
- Mostre mensagens do PAM, nomes de usuário e de sessão exatamente como chegam.
- Garanta foco visível em tudo que é acionável pelo teclado.

**Não faça:**

- Não coloque cartões ou painéis opacos sobre o wallpaper.
- Não use o acento como fundo grande.
- Não comunique erro só com cor.
- Não anime nada em repouso: a cena parada não deve gerar frames.
