# --- Environment & Paths ---
eval (/opt/homebrew/bin/brew shellenv fish)

fish_add_path /Users/dwskme/.local/bin
fish_add_path /Users/dwskme/.cargo/bin
fish_add_path /Users/dwskme/.cache/.bun/bin
fish_add_path /Users/dwskme/.spicetify
fish_add_path /Users/dwskme/.lmstudio/bin

# Node (NVM v24.11.0 LTS)
set -e npm_config_prefix
if test -d ~/.nvm/versions/node/v24.11.0/bin
    fish_add_path ~/.nvm/versions/node/v24.11.0/bin
end

# Java (Amazon Corretto 11)
if test -d /Library/Java/JavaVirtualMachines/amazon-corretto-11.jdk/Contents/Home/bin
    fish_add_path /Library/Java/JavaVirtualMachines/amazon-corretto-11.jdk/Contents/Home/bin
end

# Dynamic Wallust colors
if test -e ~/.cache/wallust/colors.fish
    source ~/.cache/wallust/colors.fish
end

# --- Interactive 10x Keyboard-First Setup ---
if status is-interactive
    fish_vi_key_bindings

    type -q starship && starship init fish | source
    type -q zoxide && zoxide init fish --cmd cd | source
    type -q fzf && fzf --fish | source
    type -q atuin && atuin init fish | source
    type -q direnv && direnv hook fish | source

    # Core CLI & TUI Aliases
    alias python="python3"
    alias v="nvim"
    alias lg="lazygit"
    alias ld="lazydocker"
    alias sql="lazysql"
    alias tok="tokscale"
    alias post="posting"
    alias sr="serie"
    alias hr="herdr"
    alias k="kubectl"
    alias kx="kubectx"
    alias wall="theme wall"
    alias ls="eza --icons --group-directories-first"
    alias ll="eza -la --icons --group-directories-first --git"
    alias lt="eza --tree --level=2 --icons"
    alias cat="bat --paging=never"

    # Yazi wrapper: cd into last visited directory on quit
    function y
        set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
        yazi $argv --cwd-file="$tmp"
        if set -l cwd (command cat -- "$tmp"); and test -n "$cwd"; and test "$cwd" != "$PWD"
            builtin cd -- "$cwd"
        end
        rm -f -- "$tmp"
    end
end


# Added by Antigravity CLI installer
set -gx PATH "/Users/dwskme/.local/bin" $PATH
