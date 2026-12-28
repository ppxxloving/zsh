#!/usr/bin/env bash
# 一键复用 zsh 配置：安装 Oh My Zsh、主题/插件，并链接配置文件。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OH_MY_ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$OH_MY_ZSH_DIR/custom}"

log()  { printf '\033[1;34m[zsh-config]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[zsh-config]\033[0m %s\n' "$*" >&2; }

# ---------- 1. 基础依赖 ----------
install_base_packages() {
  local missing=()
  command -v git >/dev/null 2>&1 || missing+=(git)
  command -v zsh >/dev/null 2>&1 || missing+=(zsh)

  if ((${#missing[@]} == 0)); then
    return
  fi

  if command -v sudo >/dev/null 2>&1; then
    if command -v apt-get >/dev/null 2>&1; then
      log "安装基础依赖: ${missing[*]}"
      sudo apt-get update
      sudo apt-get install -y "${missing[@]}"
    elif command -v dnf >/dev/null 2>&1; then
      log "安装基础依赖: ${missing[*]}"
      sudo dnf install -y "${missing[@]}"
    elif command -v pacman >/dev/null 2>&1; then
      log "安装基础依赖: ${missing[*]}"
      sudo pacman -S --needed --noconfirm "${missing[@]}"
    elif command -v brew >/dev/null 2>&1; then
      log "安装基础依赖: ${missing[*]}"
      brew install "${missing[@]}"
    else
      warn "请先手动安装: ${missing[*]}"
      exit 1
    fi
  else
    warn "缺少 ${missing[*]}，且未找到 sudo，请手动安装后重试。"
    exit 1
  fi
}

install_eza() {
  if command -v eza >/dev/null 2>&1; then
    return
  fi
  log "尝试安装 eza（ls 的替代品）..."
  if command -v brew >/dev/null 2>&1; then
    brew install eza || warn "eza 安装失败，请稍后手动安装。"
  elif command -v apt-get >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y eza || warn "eza 安装失败，请稍后手动安装（Ubuntu 24.04+ 可用 apt install eza）。"
  elif command -v dnf >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
    sudo dnf install -y eza || warn "eza 安装失败，请稍后手动安装。"
  elif command -v pacman >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm eza || warn "eza 安装失败，请稍后手动安装。"
  else
    warn "未能自动安装 eza，请手动安装。"
  fi
}

clone_if_missing() {
  local url="$1" dest="$2" name="$3"
  if [[ -d "$dest/.git" ]]; then
    log "已存在，跳过: $name"
  else
    log "下载 $name..."
    mkdir -p "$(dirname "$dest")"
    git clone --depth=1 "$url" "$dest"
  fi
}

install_base_packages
install_eza

# ---------- 2. Oh My Zsh ----------
if [[ ! -d "$OH_MY_ZSH_DIR" ]]; then
  log "安装 Oh My Zsh..."
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$OH_MY_ZSH_DIR"
else
  log "已存在 Oh My Zsh，跳过。"
fi

# ---------- 3. 主题与插件 ----------
clone_if_missing https://github.com/romkatv/powerlevel10k.git \
  "$ZSH_CUSTOM_DIR/themes/powerlevel10k" "powerlevel10k 主题"
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git \
  "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions" "zsh-autosuggestions"
clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting" "zsh-syntax-highlighting"
clone_if_missing https://github.com/hlissner/zsh-autopair.git \
  "$ZSH_CUSTOM_DIR/plugins/zsh-autopair" "zsh-autopair"

# ---------- 4. 链接配置文件 ----------
link_file() {
  local src_name="$1"
  local dest_name="$2"
  local src="$REPO_DIR/$src_name"
  local dest="$HOME/$dest_name"

  if [[ ! -f "$src" ]]; then
    warn "缺少文件 $src，跳过。"
    return
  fi

  if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
    log "已链接: ~/$dest_name"
    return
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    warn "已备份原文件: ~/$dest_name -> $backup"
  fi

  ln -s "$src" "$dest"
  log "已链接: ~/$dest_name -> $src"
}

link_file zshrc .zshrc
link_file p10k.zsh .p10k.zsh
link_file zshenv .zshenv

# ---------- 5. 切换默认 shell ----------
if [[ "${SKIP_SHELL_CHANGE:-0}" != "1" ]] && command -v zsh >/dev/null 2>&1; then
  zsh_path="$(command -v zsh)"
  if [[ "${SHELL:-}" != "$zsh_path" ]]; then
    log "设置默认 shell 为 zsh..."
    chsh -s "$zsh_path" || warn "修改默认 shell 失败，可手动执行: chsh -s $zsh_path"
  fi
fi

log "安装完成！请重新打开终端，或执行: exec zsh"
