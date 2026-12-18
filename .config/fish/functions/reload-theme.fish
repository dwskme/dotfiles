function reload-theme --description "Reload riceSpice Fish and OmniWM theme colors"
    if test -f ~/.cache/ricespice/colors.fish
        source ~/.cache/ricespice/colors.fish
    end
    if command -q omniwmctl
        omniwmctl shell theme ricespice >/dev/null 2>&1
    end
    echo "✓ riceSpice theme reloaded"
end
