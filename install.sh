#!/usr/bin/env bash
# work-profile: instala o ambiente Hyprland (end-4 + fork end4-pC) num Ubuntu 26.04.
#
# Uso:
#   ./install.sh               roda todos os passos que ainda não terminaram
#   ./install.sh --list        mostra os passos e o que já foi feito
#   ./install.sh --only PASSO  roda (de novo) só um passo
#   ./install.sh --from PASSO  roda a partir de um passo, refazendo os seguintes
#
# Rode num terminal de verdade (o instalador do end-4 pede confirmações e senha).
# Não rode como root: o script chama sudo quando precisa.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/work-profile"
DONE_DIR="$STATE_DIR/done"
MANIFESTS="$STATE_DIR/manifests"
LOGS="$STATE_DIR/logs"
SRC="${XDG_CACHE_HOME:-$HOME/.cache}/work-profile/src"   # em disco: o /tmp do Ubuntu é RAM
DL="${XDG_CACHE_HOME:-$HOME/.cache}/work-profile/downloads"
TS="$(date +%Y%m%d-%H%M%S)"
JOBS=$(( $(nproc) / 2 )); (( JOBS < 2 )) && JOBS=2; (( JOBS > 6 )) && JOBS=6

# --- versões fixadas -------------------------------------------------------
DOTS_REPO=https://github.com/end-4/dots-hyprland
DOTS_COMMIT=21733c3ca7f4edc20faafedea844dc96002c6f7f
FORK_REPO=https://github.com/pctrade/end4-pC
FORK_COMMIT=a28f6f7035e785fc61eee6cc004f8508779a9776
QUICKSHELL_COMMIT=4f508be500dea6e5732cc3d50382a0048b17e7b1
TELA_COMMIT=a1fffc5bfab716bd022dd228ee96fe3965cdb33d

# nome|repositório|tag-ou-commit|sistema de build|argumentos extras
BUILD_STEPS=(
  "wayland-protocols|https://gitlab.freedesktop.org/wayland/wayland-protocols.git|1.50|meson|-Dtests=false"
  "hyprland-protocols|https://github.com/hyprwm/hyprland-protocols|v0.8.0|cmake|"
  "hyprwayland-scanner|https://github.com/hyprwm/hyprwayland-scanner|v0.4.6|cmake|"
  "hyprutils|https://github.com/hyprwm/hyprutils|v0.14.4|cmake|-DBUILD_TESTING=OFF"
  "hyprlang|https://github.com/hyprwm/hyprlang|v0.6.8|cmake|-DBUILD_TESTING=OFF"
  "hyprcursor|https://github.com/hyprwm/hyprcursor|v0.1.14|cmake|"
  "hyprgraphics|https://github.com/hyprwm/hyprgraphics|v0.7.0|cmake|-DBUILD_TESTING=OFF"
  "aquamarine|https://github.com/hyprwm/aquamarine|v0.16.0|cmake|-DBUILD_TESTING=OFF"
  "hyprwire|https://github.com/hyprwm/hyprwire|v0.3.1|cmake|-DBUILD_TESTING=OFF"
  "Hyprland|https://github.com/hyprwm/Hyprland|v0.57.2|cmake|-DNO_TESTS=ON -DBUILD_TESTING=OFF"
  "hyprsunset|https://github.com/hyprwm/hyprsunset|v0.4.0|cmake|"
  "cpptrace|https://github.com/jeremy-rifkin/cpptrace|v1.0.4|cmake|-DBUILD_SHARED_LIBS=ON -DCPPTRACE_UNWIND_WITH_LIBUNWIND=ON -DCPPTRACE_USE_EXTERNAL_LIBDWARF=ON -DCPPTRACE_FIND_LIBDWARF_WITH_PKGCONFIG=ON -DCPPTRACE_USE_EXTERNAL_ZSTD=ON"
  "quickshell|https://git.outfoxxed.me/quickshell/quickshell.git|$QUICKSHELL_COMMIT|cmake|-DCMAKE_BUILD_TYPE=RelWithDebInfo -DDISTRIBUTOR=work-profile -DDISTRIBUTOR_DEBUGINFO_AVAILABLE=NO -DINSTALL_QMLDIR=@QMLDIR@"
  "hyprtoolkit|https://github.com/hyprwm/hyprtoolkit|v0.7.0|cmake|"
  "hyprland-guiutils|https://github.com/hyprwm/hyprland-guiutils|v0.2.2|cmake|"
  "hypridle|https://github.com/hyprwm/hypridle|v0.1.8|cmake|"
  "hyprlock|https://github.com/hyprwm/hyprlock|v0.9.7|cmake|"
  "hyprpicker|https://github.com/hyprwm/hyprpicker|v0.4.8|cmake|"
  "xdg-desktop-portal-hyprland|https://github.com/hyprwm/xdg-desktop-portal-hyprland|v1.5.0|cmake|-DCMAKE_INSTALL_LIBEXECDIR=/usr/local/libexec"
)

