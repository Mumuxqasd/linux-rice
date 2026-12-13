#!/bin/bash

# Сбор метрик CPU
cpu_usage=$(vmstat 1 2 | tail -n1 | awk '{print 100 - $15}')
cpu_temp=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -n1 | awk '{print int($1/1000)}')
[ -z "$cpu_temp" ] && cpu_temp="N/A"

# Сбор метрик RAM
ram_data=$(free -m | awk '/Mem:/ {printf "%.1f/%.1f", $3/1024, $2/1024}')
ram_percent=$(free | awk '/Mem:/ {print int($3/$2 * 100)}')

# Сбор метрик GPU
if command -v nvidia-smi &> /dev/null; then
    gpu_data=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits 2>/dev/null)
    if [ -n "$gpu_data" ]; then
        gpu_usage="$(echo "$gpu_data" | awk -F', ' '{print $1}')%"
        gpu_temp="$(echo "$gpu_data" | awk -F', ' '{print $2}')°C"
    else
        gpu_usage="0% (Sleep)"
        gpu_temp="─"
    fi
else
    gpu_usage="N/A"
    gpu_temp="─"
fi

# Проверка Turbo Boost (Intel)
turbo_status="Неизвестно"
turbo_file="/sys/devices/system/cpu/intel_pstate/no_turbo"
if [ -f "$turbo_file" ]; then
    no_turbo=$(cat "$turbo_file")
    if [ "$no_turbo" = "0" ]; then
        turbo_status="<span color='#0BDA51'><b>Вкл</b></span>"
    else
        turbo_status="<span color='#ff5e5e'><b>Выкл</b></span>"
    fi
fi

# ==============================================================================
# НОВЫЙ БЛОК: Определение текущего профиля питания
# ==============================================================================
power_profile="N/A"
profile_icon=""

if command -v powerprofilesctl &> /dev/null; then
    # Получаем активный профиль от power-profiles-daemon
    raw_profile=$(powerprofilesctl get)
    case "$raw_profile" in
        "performance")
            power_profile="<span color='#ff5e5e'><b>Performance</b></span>"
            profile_icon="🍁"
            ;;
        "balanced")
            power_profile="<span color='#0BDA51'><b>Balanced</b></span>"
            profile_icon="🍂"
            ;;
        "power-saver")
            power_profile="<span color='#a7db6d'><b>Power Saver</b></span>"
            profile_icon="🌿"
            ;;
        *)
            power_profile="<span color='#ffffff'><b>$raw_profile</b></span>"
            ;;
    esac
elif command -v tlp-stat &> /dev/null; then
    # Альтернатива, если используется TLP (проверка режима Батарея/Сеть)
    if tlp-stat -s | grep -q "mode = battery"; then
        power_profile="<span color='#a7db6d'><b>TLP: Battery</b></span>"
        profile_icon="🔋"
    else
        power_profile="<span color='#0BDA51'><b>TLP: AC</b></span>"
        profile_icon="🔌"
    fi
fi
# ==============================================================================

# Сбор скорости вентиляторов (ASUS TUF)
fan_cpu="N/A"
fan_gpu="N/A"

if [ -d /sys/devices/platform/asus-nb-wmi/hwmon ]; then
    hwmon_dir=$(ls /sys/devices/platform/asus-nb-wmi/hwmon)
    fan_cpu=$(cat /sys/devices/platform/asus-nb-wmi/hwmon/${hwmon_dir}/fan1_input 2>/dev/null)
    fan_gpu=$(cat /sys/devices/platform/asus-nb-wmi/hwmon/${hwmon_dir}/fan2_input 2>/dev/null)
elif [ -d /sys/class/hwmon ]; then
    for dev in /sys/class/hwmon/hwmon*; do
        if [ -f "$dev/name" ] && grep -q "asus" "$dev/name"; then
            [ -f "$dev/fan1_input" ] && fan_cpu=$(cat "$dev/fan1_input")
            [ -f "$dev/fan2_input" ] && fan_gpu=$(cat "$dev/fan2_input")
            break
        fi
    done
fi

if { [ -z "$fan_cpu" ] || [ "$fan_cpu" = "N/A" ]; } && command -v sensors &> /dev/null; then
    fan_cpu=$(sensors 2>/dev/null | awk '/cpu_fan|fan1/ {print $2}' | head -n1)
    fan_gpu=$(sensors 2>/dev/null | awk '/gpu_fan|fan2/ {print $2}' | head -n1)
