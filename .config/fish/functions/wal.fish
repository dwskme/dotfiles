function wal --description "Apply wallpaper and Material 3 riceSpice theme"
    ~/.local/bin/wall $argv
    if test -f ~/.cache/ricespice/colors.fish
        source ~/.cache/ricespice/colors.fish
    end
end
