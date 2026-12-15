# UMBRA — tema SDDM "relógio janela"

Um tema para o SDDM (Qt 6 / QML). A tela inteira mostra o wallpaper desfocado e escurecido; só os números gigantes do relógio são uma janela para o wallpaper nítido. Não há cartão: data, pílula de login e controles ficam soltos sobre o vidro.

![Tela normal](docs/screenshots/final/01-normal.png)

| Digitando | Erro | Menu da sessão | Transição |
|---|---|---|---|
| ![](docs/screenshots/final/02-digitando.png) | ![](docs/screenshots/final/03-erro.png) | ![](docs/screenshots/final/05-menu-sessao.png) | ![](docs/screenshots/final/07-transicao-meio.png) |

Ao entrar, a pílula, a data e os controles somem, o relógio cresce 2.4x e o véu desfocado se dissolve: a tela vira o wallpaper nítido. Só então o tema chama `sddm.login()`. O Hyprland começa pintando o mesmo wallpaper, então a troca não passa por uma tela preta.

> A versão anterior (greeter para greetd + Quickshell) está na branch `greetd`.

## Estrutura

```
sddm/umbra/                tema (vai para /usr/share/sddm/themes/umbra)
  Main.qml                 camadas, modelos do SDDM, login
  Theme.qml                todos os tokens: cores, fontes, medidas, durações, curvas
  components/              Clock, LoginPill, TopControls, DesktopBar (transição), GlassButton, GlassMenu…
  fonts/                   Bricolage Grotesque 800 e 500 (OFL, ver fonts/OFL.txt)
  icons/                   ícones SVG em traço arredondado
  theme.conf               background=/var/lib/umbra/current
sddm/system/               umbra-wallpaper-sync + units do systemd, umbra.conf, wallpaper.conf
sddm/hyprland/             primeiro frame do Hyprland (umbra-handoff.lua + pintor em Quickshell)
packaging/sddm/PKGBUILD    pacote umbra-sddm-theme
scripts/preview.sh         preview sem deslogar
preview/Harness.qml        API do SDDM simulada, para o preview e as screenshots
```

## Preview sem deslogar

```sh
scripts/preview.sh                   # sddm-greeter-qt6 --test-mode --theme <cópia do tema>
scripts/preview.sh --mock            # sem sddm instalado: harness com usuários/sessões falsos
scripts/preview.sh --shots pasta/    # harness + screenshots de cada estado
```

No harness, a senha certa é `umbra`; qualquer outra mostra o erro. As screenshots de `docs/screenshots/final/` saem do harness; o `--test-mode` do sddm não conecta ao daemon, então nele dá para ver o tema e os menus, mas o login não responde.

O greeter pode receber uma superfície RGB565 (16 bits) no Wayland; um grão leve sobre o véu (`Theme.grainOpacity`) evita faixas no degradê.

## Instalar

```sh
cd packaging/sddm
makepkg -si
```

O pacote instala o tema, `/etc/sddm.conf.d/umbra.conf` (`[Theme] Current=umbra`), o script de sync e as units. **Ele não habilita o sddm nem mexe no greetd.**

### Wallpaper

Por padrão o greeter usa o mesmo wallpaper do Caelestia. Como o SDDM roda como o usuário `sddm` e não lê o seu home, uma unit copia o wallpaper para `/var/lib/umbra` sempre que ele muda e atualiza `theme.conf.user`:

```sh
sudo systemctl enable --now umbra-wallpaper-sync@$USER.path
sudo systemctl start umbra-wallpaper-sync@$USER.service    # primeira cópia
```

Para fixar outra imagem, edite `/etc/umbra/wallpaper.conf` (`WALLPAPER=/caminho/imagem.jpg`). Sem wallpaper válido, o tema usa um gradiente pastel. O script lê a imagem com as permissões do seu usuário, então não copia nada que você não poderia ler.

### Lado do Hyprland (primeiro frame)

Adicione no topo de `~/.config/caelestia/hypr-user.lua`:

```lua
pcall(dofile, "/usr/share/umbra/hyprland/umbra-handoff.lua")
```

Ele define `misc:background_color` como a cor média do wallpaper, liga `disable_hyprland_logo` e `disable_splash_rendering`, e no `hyprland.start` abre um pintor (Quickshell, camada background) com o wallpaper nítido. O Caelestia abre por cima e o pintor sai sozinho depois de 10 s.

### Layout do teclado

Em X11, o SDDM lê os layouts do Xorg. Para ter `us` e `br` na pílula:

```sh
sudo localectl set-x11-keymap us,br "" "" grp:alt_shift_toggle
```

## Trocar de greetd para sddm

Salve o trabalho e **abra um TTY antes** (`Ctrl+Alt+F3`, faça login). Se algo der errado, é por ele que você volta.

```sh
# no TTY
sudo systemctl disable greetd.service
sudo systemctl enable sddm.service
sudo systemctl start sddm.service     # ou reinicie
```

## Voltar para o greetd

```sh
# num TTY (Ctrl+Alt+F3)
sudo systemctl disable sddm.service
sudo systemctl enable greetd.service
sudo systemctl stop sddm.service && sudo systemctl start greetd.service
```

Para remover o tema: `sudo pacman -R umbra-sddm-theme`.

## X11 ou Wayland no greeter

`umbra.conf` deixa o greeter em X11 (padrão do SDDM; o pacote `sddm` do Arch já traz o `xorg-server`). Para experimentar Wayland, instale o `weston` e descomente `DisplayServer=wayland` em `/etc/sddm.conf.d/umbra.conf`.

## Licenças

Código: MIT (`LICENSE`). Fonte Bricolage Grotesque: SIL Open Font License 1.1 (`sddm/umbra/fonts/OFL.txt`).
