function setwall --description "Set macOS wallpaper and reload Hellwal + rice"
    if test (count $argv) -eq 0
        echo "Usage: setwall <path/to/wallpaper.jpg>"
        return 1
    end
    set -l img (realpath $argv[1])
    osascript -e "tell application \"Finder\" to set desktop picture to POSIX file \"$img\""
    hellwal -i "$img" --quiet
    sketchybar --reload 2>/dev/null
    pkill -USR1 borders 2>/dev/null
    echo "Wallpaper & Hellwal theme updated: $img"
end
