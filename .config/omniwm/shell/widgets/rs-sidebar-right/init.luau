-- riceSpice Right Sidebar: Greeting, Quick Toggles, Sliders, To-Do, Notes, Pomodoro, Image Converter
local look = require("../lib/look")

local W = 380
local INNER = W - 32

local function togglePill(symbol, label, active, onClick)
    return ui.stack{
        w = (INNER - 36) / 4,
        h = 50,
        radius = 16,
        fill = if active then "accentContainer" else "elevatedSurface",
        hover = "foreground/0.08",
        animate = "spring",
        onClick = onClick,
        ui.column{
            gap = 4,
            look.glyph{
                name = symbol,
                size = 16,
                color = if active then "accentContainerForeground" else "foreground",
            },
            look.text{
                text = label,
                size = 10,
                weight = "medium",
                color = if active then "accentContainerForeground" else "secondaryForeground",
            },
        },
    }
end

local function tabBtn(label, active, onClick)
    return ui.stack{
        w = (INNER - 18) / 4,
        h = 28,
        radius = 14,
        fill = if active then "accentContainer" else "elevatedSurface",
        hover = "foreground/0.08",
        onClick = onClick,
        look.text{
            text = label,
            size = 11,
            weight = if active then "semibold" else "medium",
            color = if active then "accentContainerForeground" else "foreground",
        },
    }
end

local function fmtTimer(sec)
    local m = math.floor(sec / 60)
    local s = sec % 60
    return string.format("%02d:%02d", m, s)
end

local function tickTimer(ctx)
    if not ctx.state.timerRunning then
        return
    end
    local rem = (ctx.state.timerSec or 0) - 1
    if rem <= 0 then
        ctx.state.timerSec = 0
        ctx.state.timerRunning = false
        return
    end
    ctx.state.timerSec = rem
    ctx.state.timerHandle = omniwm.after(1, function() tickTimer(ctx) end)
end

function render(ctx)
    return look.bar(ctx, {
        symbol = "slider.horizontal.3",
        tint = "accent",
        onClick = ui.popout,
        help = "riceSpice Right Sidebar (Quick Toggles, To-Do, Notes, Timers, Convert)",
    })
end

