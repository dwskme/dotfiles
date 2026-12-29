function reload-theme --description "Reload riceSpice Fish and Ghostty theme colors"
    if test -f ~/.cache/ricespice/colors.fish
        source ~/.cache/ricespice/colors.fish
    end
    if pgrep -x ghostty >/dev/null 2>&1
        killall -USR2 ghostty >/dev/null 2>&1
    end
    echo "✓ riceSpice theme reloaded"
end
