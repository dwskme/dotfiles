-- riceSpice Material 3 Expressive Skin for OmniWM Shell
return require("./skin")({
    capsules = true,
    base = 34,
    width = 360,
    widths = {
        ["control-center"] = 360,
        ["rs-sidebar-left"] = 380,
        ["rs-sidebar-right"] = 380,
        ["rs-media"] = 360,
        ["rs-cheatsheet"] = 520,
    },
    size = {
        text = 13,
        small = 11,
        symbol = 14,
        icon = 18,
        slot = 22,
        time = 13,
        glyph = 17,
        barSymbol = 15,
    },
    radius = function(v)
        return math.round(v * 1.25)
    end,
    panel = function(_, props)
        props.pad = props.pad or 16
        props.gap = props.gap or 12
        props.radius = props.radius or 24
        props.material = props.material or "glass"
        props.border = props.border or "border"
        props.borderWidth = props.borderWidth or 0.75
        props.center = false
        return ui.column(props)
    end,
    group = function(props)
        props.pad = props.pad or 12
        props.gap = props.gap or 8
        props.radius = props.radius or 16
        props.fill = props.fill or "surface"
        props.center = false
        return ui.column(props)
    end,
    commandPalettePanel = function(_, props)
        props.radius = 28
        props.material = "glass"
        props.border = "border"
        props.borderWidth = 0.75
        props.center = false
        return ui.column(props)
    end,
    workspaceMetrics = function(_, _, m)
        m.indicator = "pills"
        m.compact = true
        m.occupiedBackground = true
        m.focusCue = true
        return m
    end,
})
