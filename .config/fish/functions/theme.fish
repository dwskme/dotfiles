function theme --description "Switch riceSpice Material 3 scheme, mode, or preset"
    if test (count $argv) -eq 0
        ~/.local/bin/ricespice tui
    else if test "$argv[1]" = "wall"
        ~/.local/bin/wall $argv[2..-1]
    else if test "$argv[1]" = "dark" -o "$argv[1]" = "light" -o "$argv[1]" = "toggle"
        ~/.local/bin/wall --mode $argv[1]
    else
        ~/.local/bin/ricespice preset apply $argv[1]
    end
    if test -f ~/.cache/ricespice/colors.fish
        source ~/.cache/ricespice/colors.fish
    end
end
