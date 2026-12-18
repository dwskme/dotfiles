-- riceSpice Media + Live Synced Lyrics + Audio Spectrum Widget
local look = require("../lib/look")

local W = 360
local INNER = W - 32

local function miniSpectrum(ctx)
    local spec = ctx.data.spectrum
    if not spec or not spec.bars or #spec.bars == 0 then
        return nil
    end
    local bars = { gap = 2, h = 14 }
    local count = math.min(6, #spec.bars)
    for i = 1, count do
        local v = math.clamp(spec.bars[i] or 0.1, 0.1, 1)
        bars[#bars + 1] = ui.box{ w = 2.5, h = math.max(3, math.round(v * 14)), radius = 1.5, fill = "accent", animate = "smooth" }
    end
    return ui.row(bars)
end

local function fullSpectrum(ctx)
    local spec = ctx.data.spectrum
    if not spec or not spec.bars or #spec.bars == 0 then
        return nil
    end
    local bars = { w = INNER - 24, h = 34, gap = 3 }
    local count = math.min(24, #spec.bars)
    local bw = math.max(3, math.floor((INNER - 24 - (count - 1) * 3) / count))
    for i = 1, count do
        local v = math.clamp(spec.bars[i] or 0.08, 0.08, 1)
        bars[#bars + 1] = ui.box{
            w = bw,
            h = math.max(4, math.round(v * 34)),
            radius = bw / 2,
            fill = "accent",
            animate = "smooth",
        }
    end
    return ui.row(bars)
end

function render(ctx)
    local m = ctx.data.media
    if not m or not m.title or m.title == "" then
        return ui.box{ w = 0, h = 0 }
    end
    local playing = m.playing == true
    local sym = if playing then "pause.circle.fill" else "play.circle.fill"
    local props = {
        onClick = ui.popout,
        onRightClick = function() omniwm.run("omniwmctl command media-play-pause") end,
        help = m.title .. (if m.artist and m.artist ~= "" then (" — " .. m.artist) else ""),
        look.barGlyph(ctx, { name = sym, color = "accent" }),
        look.text{ text = m.title, size = 12, weight = "medium", maxWidth = 150 },
    }
    if playing then
        local eq = miniSpectrum(ctx)
        if eq then
            props[#props + 1] = eq
        end
    end
    return look.bar(ctx, props)
end

function popout(ctx)
    local m = ctx.data.media
    if not m or not m.title or m.title == "" then
        return look.panel(ctx, {
            w = W,
            look.heading("Media & Lyrics", INNER),
            look.group{
                w = INNER,
                look.text{ text = "Nothing playing right now.", size = 13, color = "secondaryForeground" },
            },
        })
    end

    local playing = m.playing == true
    local progress = if (m.duration and m.duration > 0 and m.elapsed) then math.clamp(m.elapsed / m.duration, 0, 1) else 0

    local controls = ui.row{
        w = INNER - 24,
        gap = 14,
        look.button("backward.fill", function() omniwm.run("omniwmctl command media-previous") end, { w = 36, h = 36, radius = 18, fill = "elevatedSurface" }),
        look.button(if playing then "pause.fill" else "play.fill", function() omniwm.run("omniwmctl command media-play-pause") end, {
            w = 48, h = 48, radius = 24, fill = "accentContainer", color = "accentContainerForeground",
        }),
        look.button("forward.fill", function() omniwm.run("omniwmctl command media-next") end, { w = 36, h = 36, radius = 18, fill = "elevatedSurface" }),
    }

    local lyricsCard
    local lyr = ctx.data.lyrics
    if lyr and lyr.lines and #lyr.lines > 0 then
        local idx = lyr.currentIndex or 1
        local items = { w = INNER, gap = 6 }
        items[#items + 1] = look.text{ text = "Synced Lyrics", size = 11, weight = "semibold", color = "secondaryForeground" }
        for i = math.max(1, idx - 1), math.min(#lyr.lines, idx + 2) do
            local line = lyr.lines[i]
            local active = (i == idx)
            items[#items + 1] = look.text{
                text = (line and line.text) or "",
                size = if active then 14 else 12,
                weight = if active then "semibold" else "regular",
                color = if active then "accent" else "mutedForeground",
                w = INNER - 24,
                wrap = true,
            }
        end
        lyricsCard = look.group(items)
    else
        lyricsCard = look.group{
            w = INNER,
            look.text{ text = "No synced lyrics for this track.", size = 12, color = "mutedForeground" },
        }
    end

    local eq = fullSpectrum(ctx)
    local panelItems = {
        w = W,
        look.group{
            w = INNER,
            look.text{ text = m.title, size = 16, weight = "semibold", w = INNER - 24, wrap = true },
            look.text{ text = m.artist or "", size = 13, color = "secondaryForeground", w = INNER - 24 },
            ui.progress{ value = progress, w = INNER - 24, h = 5, color = "accent" },
            controls,
        },
        lyricsCard,
    }
    if eq then
        panelItems[#panelItems + 1] = look.group{ w = INNER, eq }
    end
    return look.panel(ctx, panelItems)
end
