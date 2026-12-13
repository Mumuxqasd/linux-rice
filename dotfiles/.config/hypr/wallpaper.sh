#!/usr/bin/env bash
set -e

command -v awww >/dev/null && command -v awww-daemon >/dev/null || exit 0

if ! awww query >/dev/null 2>&1; then
    awww-daemon &
    for ((attempt = 0; attempt < 50; attempt++)); do
        awww query >/dev/null 2>&1 && break
        sleep 0.1
    done
fi

awww img -- "$HOME/.config/hypr/leaf-dark.jpg"
