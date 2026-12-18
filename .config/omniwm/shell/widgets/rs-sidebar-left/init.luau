-- riceSpice Left Sidebar: AI Chat (Ollama + Gemini), Translator, Wallpaper & M3 Scheme Studio
local look = require("../lib/look")

local W = 380
local INNER = W - 32
local SCHEMES = {
    { id = "scheme-tonal-spot", label = "Tonal Spot" },
    { id = "scheme-expressive", label = "Expressive" },
    { id = "scheme-vibrant", label = "Vibrant" },
    { id = "scheme-fidelity", label = "Fidelity" },
    { id = "scheme-monochrome", label = "Monochrome" },
    { id = "scheme-neutral", label = "Neutral" },
    { id = "scheme-rainbow", label = "Rainbow" },
    { id = "scheme-fruit-salad", label = "Fruit Salad" },
    { id = "scheme-content", label = "Content" },
}
local BARS = {
    { id = "islands", label = "Islands" },
    { id = "float", label = "Float" },
    { id = "hug", label = "Hug" },
    { id = "minimal", label = "Minimal" },
}
local LANGS = { "English", "Spanish", "French", "German", "Japanese", "Chinese" }

local function pill(label, active, onClick, w)
    return ui.stack{
        w = w,
        h = 30,
        pad = 8,
        radius = 15,
        fill = if active then "accentContainer" else "elevatedSurface",
        hover = "foreground/0.08",
        animate = "spring",
        onClick = onClick,
        look.text{
            text = label,
            size = 12,
            weight = if active then "semibold" else "medium",
            color = if active then "accentContainerForeground" else "foreground",
        },
    }
end

local function sendAI(ctx, promptText, systemPrompt, targetKey)
    local backend = ctx.state.aiBackend or "ollama"
    local model = ctx.state.ollamaModel or "llama3.2"
    ctx.state.aiLoading = true
    ctx.state.aiError = nil

    if backend == "gemini" then
        local apiKey = ctx.state.geminiKey or omniwm.store.get("ricespice.geminiKey") or ""
        if apiKey == "" then
            ctx.state.aiLoading = false
            ctx.state.aiError = "Set your Gemini API key below (stored locally)."
            return
        end
        local body, _ = json.encode({
            contents = { { parts = { { text = (systemPrompt and (systemPrompt .. "\n\n") or "") .. promptText } } } },
        })
        omniwm.http({
            url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=" .. apiKey,
            method = "POST",
            headers = { ["Content-Type"] = "application/json" },
            body = body,
            response = "json",
            timeout = 30,
        }, function(res)
            ctx.state.aiLoading = false
            if res.ok and res.json and res.json.candidates and res.json.candidates[1] then
                local parts = res.json.candidates[1].content and res.json.candidates[1].content.parts
                local reply = (parts and parts[1] and parts[1].text) or "(empty)"
                ctx.state[targetKey] = reply
            else
                ctx.state.aiError = "Gemini error: " .. tostring(res.error or res.status)
            end
        end)
    else
        local messages = {}
        if systemPrompt then
            table.insert(messages, { role = "system", content = systemPrompt })
        end
        table.insert(messages, { role = "user", content = promptText })
        local body, _ = json.encode({ model = model, messages = messages, stream = false })
        omniwm.http({
            url = "http://127.0.0.1:11434/api/chat",
            method = "POST",
            headers = { ["Content-Type"] = "application/json" },
            body = body,
            response = "json",
            timeout = 45,
        }, function(res)
            ctx.state.aiLoading = false
            if res.ok and res.json and res.json.message then
                ctx.state[targetKey] = res.json.message.content or "(empty)"
            else
                ctx.state.aiError = "Ollama error (is `ollama serve` running?): " .. tostring(res.error or res.status)
            end
        end)
    end
end

function render(ctx)
    return look.bar(ctx, {
        symbol = "sparkles",
        tint = "accent",
        onClick = ui.popout,
        help = "riceSpice Left Sidebar (AI, Translator, Theme Studio)",
    })
end

