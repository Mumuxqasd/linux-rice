#!/usr/bin/env bash

command -v powerprofilesctl >/dev/null || exit 0

# Имена профилей, как их видит система
PROFILE_SAVER="power-saver"
PROFILE_BALANCED="balanced"
PROFILE_PERF="performance"

# Красивые названия для отображения в списке
NAME_SAVER="🌿 Энергосбережение"
NAME_BALANCED="🍂 Сбалансированный"
NAME_PERF="🍁 Производительный"

# 1. ОБРАБОТКА ВЫБОРА (если скрипт вызван с аргументом)
if [ -n "${1:-}" ]; then
    case "$1" in
        *"$NAME_SAVER"*)
            powerprofilesctl set "$PROFILE_SAVER"
            ;;
        *"$NAME_BALANCED"*)
            powerprofilesctl set "$PROFILE_BALANCED"
            ;;
        *"$NAME_PERF"*)
            powerprofilesctl set "$PROFILE_PERF"
            ;;
    esac
    exit "$?"
fi

# 2. ОТРИСОВКА МЕНЮ (если скрипт вызван без аргументов)
CURRENT_PROFILE=$(powerprofilesctl get | tr -d '[:space:]')

case "$CURRENT_PROFILE" in
    "$PROFILE_SAVER")
        echo -e "● $NAME_SAVER [Активен]\n$NAME_BALANCED\n$NAME_PERF"
        ;;
    "$PROFILE_BALANCED")
        echo -e "$NAME_SAVER\n● $NAME_BALANCED [Активен]\n$NAME_PERF"
        ;;
    "$PROFILE_PERF")
        echo -e "$NAME_SAVER\n$NAME_BALANCED\n● $NAME_PERF [Активен]"
        ;;
    *)
        # Фолбэк, если что-то пошло не так
        echo -e "$NAME_SAVER\n$NAME_BALANCED\n$NAME_PERF"
        ;;
esac
