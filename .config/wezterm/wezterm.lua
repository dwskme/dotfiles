local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 13.5
config.window_decorations = "RESIZE"
config.window_background_opacity = 0.90
config.macos_window_background_blur = 20
config.enable_tab_bar = false
config.window_padding = { left = 12, right = 12, top = 10, bottom = 10 }

-- Auto-launch Zellij
config.default_prog = { "/opt/homebrew/bin/fish", "-c", "zellij attach -c main" }

return config