function popout(ctx)
    local tab = ctx.state.tab or "theme"
    local tabs = ui.row{
        w = INNER,
        gap = 6,
        pill("Theme", tab == "theme", function(n) n.state.tab = "theme" end, (INNER - 12) / 3),
        pill("AI Chat", tab == "ai", function(n) n.state.tab = "ai" end, (INNER - 12) / 3),
        pill("Translate", tab == "translate", function(n) n.state.tab = "translate" end, (INNER - 12) / 3),
    }

    local body
    if tab == "ai" then
        local backend = ctx.state.aiBackend or "ollama"
        local controls = ui.row{
            w = INNER - 24,
            gap = 8,
            pill("Ollama", backend == "ollama", function(n) n.state.aiBackend = "ollama" end, 90),
            pill("Gemini", backend == "gemini", function(n) n.state.aiBackend = "gemini" end, 90),
        }
        local keyRow = if backend == "gemini" then
            ui.input{
                key = "gemini-key",
                w = INNER - 24,
                h = 30,
                text = ctx.state.geminiKey or omniwm.store.get("ricespice.geminiKey") or "",
                placeholder = "Gemini API Key (saved locally)",
                color = "foreground",
                onChange = function(n, ev)
                    n.state.geminiKey = ev.text or ""
                    omniwm.store.set("ricespice.geminiKey", ev.text or "")
                end,
            }
        else
            ui.input{
                key = "ollama-model",
                w = INNER - 24,
                h = 30,
                text = ctx.state.ollamaModel or "llama3.2",
                placeholder = "Ollama model (e.g. llama3.2, qwen2.5)",
                color = "foreground",
                onChange = function(n, ev) n.state.ollamaModel = ev.text or "llama3.2" end,
            }
        local promptInput = ui.input{
            key = "ai-prompt",
            w = INNER - 24,
            h = 34,
            text = ctx.state.aiPrompt or "",
            placeholder = "Ask anything...",
            color = "foreground",
            onChange = function(n, ev) n.state.aiPrompt = ev.text or "" end,
            onCommit = function(n)
                if (n.state.aiPrompt or "") ~= "" then
                    sendAI(n, n.state.aiPrompt, nil, "aiReply")
                end
            end,
        }
        local statusText = if ctx.state.aiLoading then "Thinking..."
            elseif ctx.state.aiError then ctx.state.aiError
            else (ctx.state.aiReply or "Ready. Press Enter or Send.")
        body = look.group{
            w = INNER,
            controls,
            keyRow,
            promptInput,
            ui.row{
                gap = 8,
                pill("Send", true, function(n)
                    if (n.state.aiPrompt or "") ~= "" then
                        sendAI(n, n.state.aiPrompt, nil, "aiReply")
                    end
                end, 80),
                pill("Copy", false, function(n)
                    if n.state.aiReply then omniwm.clipboard.copy(n.state.aiReply) end
                end, 70),
                pill("Clear", false, function(n)
                    n.state.aiPrompt = ""
                    n.state.aiReply = nil
                    n.state.aiError = nil
                end, 70),
            },
            look.text{ text = statusText, size = 12, w = INNER - 24, wrap = true, color = "foreground" },
        }
    elseif tab == "translate" then
        local lang = ctx.state.targetLang or "English"
        local langRow = { w = INNER - 24, gap = 4 }
        for _, l in ipairs(LANGS) do
            langRow[#langRow + 1] = pill(string.sub(l, 1, 2), lang == l, function(n) n.state.targetLang = l end, 48)
        end
        body = look.group{
            w = INNER,
            look.text{ text = "Translate to " .. lang, size = 12, weight = "semibold", color = "secondaryForeground" },
            ui.row(langRow),
            ui.input{
                key = "tr-input",
                w = INNER - 24,
                h = 34,
                text = ctx.state.trInput or "",
                placeholder = "Text to translate...",
                color = "foreground",
                onChange = function(n, ev) n.state.trInput = ev.text or "" end,
                onCommit = function(n)
                    if (n.state.trInput or "") ~= "" then
                        sendAI(n, n.state.trInput, "Translate concisely into " .. lang .. ". Output only the translation.", "trOutput")
                    end
                end,
            },
            ui.row{
                gap = 8,
                pill("Translate", true, function(n)
                    if (n.state.trInput or "") ~= "" then
                        sendAI(n, n.state.trInput, "Translate concisely into " .. lang .. ". Output only the translation.", "trOutput")
                    end
                end, 95),
                pill("Copy", false, function(n)
                    if n.state.trOutput then omniwm.clipboard.copy(n.state.trOutput) end
                end, 70),
            },
            look.text{
                text = if ctx.state.aiLoading then "Translating..." else (ctx.state.trOutput or ctx.state.aiError or ""),
                size = 12,
                w = INNER - 24,
                wrap = true,
                color = "foreground",
            },
        }
    else
        local isDark = ctx.data.appearance ~= "light"
        local schemeRows = {}
        for i = 1, #SCHEMES, 3 do
            local row = { w = INNER - 24, gap = 6 }
            for j = i, math.min(i + 2, #SCHEMES) do
                local s = SCHEMES[j]
                row[#row + 1] = pill(s.label, ctx.state.scheme == s.id, function(n)
                    n.state.scheme = s.id
                    omniwm.run("~/.local/bin/wall --scheme " .. s.id)
                end, (INNER - 36) / 3)
            end
            schemeRows[#schemeRows + 1] = ui.row(row)
        end
        local barRow = { w = INNER - 24, gap = 6 }
        for _, b in ipairs(BARS) do
            barRow[#barRow + 1] = pill(b.label, ctx.state.barProfile == b.id, function(n)
                n.state.barProfile = b.id
                omniwm.run("omniwmctl shell profile " .. b.id)
            end, (INNER - 42) / 4)
        end
        body = ui.column{
            w = INNER,
            gap = 10,
            center = false,
            look.group{
                w = INNER,
                look.text{ text = "Wallpaper & Mode", size = 12, weight = "semibold", color = "secondaryForeground" },
                ui.row{
                    w = INNER - 24,
                    gap = 6,
                    pill("Pick (setwall)", true, function() omniwm.run("~/.local/bin/wall") end, (INNER - 30) / 2),
                    pill("Random", false, function() omniwm.run("~/.local/bin/wall --random") end, (INNER - 30) / 2),
                },
                ui.row{
                    w = INNER - 24,
                    gap = 6,
                    pill("Dark", isDark, function() omniwm.run("~/.local/bin/wall --mode dark") end, (INNER - 30) / 2),
                    pill("Light", not isDark, function() omniwm.run("~/.local/bin/wall --mode light") end, (INNER - 30) / 2),
                },
            },
            look.group{
                w = INNER,
                look.text{ text = "Material 3 Color Scheme", size = 12, weight = "semibold", color = "secondaryForeground" },
                schemeRows[1],
                schemeRows[2],
                schemeRows[3],
            },
            look.group{
                w = INNER,
                look.text{ text = "Bar Style", size = 12, weight = "semibold", color = "secondaryForeground" },
                ui.row(barRow),
            },
        }
    end

    return look.panel(ctx, {
        w = W,
        look.heading("riceSpice Studio", INNER),
        tabs,
        body,
    })
end
