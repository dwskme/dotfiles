function apply-gtk-theme
    # Copy GTK CSS
    cp ~/.cache/hellwal/gtk.css ~/.config/gtk-3.0/gtk.css 2>/dev/null
    cp ~/.cache/hellwal/gtk.css ~/.config/gtk-4.0/gtk.css 2>/dev/null
    
    echo "✓ GTK theme applied"
end
