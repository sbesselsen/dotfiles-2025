#!/bin/sh
set -eu

source_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
"$source_dir/install.sh"

export PATH="$HOME/.local/bin:$PATH"
if ! command -v chezmoi >/dev/null 2>&1; then
    installer=$(curl -fsSL https://get.chezmoi.io)
    sh -c "$installer" -- -b "$HOME/.local/bin" -t v2.75.0
fi

chezmoi --source "$source_dir" apply
