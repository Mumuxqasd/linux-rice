-- ==========================================
-- Hyprland 0.57.2 — Lua config
-- Перенесено из старого hyprland.conf без удаления пользовательских настроек.
-- Добавлена конфигурация второго монитора и 3 стартовых workspace.
-- ==========================================

-- ==========================================
--        ПЕРЕМЕННЫЕ ОКРУЖЕНИЯ
-- ==========================================

-- Оставлено из исходного конфига для совместимости.
hl.env("WLR_NO_HARDWARE_CURSORS", "0")

-- ==========================================
--        МОНИТОРЫ
-- ==========================================

-- Встроенный экран ноутбука: 1920x1080 @ 144 Hz
hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@144",
    position = "0x0",
    scale = 1,
})

-- Xiaomi Mi Monitor справа от ноутбука: 1920x1080 @ 200 Hz
hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@200",
    position = "1920x0",
    scale = 1,
})

-- ==========================================
--        WORKSPACES
-- ==========================================
-- Всегда существуют только 1, 2 и 3.
-- 4-9 создаются по требованию (Alt+номер / Ctrl+номер), как в старом конфиге,
-- и исчезают после опустошения, если больше не используются.
--
-- Раскладка при старте:
--   eDP-1    -> workspace 1
--   HDMI-A-1 -> workspace 2 (default) и workspace 3

hl.workspace_rule({
    workspace = "1",
    monitor = "eDP-1",
    default = true,
    persistent = true,
})

hl.workspace_rule({
    workspace = "2",
    monitor = "HDMI-A-1",
    default = true,
    persistent = true,
})

hl.workspace_rule({
    workspace = "3",
    monitor = "HDMI-A-1",
    persistent = true,
})

-- ==========================================
--        ОСНОВНЫЕ ПЕРЕМЕННЫЕ
-- ==========================================

local mainMod = "SUPER"
local menu = "rofi -show drun"

-- ==========================================
--        АВТОЗАПУСК
-- ==========================================

hl.on("hyprland.start", function()
    hl.exec_cmd([["$HOME/.config/hypr/wallpaper.sh"]])
    hl.exec_cmd("waybar")
end)

-- ==========================================
--        НАСТРОЙКИ HYPRLAND
-- ==========================================

hl.config({
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:win_space_toggle",
        repeat_rate = 25,
        repeat_delay = 600,
        numlock_by_default = false,
        follow_mouse = 1,
    },

    misc = {
        focus_on_activate = true,
    },

    cursor = {
        -- В старом конфиге было true. В актуальном Hyprland это enum/int: 1 = всегда без HW cursors.
        no_hardware_cursors = 1,
        hide_on_touch = true,
        inactive_timeout = 1,
    },

    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 3,
        col = {
            active_border = "rgba(00000000)",
            inactive_border = "rgba(000000ff)",
        },
        layout = "dwindle",
    },

    decoration = {
        rounding = 12,
        blur = {
            enabled = true,
            size = 9,
            passes = 1,
        },
        shadow = {
            enabled = false,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Размытие под полупрозрачной панелью.
hl.layer_rule({
    name = "waybar-backdrop-blur",
    match = { namespace = "^waybar$" },
    blur = true,
    ignore_alpha = 0.02,
})

hl.layer_rule({
    name = "rofi-backdrop-blur",
    match = { namespace = "^rofi$" },
    blur = true,
    ignore_alpha = 0.02,
})

-- Отключение конкретного устройства из исходного конфига
hl.device({
    name = "elan1203:00-04f3:307a-mouse",
    enabled = false,
})

-- ==========================================
--        АНИМАЦИИ
-- ==========================================

hl.curve("myBezier", {
    type = "bezier",
    points = {
        { 0.46, 1.0 },
        { 0.29, 1.0 },
    },
})

hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "border",     enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "myBezier", style = "slide" })

-- ==========================================
--        ГОРЯЧИЕ КЛАВИШИ
-- ==========================================

-- Управление сессией и окнами
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind("ALT + Q", hl.dsp.window.close())

-- Запуск приложений
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprctl switchxkblayout all 0; exec hyprlock"))