# url|sha256|nome local
DOWNLOADS=(
  "https://github.com/InioX/matugen/releases/download/v4.2.0/matugen-4.2.0-x86_64.tar.gz|a2e3b50e49ed6439999ba3c252ed04fabd98ee4e9d12e5e5dff2e66370569751|matugen.tar.gz"
  "https://github.com/astral-sh/uv/releases/download/0.13.10/uv-x86_64-unknown-linux-gnu.tar.gz|bf65ac1a0af10f92c522d91ac096c7c0a39657647b155577e7836c2cbbb4526c|uv.tar.gz"
  "https://github.com/mikefarah/yq/releases/download/v4.54.3/yq_linux_amd64|129534601871538efe0ba4c5e62a34fb1d5f469bcb975c4fddeb467d82974973|yq"
  "https://raw.githubusercontent.com/Gustash/Hyprshot/1.3.0/hyprshot|6f7c7633b6f611eee03626c17d3d5863ae0cf2ee2da581a2dc166fd23e47dd49|hyprshot"
  "https://github.com/Bali10050/Darkly/releases/download/v0.5.49/darkly-0.5.49_kubuntu-26.04_amd64.deb|e7eebd255ca2f05c05ea6fdce7ef8ba17f1d2a6a7dc8c5a84d3b14d903cd81a4|darkly.deb"
  "https://github.com/lassekongo83/adw-gtk3/releases/download/v6.5/adw-gtk3v6.5.tar.xz|a81780fadfc432be0fc3d89c4ebb41aa28e4f032d42c36f9789c57dd10cfa41c|adw-gtk3.tar.xz"
  "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz|04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf|JetBrainsMono.tar.xz"
  "https://github.com/H3rmt/hyprshell/releases/download/v4.10.10/hyprshell-4.10.10-x86_64.tar.zst|0c83f4c4ff4578b144f646ddfb38212866aa2d90f0adf2447fac993e8a1382b6|hyprshell.tar.zst"
  "https://raw.githubusercontent.com/google/fonts/765b99f8e53c5919b24c2dac03ee16c835a9b197/ofl/rubik/Rubik%5Bwght%5D.ttf|1b3a7437ba2af80e465e773ed60c5036d1ba6ace492d89046dbcf18fb31e4e88|Rubik[wght].ttf"
  "https://raw.githubusercontent.com/google/fonts/765b99f8e53c5919b24c2dac03ee16c835a9b197/ofl/rubik/Rubik-Italic%5Bwght%5D.ttf|08c6c4018a5ada8b517407b46897e46cf6ebb106853fbd3e89addb51d3b59c62|Rubik-Italic[wght].ttf"
  "https://raw.githubusercontent.com/google/fonts/d81dbc630ed0e3cfd8d1af36893674157c2e6b88/ofl/readexpro/ReadexPro%5BHEXP%2Cwght%5D.ttf|268bba7e1e8f3b14d798b3fb0e40ebaa3fc39308c9ac0020e2faf6df181cc30e|ReadexPro[HEXP,wght].ttf"
  "https://raw.githubusercontent.com/google/fonts/bd8f81ddb5c74d5c8897b36ad88b440266245103/ofl/googlesansflex/GoogleSansFlex%5BROND%2Copsz%2Cslnt%2Cwdth%2Cwght%5D.ttf|a9ac770798857d5e8ac593ced42b22e40a7c08cec98319f92b0eccc2783a77ba|GoogleSansFlex[ROND,opsz,slnt,wdth,wght].ttf"
  "https://raw.githubusercontent.com/google/material-design-icons/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsOutlined%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf|f7837ba8573d9a7a74931618ced8307bc81f96d49af296bf6c8052c772ed5282|MaterialSymbolsOutlined[FILL,GRAD,opsz,wght].ttf"
  "https://raw.githubusercontent.com/google/material-design-icons/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf|7e74e36533ccee12c2b81e75bfcf3ccf123d3bb7e7e46d65d94445f23db0c97c|MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf"
  "https://raw.githubusercontent.com/google/material-design-icons/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsSharp%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf|1fd72f99ec1f44ec461c74f99341c1dcfa8c140d7087a2902e747d4ee01e379b|MaterialSymbolsSharp[FILL,GRAD,opsz,wght].ttf"
)

