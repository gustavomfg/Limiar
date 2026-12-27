# Limiar — 1.0.0

Português (Brasil) · [English](README.en.md)

Greeter para sessões Wayland, construído com **Quickshell e QML** e integrado ao **greetd + PAM**. O design é o **"relógio janela"**: a tela inteira mostra o wallpaper desfocado e escurecido, e só os números gigantes do relógio são uma janela para o wallpaper nítido. Data, pílula de login e controles flutuam sobre o vidro, sem cartão.

**Versão `1.0.0-2` — base funcional concluída para a estação Arch Linux x86_64 / Wayland do autor, com um monitor.** Login real, navegação dos menus por teclado, checagem de compatibilidade com Qt, recuperação por login em texto e empacotamento foram validados. Outras GPUs e configurações físicas com vários monitores ficam fora do escopo desta versão. Veja o [escopo de suporte e os resultados de validação](docs/COMPATIBILITY.md).

![Tela de login do Limiar](docs/screenshots/final/1920x1080-auth.png)

| Erro | Menu da sessão | Transição | Fim (primeiro frame da sessão) |
|---|---|---|---|
| ![](docs/screenshots/final/1920x1080-failure.png) | ![](docs/screenshots/final/1920x1080-session.png) | ![](docs/screenshots/final/1920x1080-collapse.png) | ![](docs/screenshots/final/1920x1080-black.png) |

*Capturado em 1920×1080 pelo modo preview (`scripts/capture-preview.sh`) com uma identidade de demonstração.*

Depois de o greetd aceitar a senha, a pílula, a data e os controles somem, o relógio cresce 2.4x e o véu se dissolve. A tela termina no wallpaper nítido, e é esse frame opaco (não mais o preto) que o launch gate segura até o compositor apresentá-lo, antes de pedir a sessão ao greetd.

### Wallpaper

O greeter roda como o usuário `greeter` e não lê o home de ninguém. Ele usa `LIMIAR_WALLPAPER` (do arquivo de ambiente abaixo) ou `/var/lib/limiar/current`. Sem arquivo legível, mostra um gradiente pastel. No preview, o wallpaper atual do Caelestia é usado.

Para o login acompanhar o wallpaper e as cores do desktop, rode uma vez, com o seu usuário e sem `sudo`:

```sh
limiar-wallpaper enable
```

O comando entrega `/var/lib/limiar` ao seu usuário (pede a senha do `sudo` só para isso) e liga duas unidades do systemd do usuário. A partir daí, cada troca é publicada em segundos e vale na próxima tela de login. Nada roda como root, e o greeter só aceita arquivos comuns de até 64 MB.

| Programa | Wallpaper | Acento |
|---|---|---|
| Caelestia | na hora | cor principal do tema |
| KDE Plasma, GNOME | na hora | tirado da imagem |
| swww/awww, hyprpaper, swaybg | em até 5 minutos | tirado da imagem |
| Outros | pelo comando abaixo | `--accent RRGGBB` ou tirado da imagem |

Para publicar na hora ou usar outro programa, chame no script ou hook dele:

```sh
limiar-wallpaper set /caminho/da/imagem.jpg
```

`limiar-wallpaper status` mostra o que foi detectado e `limiar-wallpaper disable` desliga. Imagens que não são JPEG ou PNG, ou maiores que 3840 px, são convertidas; de vídeos, usa-se o primeiro quadro (precisa do `ffmpeg`). Com vários monitores ou usuários, vale um wallpaper só: o primeiro detectado do usuário que rodou `enable`.

### Handoff para o Hyprland

`handoff/` faz o primeiro frame do Hyprland ser o mesmo wallpaper nítido em que o greeter terminou: `misc:background_color` na cor média (`/var/lib/limiar/wallpaper.color`), sem logo nem splash, e um Quickshell curto (`painter.qml`) que pinta o wallpaper na camada de fundo até o Caelestia abrir o dele e sai sozinho em 10 s. Para ativar, no fim de `~/.config/caelestia/hypr-user.lua`:

