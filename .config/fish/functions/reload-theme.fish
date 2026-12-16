function reload-theme
    # Source the new colors
    source ~/.cache/hellwal/variablesfish.fish
    
    # Reload SketchyBar
    if type -q sketchybar
        sketchybar --reload
        echo "✓ SketchyBar reloaded"
    end
    
    # Apply GTK theme
    if type -q apply-gtk-theme
        apply-gtk-theme
    end

    if pgrep -x "wezterm" > /dev/null
        # Reload WezTerm config
        wezterm cli reload
        echo "✓ WezTerm config reloaded"
    end
             # Alacritty live reload (if you use it)
    if test -n "$ALACRITTY_SOCKET"
        touch ~/.config/alacritty/alacritty.toml
        echo "✓ Alacritty reloaded"
    end
    
    echo "✓ Theme reloaded"
end
