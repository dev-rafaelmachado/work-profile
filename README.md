# work-profile

Meu ambiente de trabalho no **Ubuntu 26.04**: Hyprland 0.57 com o shell
[end-4 / illogical-impulse](https://github.com/end-4/dots-hyprland) (no fork
[end4-pC](https://github.com/pctrade/end4-pC)), alternador de janelas, tema que
segue o wallpaper, terminal e ferramentas de dev. Mais um instalador que monta
tudo do zero.

> O Ubuntu 26.04 só tem o Hyprland 0.53 no apt, e essa config precisa do 0.57.
> Por isso o instalador **compila** o Hyprland, o Quickshell e as ferramentas hypr*
> (uns 20–40 min, conforme a máquina).

## O que vem

| Parte | O quê |
|---|---|
| Desktop | Hyprland 0.57.2 (config em Lua), Quickshell + shell end4-pC (barra, overview, notificações, lock, IA na lateral) |
| Alternador | [hyprshell](https://github.com/H3rmt/hyprshell): **Super+Tab** mostra todas as janelas, de todos os monitores |
| Tema | Material You gerado do wallpaper (matugen) para shell, GTK, Qt/KDE, ícones Tela e o alternador |
| Monitores | detecção automática; cada tela tem seus workspaces (5 fixos, até 10 sob demanda) |
| Terminal | kitty + fish + starship, fastfetch, btop |
| Dev | neovim (LazyVim), tmux (+ sesh), workmux |
| Teclado | ABNT2 (`br`/`abnt2`); mouse sem aceleração |

## Requisitos

- **Ubuntu 26.04** (x86_64), sessão com GDM.
- ~15 GB livres no home (fontes e build).
- `sudo`, acesso à internet (GitHub e repositórios do Ubuntu).
- Rodar num **terminal interativo**: o instalador do end-4 pede confirmação e senha.

## Instalação

```bash
git clone https://github.com/dev-rafaelmachado/work-profile.git
cd work-profile
./install.sh
```

Os passos, em ordem (cada um é retomável: se algo falhar, corrija e rode de novo,
ele continua de onde parou):

| Passo | O que faz |
|---|---|
| `preflight` | confere Ubuntu 26.04, espaço, sudo, rede |
| `apt` | instala os pacotes de [`packages/apt.txt`](packages/apt.txt) |
| `build` | compila em `/usr/local` a cadeia do Hyprland, Quickshell, hyprlock/hypridle/portal etc. (versões fixas, `gcc-16`) |
| `extras` | baixa e confere (sha256) matugen, uv, yq, hyprshot, darkly, adw-gtk3, fontes, hyprshell e ícones Tela |
| `dots` | roda o instalador do end-4 (commit fixo) sem as dependências dele |
| `fork` | clona o end4-pC (commit fixo) em `~/.config/quickshell/end4-pC` e aplica os patches de [`patches/`](patches/end4-pC) |
| `config` | copia [`config/`](config) para `~/.config`; o que já existia vira `*.bak-<data>` |
| `finalize` | valida a config do Hyprland e mostra os próximos passos |

Comandos úteis:

```bash
./install.sh --list          # o que já foi feito
./install.sh --only config   # reaplica só as configs
./install.sh --from fork     # refaz a partir de um passo
```

Depois: **saia da sessão**, no login clique no usuário, na **engrenagem ⚙** (canto
inferior direito) e escolha **Hyprland**. O GNOME continua lá como opção. No 1º
login as cores são geradas a partir do wallpaper padrão (leva uns segundos).

## Atalhos principais

| Atalho | Ação |
|---|---|
| `Super+/` | lista de todos os atalhos |
| `Super+Tab` (segure Super) | alternador de janelas; Tab avança, Shift+Tab volta, solte para ir |
| `Super+Ctrl+Tab` | grade de workspaces |
| `Super+Enter` | terminal (kitty) |
| `Super+W` | navegador (o primeiro instalado) |
| `Super+1 / 2 / 3` | foco no 1º / 2º / 3º monitor |
| `Super+Ctrl+1…0` | n-ésimo workspace **da tela atual** (cria se não existir) |
| `Super+Ctrl+↓` | workspace novo nesta tela (`+Shift` leva a janela junto) |
| `Super+Shift+Ctrl / Shift+Alt + nº` | move a janela para o workspace da tela (seguindo / sem seguir) |
| `Ctrl+Super+T` | trocar wallpaper (o tema todo acompanha) |
| `Super+Escape` | configurações do shell |

## Personalizar

- **Monitores**: detectados ao carregar a config (externos primeiro, notebook por
  último). Para fixar posição, escala e taxa, ou ter presets por lugar
  (casa/escritório), veja [`config/hypr/monitors.example.lua`](config/hypr/monitors.example.lua).
  Ao conectar/desconectar um monitor o Hyprland recarrega sozinho.
- **Workspaces por tela**: `NUM_WPM` e `WS_BLOCK` em `~/.config/hypr/custom/general.lua`.
- **Barra diferente por monitor**: `~/.config/illogical-impulse/bar-screens.json`
  (já vem com a tela do notebook, `eDP-1`, minimalista). Telas fora do arquivo usam
  o layout normal.
- **Seus ajustes do Hyprland**: sempre em `~/.config/hypr/custom/*.lua`.
- **Chave de IA** (lateral "Inteligência"): no chat, `/key SUA_CHAVE`. Fica no
  keyring do sistema, não em arquivo.

## GPU híbrida (NVIDIA)

Em notebooks Intel/AMD + NVIDIA, com monitor externo ligado na NVIDIA, ela vira a
GPU principal (`custom/env.lua`). Sem monitor externo fica na iGPU para economizar
bateria. Em máquinas sem NVIDIA isso não faz nada.

## Problemas conhecidos

- O `hyprshell` duplica o atalho a cada monitor conectado/desconectado
  ([H3rmt/hyprshell#526](https://github.com/H3rmt/hyprshell/issues/526)); o reload
  automático no hotplug contorna isso.
- Programas em `~/.local/bin` não estão no PATH do Hyprland (vem do GDM): nos
  `hl.exec_cmd`, use o caminho completo.
- Se o terminal integrado do Dolphin (F4) reclamar do Konsole: `sudo apt install konsole`
  ou feche o painel com F4.

## O que foi testado (e o que não)

- Esta config roda no dia a dia na minha máquina (Ubuntu 26.04, Intel + RTX 2050).
- O instalador **foi montado a partir do que foi instalado e corrigido nessa
  máquina**, com versões e checksums fixos, mas **ainda não rodou de ponta a ponta
  numa instalação limpa**. Se algum passo falhar, o log fica em
  `~/.local/state/work-profile/logs/` e dá para corrigir e rodar de novo.
- Hardware diferente (AMD, outra NVIDIA, HiDPI) não foi testado.

## Desinstalar

- O que foi compilado: a lista de arquivos de cada pacote está em
  `~/.local/state/work-profile/manifests/*.manifest`.
- Configs: as versões anteriores ficaram como `~/.config/**/*.bak-<data>`.

## Créditos e licenças

- Base: [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (GPL-3.0) e
  o fork [pctrade/end4-pC](https://github.com/pctrade/end4-pC) (GPL-3.0). Os dois
  são baixados pelo instalador; aqui só ficam os meus ajustes e patches.
- `config/nvim` parte do [LazyVim starter](https://github.com/LazyVim/starter)
  (Apache-2.0, `config/nvim/LICENSE`).
- O restante deste repositório: [GPL-3.0](LICENSE).