STEPS=(preflight apt build extras dots fork config finalize)

# --- utilidades --------------------------------------------------------------
c_info=$'\e[1;34m'; c_ok=$'\e[1;32m'; c_warn=$'\e[1;33m'; c_err=$'\e[1;31m'; c_off=$'\e[0m'
info() { printf '%s==>%s %s\n' "$c_info" "$c_off" "$*"; }
ok()   { printf '%s ok%s %s\n' "$c_ok" "$c_off" "$*"; }
warn() { printf '%s!! %s%s\n' "$c_warn" "$*" "$c_off"; }
die()  { printf '%sERRO:%s %s\n' "$c_err" "$c_off" "$*" >&2; exit 1; }

is_done()   { [[ -f "$DONE_DIR/$1" ]]; }
mark_done() { mkdir -p "$DONE_DIR"; date -Is > "$DONE_DIR/$1"; }

# Copia $1 para $2, guardando o que já existia em $2.bak-<data>.
install_with_backup() {
  local src="$1" dst="$2"
  if [[ -e "$dst" ]] && ! cmp -s "$src" "$dst"; then
    cp -a "$dst" "$dst.bak-$TS"
    echo "  backup: $dst.bak-$TS"
  fi
  mkdir -p "$(dirname "$dst")"
  cp -a "$src" "$dst"
}

fetch_verified() { # url sha256 nome
  local url="$1" sha="$2" name="$3" out="$DL/$3"
  mkdir -p "$DL"
  if [[ ! -f "$out" ]] || ! echo "$sha  $out" | sha256sum -c --status; then
    curl -fsSL --retry 3 -o "$out.part" "$url" || die "falha ao baixar $url"
    mv "$out.part" "$out"
  fi
  echo "$sha  $out" | sha256sum -c --status || { rm -f "$out"; die "checksum não confere: $name"; }
}

git_checkout() { # repo ref destino
  local repo="$1" ref="$2" dst="$3"
  if [[ ! -d "$dst/.git" ]]; then
    rm -rf "$dst"; git init -q "$dst"; git -C "$dst" remote add origin "$repo"
  fi
  git -C "$dst" fetch -q --depth 1 origin "$ref" 2>/dev/null \
    || git -C "$dst" fetch -q --depth 1 origin "refs/tags/$ref" \
    || die "não consegui baixar $repo@$ref"
  git -C "$dst" -c advice.detachedHead=false checkout -q --force FETCH_HEAD
  git -C "$dst" submodule update -q --init --recursive || die "submódulos de $repo"
}

