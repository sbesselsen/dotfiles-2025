#!/bin/sh
# Optional machine setup. Run chezmoi separately to install the dotfiles.
set -eu

elevate() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    elif command -v doas >/dev/null 2>&1; then
        doas "$@"
    else
        echo 'Run this as root or install and configure sudo or doas.' >&2
        return 1
    fi
}

if command -v apk >/dev/null 2>&1; then
    manager=apk
    elevate apk update
elif command -v apt-get >/dev/null 2>&1; then
    manager=apt
    elevate apt-get update
elif command -v brew >/dev/null 2>&1; then
    brew install asdf bat btop curl eza fd fzf git jq pv ripgrep shellcheck starship tealdeer wget
    exit
else
    echo 'No supported package manager found (apk, apt-get, or brew).' >&2
    exit 1
fi

available() {
    case "$manager" in
        apk) apk search -x -q "$1" | grep -Fxq "$1" ;;
        apt) apt-cache show --no-all-versions "$1" 2>/dev/null | grep -Fxq "Package: $1" ;;
    esac
}

set -- bash ca-certificates curl git less wget zsh

# Pick the first available name from each group using only enabled repositories.
for alternatives in asdf bat btop 'eza exa' 'fd fd-find' fzf jq pv ripgrep shellcheck starship 'tealdeer tldr'; do
    selected=
    for package in $alternatives; do
        if available "$package"; then
            selected=$package
            set -- "$@" "$package"
            break
        fi
    done
    if [ -z "$selected" ]; then
        printf 'Skipping unavailable package: %s\n' "$alternatives" >&2
    fi
done

# For older Alpine fzf releases without built-in Zsh integration.
if [ "$manager" = apk ] && available fzf && available fzf-zsh-plugin; then
    set -- "$@" fzf-zsh-plugin
fi

case "$manager" in
    apk) elevate apk add "$@" ;;
    # Minimal Ubuntu/Debian images exclude docs, including older fzf's Zsh scripts.
    apt) elevate apt-get -o 'DPkg::Options::=--path-include=/usr/share/doc/fzf/examples/*' install -y "$@" ;;
esac