```lua
pcall(dofile, "/caminho/do/clone/handoff/limiar-handoff.lua")
```

Sem o arquivo, o `pcall` engole o erro e o Hyprland segue normal. Sem `/var/lib/limiar/current`, o pintor usa o wallpaper do Caelestia.

## Recursos

- Autenticação real pelo greetd e pelo PAM da distribuição, com mensagens de erro e de bloqueio da conta.
- Seleção de usuários locais (clique no nome, na pílula) e de sessões Wayland instaladas, com memória da última escolha.
- Catálogo de sessões gerado a partir de `/usr/share/wayland-sessions`, incluindo Hyprland, Hyprland via uwsm e Plasma Wayland quando instalados.
- Suspender, reiniciar e desligar pela tela de login.
- Transição para a sessão (relógio cresce, véu se dissolve), liberada somente após o compositor apresentar o frame final com o wallpaper nítido.
- Layout proporcional à altura da tela e navegação por teclado.
- Canto superior direito com layout do teclado (somente leitura), sessão e energia.
- Pacote Arch Linux com módulo de apresentação, configuração do greetd e hooks do pacman.
- Preview na sessão atual e harness Wayland isolado para desenvolvimento.
- Menus com setas, Home/End, foco visível e retorno do foco ao fechar.
- Recuperação por login em texto quando uma atualização do Qt exige recompilar o módulo de apresentação.
- Interface em português (pt-BR) ou inglês; a data acompanha o idioma.
- Aviso de Caps Lock abaixo da pílula de login e cursor do campo que pisca com fade.
- Senha errada: a pílula treme, ganha contorno de erro e mostra a mensagem, que some ao digitar; durante a espera do PAM, a seta do botão pulsa.
- Reiniciar e desligar esmaecem a interface antes da ação.
- Cena estática em repouso (nada é redesenhado) e opção de movimento reduzido.
- Cursor, layout de teclado e idioma configuráveis para combinar com a sessão.

## Instalação no Arch Linux

Clone o repositório e compile o pacote local:

```sh
git clone --branch main https://github.com/gustavomfg/Limiar.git
cd Limiar/packaging/arch
makepkg -sif
```

O `makepkg` instala as dependências declaradas no [PKGBUILD](packaging/arch/PKGBUILD), incluindo greetd, Cage, Quickshell, Qt 6 e fontes. A compilação requer o grupo `base-devel`. O módulo `Limiar.Presentation` é compilado contra o Qt instalado.

O pacote instala a interface em `/usr/share/limiar-greeter` e configura o serviço greetd para usar `/etc/limiar-greeter/greetd.toml`. **A instalação não habilita nem inicia o greetd automaticamente.**