# --- passos ------------------------------------------------------------------
step_preflight() {
  [[ $EUID -ne 0 ]] || die "não rode como root; o script chama sudo quando precisa."
  [[ "$(uname -m)" == x86_64 ]] || die "só x86_64 é suportado."
  . /etc/os-release
  [[ "${ID:-}" == ubuntu && "${VERSION_ID:-}" == 26.04 ]] \
    || die "feito para Ubuntu 26.04 (encontrado: ${PRETTY_NAME:-?})."
  [[ -t 0 && -t 1 ]] || die "rode num terminal interativo (o instalador do end-4 faz perguntas)."
  local free_gb; free_gb=$(( $(df -Pk "$HOME" | awk 'NR==2{print $4}') / 1024 / 1024 ))
  (( free_gb >= 15 )) || die "precisa de pelo menos 15 GB livres no home (tem ${free_gb} GB)."
  command -v sudo >/dev/null || die "sudo não encontrado."
  sudo -v || die "sudo é necessário."
  curl -fsS -o /dev/null https://github.com || die "sem acesso ao GitHub."
  ok "Ubuntu 26.04, x86_64, ${free_gb} GB livres, sudo e rede ok"
}

step_apt() {
  local pk; pk=$(sed 's/#.*//' "$REPO_DIR/packages/apt.txt" | tr -s ' \n' ' ')
  sudo apt-get update
  # shellcheck disable=SC2086
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y $pk
  # versões antigas do apt conflitariam com as compiladas em /usr/local
  sudo apt-get remove -y hypridle hyprlock hyprpicker xdg-desktop-portal-hyprland 2>/dev/null || true
  # o pacote hypridle habilitava o serviço em toda sessão gráfica (inclusive GNOME)
  sudo rm -f /etc/systemd/user/graphical-session.target.wants/hypridle.service
}

build_one() { # nome repo ref sistema args
  local name="$1" repo="$2" ref="$3" sys="$4" args="$5" dir="$SRC/$1"
  local qmldir; qmldir=$(/usr/lib/qt6/bin/qtpaths6 --query QT_INSTALL_QML)
  args="${args//@QMLDIR@/$qmldir}"
  git_checkout "$repo" "$ref" "$dir"
  rm -rf "$dir/build"
  (
    cd "$dir"
    export CC=gcc-16 CXX=g++-16   # Hyprland 0.57 usa std::ranges::starts_with (libstdc++ 16)
    if [[ "$sys" == meson ]]; then
      # shellcheck disable=SC2086
      meson setup build --prefix=/usr/local --buildtype=release $args
      ninja -C build -j"$JOBS"
      sudo meson install -C build
      cp build/meson-logs/install-log.txt "$MANIFESTS/$name.manifest"
    else
      # shellcheck disable=SC2086
      cmake -G Ninja -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local $args
      cmake --build build -j"$JOBS"
      sudo cmake --install build
      cp build/install_manifest.txt "$MANIFESTS/$name.manifest"
    fi
  )
  sudo ldconfig
  rm -rf "$dir/build"   # o build do Hyprland/Quickshell passa de 2 GB cada
}

step_build() {
  mkdir -p "$SRC" "$MANIFESTS" "$LOGS"
  local s name repo ref sys args
  for s in "${BUILD_STEPS[@]}"; do
    IFS='|' read -r name repo ref sys args <<<"$s"
    if is_done "build-$name"; then ok "$name (já compilado)"; continue; fi
    info "compilando $name ($ref) — log: $LOGS/$name.log"
    if ! build_one "$name" "$repo" "$ref" "$sys" "$args" >"$LOGS/$name.log" 2>&1; then
      tail -30 "$LOGS/$name.log"
      die "falhou ao compilar $name. Corrija e rode ./install.sh de novo (ele continua daqui)."
    fi
    mark_done "build-$name"; ok "$name"
  done
  # sessão via uwsm não funciona sem o uwsm instalado; fica só a sessão "Hyprland"
  sudo rm -f /usr/local/share/wayland-sessions/hyprland-uwsm.desktop
  Hyprland --version | head -1
}