function popout(ctx)
    local user = (ctx.data.user and ctx.data.user.name) or "dwskme"
    local weatherStr = if ctx.data.weather and ctx.data.weather.temperature
        then string.format("%.0f° %s", ctx.data.weather.temperature, ctx.data.weather.condition or "")
        else "Ready"

    local header = look.group{
        w = INNER,
        ui.row{
            w = INNER - 24,
            gap = 10,
            ui.column{
                w = INNER - 124,
                gap = 2,
                center = false,
                look.text{ text = "Hi, " .. user .. "!", size = 15, weight = "semibold" },
                look.text{ text = weatherStr, size = 12, color = "secondaryForeground" },
            },
            look.button("lock.fill", function() omniwm.run("pmset displaysleepnow") end, { w = 32, h = 32, radius = 16, fill = "elevatedSurface" }),
            look.button("gearshape.fill", function() omniwm.run("omniwmctl command open-settings") end, { w = 32, h = 32, radius = 16, fill = "elevatedSurface" }),
        },
    }

    local wifiOn = ctx.data.wifi and ctx.data.wifi.enabled == true
    local btOn = ctx.data.bluetooth and ctx.data.bluetooth.enabled == true
    local nsOn = ctx.data.nightShift and ctx.data.nightShift.enabled == true
    local awakeOn = ctx.data.awake and ctx.data.awake.enabled == true

    local toggles = look.group{
        w = INNER,
        ui.row{
            w = INNER - 24,
            gap = 6,
            togglePill("wifi", "Wi-Fi", wifiOn, function() omniwm.run("wifi toggle") end),
            togglePill("bolt.horizontal", "BT", btOn, function() omniwm.run("bluetooth toggle") end),
            togglePill("moon.stars.fill", "Night", nsOn, function() omniwm.run("night-shift toggle") end),
            togglePill("cup.and.saucer.fill", "Awake", awakeOn, function() omniwm.run("awake toggle") end),
        },
        ui.row{
            w = INNER - 24,
            gap = 8,
            look.glyph{ name = "speaker.wave.2.fill", w = 16, h = 16, color = "accent" },
            ui.slider{
                key = "rs-vol",
                value = math.clamp((ctx.data.volume or 50) / 100, 0, 1),
                w = INNER - 90,
                h = 16,
                color = "accent",
                onChange = function(_, ev)
                    if ev.phase == "ended" and ev.value then
                        omniwm.run(string.format("osascript -e 'set volume output volume %d'", math.round(ev.value * 100)))
                    end
                end,
            },
            look.text{ text = string.format("%d%%", math.round(ctx.data.volume or 0)), size = 11, w = 34 },
        },
    }

    local tab = ctx.state.tab or "todo"
    local tabBar = ui.row{
        w = INNER,
        gap = 6,
        tabBtn("To-Do", tab == "todo", function(n) n.state.tab = "todo" end),
        tabBtn("Notes", tab == "notes", function(n) n.state.tab = "notes" end),
        tabBtn("Timer", tab == "timer", function(n) n.state.tab = "timer" end),
        tabBtn("Convert", tab == "convert", function(n) n.state.tab = "convert" end),
    }

    local tabBody
    if tab == "todo" then
        local todos = ctx.state.todos or omniwm.store.get("ricespice.todos") or {}
        local rows = { w = INNER, gap = 6 }
        rows[#rows + 1] = ui.input{
            key = "todo-add",
            w = INNER - 24,
            h = 30,
            text = ctx.state.todoDraft or "",
            placeholder = "Add task and press Enter...",
            color = "foreground",
            onChange = function(n, ev) n.state.todoDraft = ev.text or "" end,
            onCommit = function(n)
                local txt = n.state.todoDraft or ""
                if txt ~= "" then
                    local list = table.clone(n.state.todos or omniwm.store.get("ricespice.todos") or {})
                    list[#list + 1] = { text = txt, done = false }
                    n.state.todos = list
                    n.state.todoDraft = ""
                    omniwm.store.set("ricespice.todos", list)
                end
            end,
        }
        for i, item in ipairs(todos) do
            rows[#rows + 1] = ui.row{
                w = INNER - 24,
                gap = 8,
                look.button(if item.done then "checkmark.circle.fill" else "circle", function(n)
                    local list = table.clone(n.state.todos or omniwm.store.get("ricespice.todos") or {})
                    if list[i] then
                        list[i] = { text = list[i].text, done = not list[i].done }
                        n.state.todos = list
                        omniwm.store.set("ricespice.todos", list)
                    end
                end, { w = 24, h = 24, color = if item.done then "accent" else "secondaryForeground" }),
                look.text{
                    text = item.text,
                    size = 12,
                    w = INNER - 92,
                    color = if item.done then "mutedForeground" else "foreground",
                },
                look.button("trash", function(n)
                    local list = table.clone(n.state.todos or omniwm.store.get("ricespice.todos") or {})
                    table.remove(list, i)
                    n.state.todos = list
                    omniwm.store.set("ricespice.todos", list)
                end, { w = 24, h = 24, color = "mutedForeground" }),
            }
        end
        tabBody = look.group(rows)
    elseif tab == "notes" then
        local noteText = ctx.state.noteText or omniwm.store.get("ricespice.note") or ""
        tabBody = look.group{
            w = INNER,
            look.text{ text = "Quick Scratchpad (auto-saved)", size = 11, color = "secondaryForeground" },
            ui.input{
                key = "rs-note",
                w = INNER - 24,
                h = 90,
                text = noteText,
                placeholder = "Jot down anything...",
                color = "foreground",
                onChange = function(n, ev)
                    n.state.noteText = ev.text or ""
                    omniwm.store.set("ricespice.note", n.state.noteText)
                end,
            },
        }
    elseif tab == "timer" then
        local sec = ctx.state.timerSec or 1500
        local running = ctx.state.timerRunning == true
        tabBody = look.group{
            w = INNER,
            look.text{ text = fmtTimer(sec), size = 32, weight = "bold", color = "accent" },
            ui.row{
                gap = 8,
                tabBtn(if running then "Pause" else "Start", running, function(n)
                    if n.state.timerRunning then
                        n.state.timerRunning = false
                        if n.state.timerHandle then n.state.timerHandle:cancel() end
                    else
                        n.state.timerSec = n.state.timerSec or 1500
                        n.state.timerRunning = true
                        n.state.timerHandle = omniwm.after(1, function() tickTimer(n) end)
                    end
                end),
                tabBtn("25m", false, function(n) n.state.timerSec = 1500; n.state.timerRunning = false end),
                tabBtn("+5m", false, function(n) n.state.timerSec = (n.state.timerSec or 0) + 300 end),
                tabBtn("Reset", false, function(n) n.state.timerSec = 1500; n.state.timerRunning = false end),
            },
        }
    else
        local fmt = ctx.state.convFmt or "png"
        tabBody = look.group{
            w = INNER,
            ui.row{
                gap = 6,
                tabBtn("PNG", fmt == "png", function(n) n.state.convFmt = "png" end),
                tabBtn("JPEG", fmt == "jpeg", function(n) n.state.convFmt = "jpeg" end),
                tabBtn("TIFF", fmt == "tiff", function(n) n.state.convFmt = "tiff" end),
            },
            ui.stack{
                w = INNER - 24,
                h = 72,
                radius = 14,
                fill = "elevatedSurface",
                border = "border",
                borderWidth = 1,
                onDrop = function(n, ev)
                    if ev.items and #ev.items > 0 then
                        n.state.convStatus = "Converting..."
                        omniwm.resources.convert(ev.items, n.state.convFmt or "png", function(upd)
                            if upd.items and #upd.items > 0 then
                                n.state.convStatus = "Converted " .. tostring(#upd.items) .. " file(s)!"
                                omniwm.reveal(upd.items[1])
                            elseif upd.error then
                                n.state.convStatus = "Error: " .. tostring(upd.error)
                            end
                        end)
                    end
                end,
                look.text{
                    text = ctx.state.convStatus or ("Drop image(s) here to convert to ." .. string.upper(fmt)),
                    size = 12,
                    color = "secondaryForeground",
                    wrap = true,
                },
            },
        }
    end

    return look.panel(ctx, {
        w = W,
        header,
        toggles,
        tabBar,
        tabBody,
    })
end