fi

[ -z "$fan_cpu" ] && fan_cpu="0"
[ -z "$fan_gpu" ] && fan_gpu="0"

# Сбор метрик Батареи
bat_dir=""
[ -d /sys/class/power_supply/BAT0 ] && bat_dir="/sys/class/power_supply/BAT0"
[ -d /sys/class/power_supply/BAT1 ] && bat_dir="/sys/class/power_supply/BAT1"

if [ -n "$bat_dir" ]; then
    bat_pct=$(cat "${bat_dir}/capacity" 2>/dev/null)
    bat_stat=$(cat "${bat_dir}/status" 2>/dev/null)

    # Подбираем иконку и цвет в зависимости от статуса
    case "$bat_stat" in
        "Charging")
            bat_icon="󰂄"
            bat_format="<span color='#0BDA51'><b>${bat_pct}% (Зарядка)</b></span>"
            ;;
        "Full")
            bat_icon="󰁹"
            bat_format="<span color='#0BDA51'><b>${bat_pct}% (Полный)</b></span>"
            ;;
        *)
            if [ "$bat_pct" -le 20 ]; then
                bat_icon="󰂎"
                bat_format="<span color='#ff5e5e'><b>${bat_pct}% (Низкий заряд!)</b></span>"
            elif [ "$bat_pct" -le 50 ]; then
                bat_icon="󰁾"
                bat_format="<span color='#e5b36a'><b>${bat_pct}%</b></span>"
            else
                bat_icon="󰁹"
                bat_format="<span color='#ffffff'><b>${bat_pct}%</b></span>"
            fi
            ;;
    esac
else
    bat_icon="󰂑"
    bat_format="<span color='#6c7370'>Н/Д</span>"
fi


# Цвета в формате HEX
title_color="#0BDA51" # Яркий зеленый
label_color="#a7db6d" # Мягкий салатовый
value_color="#ffffff" # Белый
line_color="#444444"  # Серый

# Форматируем тултип с Pango-разметкой
tooltip=""
tooltip+="<span color='${label_color}'>${profile_icon} Режим питания:</span>\t${power_profile}\n"
tooltip+="<span color='${line_color}'>─────────────────────────</span>\n"
tooltip+="<span color='${label_color}'>  Процессор:</span>\t<span color='${value_color}'><b>${cpu_usage}%</b></span>\n"
tooltip+="<span color='${label_color}'>  Темп CPU:</span>\t<span color='${value_color}'>\t<b>${cpu_temp}°C</b></span>\n"
tooltip+="<span color='${label_color}'>  Turbo Boost:</span>\t${turbo_status}\n"
tooltip+="<span color='${label_color}'>󰈐  Кулер CPU:</span>\t<span color='${value_color}'><b>${fan_cpu} RPM</b></span>\n"
tooltip+="<span color='${line_color}'>─────────────────────────</span>\n"
tooltip+="<span color='${label_color}'>󰢮  Видеокарта:</span>\t<span color='${value_color}'><b>${gpu_usage}</b></span>\n"
tooltip+="<span color='${label_color}'>  Темп GPU:</span>\t<span color='${value_color}'>\t<b>${gpu_temp}</b></span>\n"
tooltip+="<span color='${label_color}'>󰈐  Кулер GPU:</span>\t<span color='${value_color}'><b>${fan_gpu} RPM</b></span>\n"
tooltip+="<span color='${line_color}'>─────────────────────────</span>\n"
tooltip+="<span color='${label_color}'>󰍛  Память RAM:</span>\t<span color='${value_color}'><b>${ram_data} ГБ (${ram_percent}%)</b></span>\n"
tooltip+="<span color='${line_color}'>─────────────────────────</span>\n"
tooltip+="<span color='${label_color}'>${bat_icon}  Батарея:</span>\t\t${bat_format}"

# Формируем JSON без jq (чтобы скрипт не зависел от jq)
printf -v tooltip_rendered '%b' "$tooltip"

json_escape() {
    local s="$1"
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    s=${s//$'\n'/\\n}
    s=${s//$'\r'/\\r}
    s=${s//$'\t'/\\t}
    printf '%s' "$s"
}

tooltip_json=$(json_escape "$tooltip_rendered")
printf '{"text":"󰒓","tooltip":"%s"}\n' "$tooltip_json"