step_extras() {
  local s url sha name
  for s in "${DOWNLOADS[@]}"; do
    IFS='|' read -r url sha name <<<"$s"
    fetch_verified "$url" "$sha" "$name"
  done
  local x; x=$(mktemp -d); trap 'rm -rf "$x"' RETURN
  tar -xzf "$DL/matugen.tar.gz" -C "$x"; tar -xzf "$DL/uv.tar.gz" -C "$x"
  sudo install -m755 "$x/matugen" "$x/uv-x86_64-unknown-linux-gnu/uv" "$x/uv-x86_64-unknown-linux-gnu/uvx" \
    "$DL/yq" "$DL/hyprshot" /usr/local/bin/
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "$DL/darkly.deb"
  tar -xJf "$DL/adw-gtk3.tar.xz" -C "$x"
  sudo mkdir -p /usr/local/share/themes && sudo cp -r "$x/adw-gtk3" "$x/adw-gtk3-dark" /usr/local/share/themes/
  mkdir -p "$x/jbm" && tar -xJf "$DL/JetBrainsMono.tar.xz" -C "$x/jbm"
  sudo install -Dm644 -t /usr/local/share/fonts/JetBrainsMonoNerd "$x"/jbm/*.ttf
  sudo install -Dm644 -t /usr/local/share/fonts/illogical-impulse "$DL"/*.ttf
  sudo fc-cache -f >/dev/null
  # hyprshell (alternador Super+Tab): binário e temas no home do usuário
  mkdir -p "$x/hs" && tar --zstd -xf "$DL/hyprshell.tar.zst" -C "$x/hs"
  install -Dm755 "$x/hs/hyprshell" "$HOME/.local/bin/hyprshell"
  mkdir -p "$HOME/.local/share/hyprshell" && tar -xf "$x/hs/usr-share.tar" -C "$HOME/.local/share/hyprshell"
  # ícones Tela (o shell gera as variantes coloridas a partir dele)
  git_checkout https://github.com/vinceliuice/Tela-icon-theme "$TELA_COMMIT" "$SRC/Tela-icon-theme"
  bash "$SRC/Tela-icon-theme/install.sh" -d "$HOME/.local/share/icons" >/dev/null
  ok "matugen, uv, yq, hyprshot, darkly, adw-gtk3, fontes, hyprshell e Tela"
}

step_dots() {
  local d="$SRC/dots-hyprland"
  git_checkout "$DOTS_REPO" "$DOTS_COMMIT" "$d"
  # O Ubuntu é detectado como "debian" e o setup força INSTALL_VIA_NIX=true; as
  # dependências já foram instaladas nativamente (passos apt/build/extras).
  sed -i '/OS_DISTRO_ID" == "debian"/,/print_os_group_id_functions/ s/^\(\s*\)INSTALL_VIA_NIX=true/\1: # INSTALL_VIA_NIX=true (work-profile: deps nativas)/' \
    "$d/sdata/lib/dist-determine.sh"
  grep -q 'work-profile: deps nativas' "$d/sdata/lib/dist-determine.sh" || die "patch do INSTALL_VIA_NIX não aplicou"
  info "rodando o instalador do end-4 (pode pedir a senha do sudo; responda o que ele perguntar)"
  ( cd "$d" && ./setup install --skip-alldeps -f )
}

step_fork() {
  local f="$HOME/.config/quickshell/end4-pC"
  if [[ -d "$f" && ! -d "$f/.git" ]]; then mv "$f" "$f.bak-$TS"; fi
  git_checkout "$FORK_REPO" "$FORK_COMMIT" "$f"
  local p
  for p in "$REPO_DIR"/patches/end4-pC/*.patch; do
    if git -C "$f" apply --reverse --check "$p" 2>/dev/null; then ok "já aplicado: $(basename "$p")"; continue; fi
    git -C "$f" apply --check "$p" || die "patch não aplica: $(basename "$p")"
    git -C "$f" apply "$p"; ok "patch: $(basename "$p")"
  done
}

step_config() {
  local videos; videos=$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Videos")
  local src rel dst
  while IFS= read -r -d '' src; do
    rel="${src#"$REPO_DIR/config/"}"; dst="$HOME/.config/$rel"
    install_with_backup "$src" "$dst"
  done < <(find "$REPO_DIR/config" -type f -print0)
  # marcadores __HOME__ / __VIDEOS__ nos arquivos copiados
  local f
  while IFS= read -r -d '' src; do
    f="$HOME/.config/${src#"$REPO_DIR/config/"}"
    grep -q '__HOME__\|__VIDEOS__' "$f" 2>/dev/null && sed -i -e "s|__HOME__|$HOME|g" -e "s|__VIDEOS__|$videos|g" "$f"
  done < <(grep -rlZ '__HOME__\|__VIDEOS__' "$REPO_DIR/config")
  chmod +x "$HOME/.config/hypr/custom/scripts/"*.sh "$HOME/.config/fastfetch/make-logo.sh" "$HOME"/.config/tmux/scripts/*.sh
  # ~/.local/bin no PATH do fish (hyprshell e afins ficam lá)
  fish -c 'fish_add_path -U ~/.local/bin' 2>/dev/null || true
  ok "configs aplicadas (o que existia ficou como .bak-$TS)"
}

step_finalize() {
  Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua" 2>&1 | tail -1
  cat <<EOF

${c_ok}Pronto.${c_off} Próximos passos:
  1. Saia da sessão. No login, clique no seu usuário, depois na engrenagem ⚙
     (canto inferior direito) e escolha "Hyprland".
  2. No 1º login as cores são geradas a partir do wallpaper padrão (uns segundos).
  3. Atalhos: Super+/ lista todos. Super+Tab alterna janelas, Ctrl+Super+T troca o wallpaper.
  4. Monitores: veja ~/.config/hypr/monitors.example.lua se quiser fixar posições/escala.
  5. O GNOME continua disponível na mesma engrenagem.

Desinstalar o que foi compilado: os arquivos de cada pacote estão em
  $MANIFESTS/*.manifest
EOF
}

# --- main --------------------------------------------------------------------
run_step() {
  local s="$1"
  info "passo: $s"
  "step_$s"
  mark_done "$s"
}

usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; }

main() {
  mkdir -p "$STATE_DIR" "$MANIFESTS" "$LOGS"
  case "${1:-}" in
    --list)
      local s; for s in "${STEPS[@]}"; do
        if is_done "$s"; then echo "  [x] $s"; else echo "  [ ] $s"; fi
      done ;;
    --only)
      [[ -n "${2:-}" ]] || die "--only precisa do nome do passo"
      [[ " ${STEPS[*]} " == *" $2 "* ]] || die "passo desconhecido: $2"
      [[ "$2" == preflight ]] || step_preflight
      run_step "$2" ;;
    --from)
      [[ " ${STEPS[*]} " == *" ${2:-} "* ]] || die "passo desconhecido: ${2:-}"
      local s started=false
      for s in "${STEPS[@]}"; do
        [[ "$s" == "$2" ]] && started=true
        $started || continue
        rm -f "$DONE_DIR/$s"; [[ "$s" == build ]] && rm -f "$DONE_DIR"/build-*
      done
      main ;;
    -h|--help) usage ;;
    "")
      local s
      step_preflight
      for s in "${STEPS[@]}"; do
        [[ "$s" == preflight ]] && continue
        if [[ "$s" != finalize ]] && is_done "$s"; then ok "$s (já feito)"; continue; fi
        run_step "$s"
      done ;;
    *) usage; exit 1 ;;
  esac
}

main "$@"
