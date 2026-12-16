function wal
    # Parse arguments - pass everything to hellwal except the image
    set -l wallpaper ""
    set -l hellwal_args
    
    # Separate wallpaper from other arguments
    for arg in $argv
        if test -f "$arg"; or test -d "$arg"
            set wallpaper "$arg"
        else
            set hellwal_args $hellwal_args $arg
        end
    end
    
    # Check if wallpaper exists
    if test -z "$wallpaper"
        echo "Error: No wallpaper file or folder provided"
        return 1
    end
    
    # Generate color palette with hellwal (pass all extra arguments)
    hellwal -i "$wallpaper" $hellwal_args
    
    # Set wallpaper on ALL macOS desktops/spaces
    set -l wallpaper_abs (realpath "$wallpaper")
    osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$wallpaper_abs\""
    
    # Reload applications
    reload-theme
    
    echo "✓ Theme applied from: $wallpaper"
end