Antes de trocar o gerenciador de login, salve seu trabalho e abra uma TTY com `Ctrl+Alt+F3`. O roteiro de [instalação, ativação e recuperação](docs/INSTALL_0.9.md#item-5-runbook--install-on-this-workstation) mostra como testar o greeter e torná-lo o login padrão; o exemplo usa `plasmalogin`, que deve ser substituído pelo serviço do seu gerenciador atual quando necessário.

Ao atualizar da 0.9.0, incorpore eventuais alterações de `greetd.toml.pacnew` para que o comando configurado use `limiar-greeter-start`. Veja [atualização e recuperação](docs/UPGRADE_RECOVERY.md).

### Configuração do greeter

`/etc/limiar-greeter/environment` ajusta o greeter à sua sessão. Somente as chaves abaixo são lidas, com valores simples e sem aspas:

```sh
XCURSOR_THEME=Bibata-Modern-Ice   # tema de cursor, instalado em /usr/share/icons
XCURSOR_SIZE=24
XKB_DEFAULT_LAYOUT=br             # layout para digitar a senha
XKB_DEFAULT_VARIANT=abnt2
LIMIAR_LANGUAGE=pt-BR           # en ou pt-BR; sem ela, segue o LANG
LIMIAR_REDUCED_MOTION=1         # sem o zoom do relógio na entrada
LIMIAR_WALLPAPER=/usr/share/backgrounds/login.jpg   # fixa o fundo (caminho absoluto)
LIMIAR_ACCENT=ffc9b5            # fixa o acento
```

As alterações valem no próximo início do greeter.

### Manutenção e diagnóstico

Após atualizar Qt ou Quickshell, o hook verifica a versão exata do Qt e, se o módulo de apresentação deixar de carregar, recompila-o automaticamente a partir de `/usr/src/limiar-greeter` (precisa de `gcc`, `pkgconf` e `wayland-protocols`). O módulo recompilado é verificado antes de substituir o antigo e vale a partir da próxima tela de login. Se a recompilação automática falhar, a checagem de inicialização oferece login em texto pelo agreety. Recompile manualmente para recuperar o login gráfico:

```sh
sudo /usr/lib/limiar-greeter/limiar-greeter-update   # recompila só o módulo
```

ou reinstale o pacote inteiro:

```sh
cd packaging/arch   # a partir da raiz do clone
makepkg -sif
```

Para verificar a instalação e consultar os logs:

```sh
/usr/lib/limiar-greeter/limiar-greeter-check
journalctl -b -u greetd
journalctl -b -t limiar-greeter
journalctl -b -t limiar-session
```

O catálogo de sessões é atualizado por um hook do pacman. Para regenerá-lo manualmente após alterar um arquivo de sessão:

```sh
sudo /usr/lib/limiar-greeter/limiar-greeter-sessions
```

## Uso

- Clique no fundo ou pressione uma tecla para abrir a autenticação. `Espaço` apenas desperta a interface; outras teclas imprimíveis já iniciam a digitação.
- Com mais de um usuário, clique no nome dentro da pílula (em repouso) para trocar. A sessão fica no menu do canto superior direito.
- Digite a senha e pressione `Enter` ou clique na seta para entrar.
- `Esc` fecha um menu aberto ou retorna ao repouso e limpa a senha.
- Caps Lock ligado aparece abaixo da pílula. Senha errada faz a pílula tremer e mostra a mensagem de erro.
- O menu de energia oferece suspender, reiniciar e desligar.
- Use `Tab` para chegar ao botão de um menu, `Enter` ou `Espaço` para abrir, setas ou `Home`/`End` para navegar e `Enter`/`Espaço` para selecionar. `Esc` fecha e devolve o foco; `Tab` fecha e avança ao próximo controle.

A interface está em português (pt-BR) ou inglês, conforme `LIMIAR_LANGUAGE` ou o `LANG`; a data acompanha o idioma. A fonte é a **Bricolage Grotesque** (ExtraBold no relógio, Medium no resto), empacotada sob a OFL; no debug, **Adwaita Mono**.

## Preview

Para conhecer a interface sem sair da sessão atual, execute a partir da raiz do clone:

```sh
./scripts/run-preview.sh
```

Abre em tela cheia na saída selecionada (por padrão, a saída na origem ou uma alternativa escolhida por nome). `Ctrl+Q` ou `Alt+F4` encerra. Para abrir em uma janela:

```sh
LIMIAR_WINDOWED=1 LIMIAR_WIDTH=1280 LIMIAR_HEIGHT=720 ./scripts/run-preview.sh
```

No preview, `Enter` simula uma falha e `Ctrl+Enter` simula o sucesso visual. Os controles de energia ficam desabilitados e o menu de sessões usa um catálogo de exemplo. O fundo é o wallpaper atual do Caelestia (ou `LIMIAR_WALLPAPER`). Use texto de teste no campo de senha: esse modo não autentica nem inicia sessões.

`LIMIAR_DEBUG=1` revela os controles de desenvolvimento; `LIMIAR_USER_NAME` altera o nome exibido; `LIMIAR_LANGUAGE` e `LIMIAR_REDUCED_MOTION` funcionam como no greeter instalado. Em compositores com tiling, o layout do compositor pode substituir o tamanho solicitado.

## Desenvolvimento e verificação

Os comandos abaixo partem da raiz do clone:

```sh
./scripts/build-presentation-probe.sh
./scripts/test-greeter.sh
./scripts/lint-qml.sh
./scripts/test-greetd-adapter.sh
./scripts/test-greetd-protocol.sh
./scripts/test-launch-gate-e2e.sh
./scripts/test-launch-gate-e2e.sh --no-probe
./scripts/test-real-login-vm-guard.sh
python3 -I -m unittest discover -s tests -p 'test_*.py'
./scripts/test-upgrade-recovery.sh
```

Os testes cobrem estados da interface, a pílula de login, os menus do canto (mouse, setas, `Home`/`End`, `Esc`, `Tab`), textos em pt-BR/inglês, catálogo de usuários e sessões, integração com o protocolo greetd e bloqueio do lançamento sem o módulo de apresentação. Os testes de protocolo e de lançamento usam Cage sem janela de desktop e um socket fixture, sem autenticar usuários reais; sem o `cage` instalado, eles param com "Required program is missing".

### Harness isolado

```sh
./scripts/run-isolated-greeter.sh
./scripts/run-isolated-greeter.sh --mock-success
./scripts/run-isolated-greeter.sh --no-session-bus --duration 10
```

O harness interativo abre um KWin Wayland aninhado, com runtime, socket e D-Bus próprios e backend mock. `Ctrl+C` no terminal encerra; os logs ficam em `logs/isolated-greeter/`.

### Capturas

```sh
./scripts/capture-preview.sh
```

Gera imagens de estados da interface em `docs/screenshots/final/`, nas dimensões 1280×720, 1920×1080, 2560×1440 e 3440×1440. Cada estado usa um processo de preview separado. As imagens são renderizadas em canvases Qt; isso não altera a resolução do monitor nem equivale a testar quatro monitores físicos.

As capturas saem em pt-BR por padrão; `LIMIAR_LANGUAGE=en ./scripts/capture-preview.sh docs/screenshots/en` gera a versão em inglês usada no [README em inglês](README.en.md).

Para sequências de movimento, `LIMIAR_CAPTURE_STATE=wait-at`, `failure-at` ou `power-at` com `LIMIAR_CAPTURE_OFFSET` (ms) capturam a espera do PAM, a falha e o esmaecimento de energia em instantes escolhidos; `LIMIAR_PREVIEW_DELAY` simula o atraso do PAM.

## Arquitetura

| Caminho | Papel |
| --- | --- |
| `greeter/shell.qml` | Entrada de produção para greetd |
| `shell.qml` | Entrada do preview na sessão atual |
| `components/GreeterWindow.qml` | Composição, foco, transição de saída e de energia |
| `components/ClockWindowScene.qml` | Wallpaper nítido, véu borrado e a máscara do relógio |
| `components/LoginPill.qml`, `TopControls.qml` | Pílula de login e controles do canto |
| `components/theme/` | Tokens de cor e tipografia (`Theme`) e textos em pt-BR/inglês (`Strings`) |
| `components/KeyboardStatus.qml` | Caps Lock pelos LEDs em `/sys/class/leds` e layout de teclado |
| `components/GreeterController.qml` | Estados de repouso, autenticação, sucesso e falha |
| `components/GreetdAuthenticator.qml`, `AuthenticatorBridge.qml` | Autenticação, prompts PAM e cancelamento |
| `components/GreeterCatalog.qml`, `greeter-model.js` | Usuários, sessões e última escolha |
| `components/SessionLaunchPolicy.qml`, `SessionLaunchGate.qml` | Política administrativa e liberação do lançamento |
| `presentation/` | Módulo C++ que confirma a apresentação do frame final via `wp_presentation` |
| `components/GlassButton.qml`, `GlassMenu.qml`, `UiIcon.qml`, `UiText.qml` | Botões, menus, ícones e texto de vidro |
| `components/GreeterSystemStatus.qml`, `LiveSystemStatus.qml` | Nome da sessão para o canto (produção e preview) |
| `handoff/` | Primeiro frame do Hyprland com o mesmo wallpaper nítido |
| `assets/` | Fonte Bricolage Grotesque (OFL), ícones e textura de grão |
| `system/`, `packaging/arch/` | Catálogo de sessões, configuração, hooks e pacote |
| `harness/`, `tests/`, `vm/` | Mocks, testes e ferramentas da VM descartável |

O greeter lê um catálogo escrito por root em `/var/lib/limiar-greeter/sessions.json`; os comandos de sessão não vêm do campo de autenticação. O lançamento ocorre uma única vez, após a confirmação da apresentação do frame final (o wallpaper nítido, ou o gradiente pastel sem wallpaper). Sem o módulo de apresentação, ou se essa confirmação falhar, o lançamento fica bloqueado.

## Compatibilidade e documentação

O alvo da 1.0 é a **estação Arch Linux x86_64 / Wayland do autor, com um monitor**. Outras GPUs, configurações físicas com vários monitores, hotplug, escalas diferentes entre monitores e outras distribuições ficam fora do escopo de suporte desta versão. Esses casos não são pendências de lançamento. Sessões X11 de `/usr/share/xsessions` não são oferecidas.

- [Instalação, manutenção e resultados da versão 0.9](docs/INSTALL_0.9.md)
- [Validação de login real e boot em VM — 0.8](docs/REAL_LOGIN_VM_0.8.md)
- [Integração com o protocolo greetd — 0.7](docs/GREETD_PROTOCOL_0.7.md)
- [Harness Wayland isolado — 0.6](docs/ISOLATED_GREETER_HARNESS_0.6.md)
- [Arquitetura de autenticação e lançamento — 0.5](docs/REAL_LOGIN_ARCHITECTURE_0.5.md)
- [Sistema visual "relógio janela"](DESIGN.md)

Os relatórios numerados preservam o contexto de cada etapa do desenvolvimento e descrevem o visual da época (o planeta orbital com shader, substituído pelo "relógio janela"); a arquitetura de autenticação e lançamento que eles documentam continua valendo. Para recuperar versões anteriores, use o histórico Git; os snapshots locais em `backups/` não são distribuídos.

## Verificação e artefatos da release

```sh
./scripts/check-release.sh
./scripts/build-release.sh
```

Execute como usuário comum com as dependências declaradas no PKGBUILD e
`base-devel`, `git`, `ripgrep` e `dbus` para as verificações. Previews
interativos aninhados também precisam de KWin. O gerador de release exige um checkout Git limpo, arquiva o commit
exato, compila o pacote Arch desse snapshot, verifica seu conteúdo e exercita
a barreira de apresentação empacotada com um fixture IPC. `dist/` recebe o
arquivo-fonte, o pacote e os checksums SHA-256. O arquivo-fonte é determinístico
por commit; o pacote binário registra a toolchain Arch em `.BUILDINFO`.
Esses comandos não instalam pacotes.

O GitHub Actions executa essas verificações na main, em pull requests e em
tags de versão, preservando os artefatos. O harness interativo também precisa
de KWin; os testes automatizados de protocolo usam Cage headless e dispensam
um desktop. AUR e outras distribuições ficam fora deste fluxo de release.

- [Notas de versão](CHANGELOG.md)
- [Matriz de compatibilidade e configuração de monitor/teclado](docs/COMPATIBILITY.md)
- [Atualização do Qt, login em texto e recuperação](docs/UPGRADE_RECOVERY.md)

## Licença

Código e assets originais sob a [licença MIT](LICENSE).
A fonte Bricolage Grotesque empacotada segue a SIL Open Font License (`assets/fonts/OFL.txt`).
Dependências do sistema e fontes mantêm suas próprias licenças.
