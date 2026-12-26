#!/bin/sh
set -eu

if command -v bat >/dev/null 2>&1; then
    bat=bat
elif command -v batcat >/dev/null 2>&1; then
    bat=batcat
else
    exit 0
fi

config_dir=$("$bat" --config-dir)
cache_dir=$("$bat" --cache-dir)
theme="$config_dir/themes/Catppuccin Frappe.tmTheme"
cache="$cache_dir/themes.bin"

if [ -f "$theme" ] && { [ ! -f "$cache" ] || [ "$theme" -nt "$cache" ]; }; then
    "$bat" cache --build
fi
