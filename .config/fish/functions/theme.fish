function theme --description "Switch Wallust preset theme or extract colors from a wallpaper"
    if test (count $argv) -eq 0
        set -l presets \
            Tokyo-Night \
            Catppuccin-Mocha \
            Kanagawa \
            Gruvbox-Dark \
            Nord \
            Rose-Pine \
            Everforest-Dark-Hard
        set -l choice (printf '%s\n' $presets | fzf --prompt="Theme > " --height=40% --reverse)
        test -z "$choice"; and return 0
        wallust theme "$choice"
    else if test "$argv[1]" = "wall"
        set -l img $argv[2]
        if test -z "$img"
            set -l files (fd -t f -e png -e jpg -e jpeg -e webp . ~/Pictures 2>/dev/null)
            if test (count $files) -eq 0
                echo "No wallpapers found in ~/Pictures. Usage: wall <path/to/image>"
                return 1
            end
            set img (printf '%s\n' $files | fzf --prompt="Wallpaper > " --height=50% --reverse)
            test -z "$img"; and return 0
        end
        set -l abs_img (realpath "$img")
        if type -q setwall
            setwall "$abs_img"
        else
            osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$abs_img\""
        end
        wallust run "$abs_img"
    else
        wallust theme "$argv[1]"
    end

    if test -e ~/.cache/wallust/colors.fish
        source ~/.cache/wallust/colors.fish
    end
end
