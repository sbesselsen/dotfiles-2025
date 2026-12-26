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

install_starship() (
    case "$manager" in
        apk) arch=$(apk --print-arch) ;;
        apt) arch=$(dpkg --print-architecture) ;;
    esac

    # Use the static Linux releases; they work on both Ubuntu and Alpine.
    version=1.22.1
    case "$arch" in
        amd64|x86_64)
            target=x86_64-unknown-linux-musl
            checksum=62c91b5ecc7f8c8c6ea7ffea42a98bd2e6a2d29daf61562fac04daece18a6461
            ;;
        arm64|aarch64)
            target=aarch64-unknown-linux-musl
            checksum=b82edd21060f3ed112460442c48a3a9545c8dbf3b564154441f4e6b58eacc387
            ;;
        armhf|armv7)
            target=arm-unknown-linux-musleabihf
            checksum=41dd34b405eca3cd9258879c5f43e1f34461e1c9ab0a5308d6df33024e6a853a
            ;;
        i386|x86)
            target=i686-unknown-linux-musl
            checksum=71668f4ee6bbf04c449e820ca06b2afb529d87458ff7bf1b1bab0cd5bb4ad4b8
            ;;
        *) printf 'No Starship package or upstream binary available for %s.\n' "$arch" >&2; exit 1 ;;
    esac

    download_dir=$(mktemp -d)
    printf 'Installing Starship %s from its upstream release.\n' "$version"
    archive="starship-$target.tar.gz"
    archive_path="$download_dir/$archive"

    status=0
    curl -fsSL "https://github.com/starship/starship/releases/download/v$version/$archive" -o "$archive_path" &&
        printf '%s  %s\n' "$checksum" "$archive_path" | sha256sum -c - &&
        tar -xzf "$archive_path" -C "$download_dir" starship &&
        elevate mkdir -p /usr/local/bin &&
        elevate install -m 0755 "$download_dir/starship" /usr/local/bin/starship ||
        status=$?

    rm -rf -- "$download_dir"
    exit "$status"
)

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
for alternatives in asdf bat btop 'eza exa' 'fd fd-find' fzf jq pv ripgrep shellcheck 'tealdeer tldr'; do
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

if ! command -v starship >/dev/null 2>&1 && available starship; then
    set -- "$@" starship
fi

# For older Alpine fzf releases without built-in Zsh integration.
if [ "$manager" = apk ] && available fzf && available fzf-zsh-plugin; then
    set -- "$@" fzf-zsh-plugin
fi

case "$manager" in
    apk) elevate apk add "$@" ;;
    # Minimal Ubuntu/Debian images exclude docs, including older fzf's Zsh scripts.
    apt) elevate apt-get -o 'DPkg::Options::=--path-include=/usr/share/doc/fzf/examples/*' install -y "$@" ;;
esac

if ! command -v starship >/dev/null 2>&1; then
    install_starship
fi
