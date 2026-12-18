-- riceSpice Keybind Cheatsheet & Session Screen Overlay
local look = require("../lib/look")

local W = 520
local INNER = W - 32

local BINDS = {
    { "⌥ + 1..9", "Switch workspace (一–九)" },
    { "⌥ + ⇧ + 1..9", "Move window to workspace" },
    { "⌥ + H/J/K/L", "Focus left / down / up / right" },
    { "⌥ + ⇧ + H/J/K/L", "Move window" },
    { "⌥ + Q", "Close focused window" },
    { "⌥ + F / ⌥ + ⇧ + F", "Fullscreen / Full span" },
    { "⌥ + ⇧ + Space", "Toggle floating window" },
    { "⌥ + E / ⌥ + S", "Toggle / Swap Dwindle split" },
    { "⌥ + ⇧ + B", "Balance window sizes" },
    { "⌥ + - / ⌥ + =", "Shrink / Grow window" },
    { "⌥ + Space", "Unified Command Palette" },
    { "⌥ + V", "Clipboard History Palette" },
    { "⌥ + Tab", "Workspace Overview" },
    { "⌥ + `", "Ghostty Quake Terminal" },
    { "⌥ + 0 / ⌥ + ⇧ + 0", "Toggle / Assign Scratchpad" },
    { "⌃ + ⌥ + L", "Toggle Dwindle / Niri layout" },
    { "⌥ + B", "Toggle Workspace Bar" },
    { "⌃ + ⌥ + S", "OmniWM Settings" },
}

local function actionTile(symbol, label, onClick)
    return ui.stack{
        w = (INNER - 24) / 3,
        h = 68,
        radius = 18,
        fill = "elevatedSurface",
        hover = "accentContainer",
        animate = "spring",
        onClick = onClick,
        ui.column{
            gap = 6,
            look.glyph{ name = symbol, size = 20, color = "accent" },
            look.text{ text = label, size = 12, weight = "medium" },
        },
    }
end

function render(ctx)
    return look.bar(ctx, {
        symbol = "keyboard",
        onClick = ui.popout,
        help = "riceSpice Keybinds & Session",
    })
end

function popout(ctx)
    local mode = ctx.state.mode or "keys"
    local header = ui.row{
        w = INNER,
        gap = 8,
        ui.stack{
            w = 110, h = 30, radius = 15,
            fill = if mode == "keys" then "accentContainer" else "elevatedSurface",
            onClick = function(n) n.state.mode = "keys" end,
            look.text{ text = "Keybinds", size = 12, weight = "semibold", color = if mode == "keys" then "accentContainerForeground" else "foreground" },
        },
        ui.stack{
            w = 110, h = 30, radius = 15,
            fill = if mode == "session" then "accentContainer" else "elevatedSurface",
            onClick = function(n) n.state.mode = "session" end,
            look.text{ text = "Session", size = 12, weight = "semibold", color = if mode == "session" then "accentContainerForeground" else "foreground" },
        },
    }

    local content
    if mode == "session" then
        content = look.group{
            w = INNER,
            ui.row{
                w = INNER - 24,
                gap = 8,
                actionTile("lock.fill", "Lock", function() omniwm.run("pmset displaysleepnow") end),
                actionTile("moon.zzz.fill", "Sleep", function() omniwm.run("pmset sleepnow") end),
                actionTile("camera.viewfinder", "Screenshot", function() omniwm.run("open -a Shottr") end),
            },
            ui.row{
                w = INNER - 24,
                gap = 8,
                actionTile("paintpalette.fill", "Pick Wall", function() omniwm.run("~/.local/bin/wall") end),
                actionTile("arrow.clockwise", "Reload Theme", function() omniwm.run("omniwmctl shell theme ricespice") end),
                actionTile("rectangle.portrait.and.arrow.right", "Log Out", function() omniwm.run("osascript -e 'tell application \"System Events\" to log out'") end),
            },
        }
    else
        local q = string.lower(ctx.state.filter or "")
        local leftCol = { w = (INNER - 36) / 2, gap = 6, center = false }
        local rightCol = { w = (INNER - 36) / 2, gap = 6, center = false }
        local filtered = {}
        for _, b in ipairs(BINDS) do
            if q == "" or string.find(string.lower(b[1] .. " " .. b[2]), q, 1, true) then
                filtered[#filtered + 1] = b
            end
        end
        local half = math.ceil(#filtered / 2)
        for i, b in ipairs(filtered) do
            local row = ui.row{
                w = (INNER - 36) / 2,
                gap = 8,
                ui.stack{
                    pad = 4, radius = 8, fill = "accentContainer",
                    look.text{ text = b[1], style = "mono", size = 10, weight = "semibold", color = "accentContainerForeground" },
                },
                look.text{ text = b[2], size = 11, color = "foreground", maxWidth = 135 },
            }
            if i <= half then leftCol[#leftCol + 1] = row else rightCol[#rightCol + 1] = row end
        end
        content = look.group{
            w = INNER,
            ui.input{
                key = "rs-key-filter",
                w = INNER - 24,
                h = 30,
                text = ctx.state.filter or "",
                placeholder = "Filter shortcuts...",
                color = "foreground",
                onChange = function(n, ev) n.state.filter = ev.text or "" end,
            },
            ui.row{ w = INNER - 24, gap = 12, ui.column(leftCol), ui.column(rightCol) },
        }
    end

    return look.panel(ctx, {
        w = W,
        look.heading("riceSpice Cheatsheet", INNER),
        header,
        content,
    })
end
