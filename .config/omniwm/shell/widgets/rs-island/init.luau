-- riceSpice Material 3 Dynamic Island & Spring OSD
local MOTION = { response = 0.34, bounce = 0.16 }

function render(ctx)
    local m = ctx.data.media
    local playing = m and m.playing == true and m.title and m.title ~= ""
    local lyricText = ""
    if ctx.data.lyrics and ctx.data.lyrics.lines and ctx.data.lyrics.currentIndex then
        local cur = ctx.data.lyrics.lines[ctx.data.lyrics.currentIndex]
        if cur and cur.text then
            lyricText = cur.text
        end
    end

    local ws = ctx.data.workspace or ""
    local app = ctx.data.app or "Desktop"
    local label = if playing then (if lyricText ~= "" then lyricText else m.title) else (ws .. "  " .. app)
    local sym = if playing then "music.note" else "sparkles"

    return ui.row{
        pad = 10,
        gap = 8,
        h = 34,
        radius = 17,
        fill = "surface",
        border = "border",
        borderWidth = 0.75,
        animate = MOTION,
        ui.symbol{ name = sym, size = 14, color = "accent" },
        ui.text{ text = label, size = 12, weight = "medium", color = "foreground", maxWidth = 380 },
    }
end