-- Управление состояниями окон
hl.bind("ALT + backslash", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
hl.bind("ALT + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
hl.bind(mainMod .. " + I", hl.dsp.workspace.toggle_special("minimized"))

-- Навигация по окнам
hl.bind(mainMod .. " + Tab", hl.dsp.window.cycle_next())
hl.bind("ALT + Left",  hl.dsp.focus({ direction = "l" }))
hl.bind("ALT + Right", hl.dsp.focus({ direction = "r" }))
hl.bind("ALT + Up",    hl.dsp.focus({ direction = "u" }))
hl.bind("ALT + Down",  hl.dsp.focus({ direction = "d" }))

-- Перемещение окон / swap
hl.bind(mainMod .. " + SHIFT + Left",  hl.dsp.window.swap({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.swap({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + Up",    hl.dsp.window.swap({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + Down",  hl.dsp.window.swap({ direction = "d" }))

-- Ручное перемещение плавающих окон (binde -> repeating=true)
hl.bind("CTRL + SHIFT + Left",  hl.dsp.window.move({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind("CTRL + SHIFT + Right", hl.dsp.window.move({ x =  50, y = 0, relative = true }), { repeating = true })
hl.bind("CTRL + SHIFT + Up",    hl.dsp.window.move({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind("CTRL + SHIFT + Down",  hl.dsp.window.move({ x = 0, y =  50, relative = true }), { repeating = true })

-- Ресайз плавающих окон (binde -> repeating=true)
hl.bind("CTRL + ALT + Left",  hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind("CTRL + ALT + Right", hl.dsp.window.resize({ x =  50, y = 0, relative = true }), { repeating = true })
hl.bind("CTRL + ALT + Up",    hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind("CTRL + ALT + Down",  hl.dsp.window.resize({ x = 0, y =  50, relative = true }), { repeating = true })

-- ==========================================
--        WORKSPACE БИНДЫ
-- ==========================================

-- Переключение между workspace на текущем мониторе
hl.bind(mainMod .. " + Left",  hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + Right", hl.dsp.focus({ workspace = "r+1" }))

-- Перенос окна на workspace относительно текущего
hl.bind("CTRL + " .. mainMod .. " + Left",  hl.dsp.window.move({ workspace = "r-1", follow = true }))
hl.bind("CTRL + " .. mainMod .. " + Right", hl.dsp.window.move({ workspace = "r+1", follow = true }))

-- Alt + 1-9: перейти на workspace.
-- Workspace 4-9 создаются только когда они реально понадобились.
for i = 1, 9 do
    hl.bind("ALT + " .. i, hl.dsp.focus({ workspace = i }))
end

-- Ctrl + 1-9: перенести активное окно на workspace и перейти за ним.
for i = 1, 9 do
    hl.bind("CTRL + " .. i, hl.dsp.window.move({ workspace = i, follow = true }))
end

-- ==========================================
--        ДВА МОНИТОРА — ДОП. УПРАВЛЕНИЕ
-- ==========================================
-- SUPER+ALT+1/2: фокус конкретного монитора
-- SUPER+ALT+SHIFT+1/2: перенести активное окно на конкретный монитор

hl.bind(mainMod .. " + ALT + 1", hl.dsp.focus({ monitor = "eDP-1" }))
hl.bind(mainMod .. " + ALT + 2", hl.dsp.focus({ monitor = "HDMI-A-1" }))

hl.bind(mainMod .. " + ALT + SHIFT + 1", hl.dsp.window.move({ monitor = "eDP-1", follow = true }))
hl.bind(mainMod .. " + ALT + SHIFT + 2", hl.dsp.window.move({ monitor = "HDMI-A-1", follow = true }))

-- ==========================================
--        ЯРКОСТЬ XIAOMI
-- ==========================================

hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("ddcutil --bus 2 setvcp 10 - 5 --noverify"),
    { locked = true }
)

hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("ddcutil --bus 2 setvcp 10 + 5 --noverify"),
    { locked = true }
)



-- ==========================================
--        УПРАВЛЕНИЕ МЫШЬЮ
-- ==========================================

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "r+1" }))

-- ==========================================
--        ГРОМКОСТЬ / КРУТИЛКА
-- ==========================================
-- bindl из старого синтаксиса -> locked=true

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"),             { locked = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),            { locked = true })
