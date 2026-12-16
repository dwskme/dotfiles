# --- Existing Environment & Tool Integrations ---
if test -e ~/.cache/hellwal/variablesfish.fish
    source ~/.cache/hellwal/variablesfish.fish
end
if test -e ~/.cache/hellwal/terminal.sh
    sh ~/.cache/hellwal/terminal.sh
end

source ~/.orbstack/shell/init2.fish 2>/dev/null || :
eval (/opt/homebrew/bin/brew shellenv fish)

fish_add_path /Users/dwskme/.spicetify
fish_add_path /Users/dwskme/.lmstudio/bin
fish_add_path /Users/dwskme/.local/bin

# NVM (Node v24.11.0 LTS) — avoid npm_config_prefix conflict
set -e npm_config_prefix
if test -d ~/.nvm/versions/node/v24.11.0/bin
    fish_add_path ~/.nvm/versions/node/v24.11.0/bin
end

# Java (Amazon Corretto 11 default)
if test -d /Library/Java/JavaVirtualMachines/amazon-corretto-11.jdk/Contents/Home/bin
    fish_add_path /Library/Java/JavaVirtualMachines/amazon-corretto-11.jdk/Contents/Home/bin
end

# --- Interactive 10x Keyboard-Centric Setup ---
if status is-interactive
    # Vim keybindings in shell (Esc for normal mode, i for insert)
    fish_vi_key_bindings

    # Tool initializations
    type -q starship && starship init fish | source
    type -q zoxide && zoxide init fish --cmd cd | source
    type -q fzf && fzf --fish | source
    type -q atuin && atuin init fish | source
    type -q direnv && direnv hook fish | source

    # Modern CLI Aliases
    alias python="python3"
    alias v="nvim"
    alias lg="lazygit"
    alias k="kubectl"
    alias kx="kubectx"
    alias ls="eza --icons --group-directories-first"
    alias ll="eza -la --icons --group-directories-first --git"
    alias lt="eza --tree --level=2 --icons"
    alias cat="bat --paging=never"

    # Primeagen-style tmux sessionizer (Ctrl+F)
    function tmux-sessionizer
        set -l selected (find ~/ ~/.gemini/antigravity/scratch -maxdepth 2 -type d 2>/dev/null | fzf)
        if test -n "$selected"
            set -l session_name (basename "$selected" | tr '.' '_')
            if not tmux has-session -t "$session_name" 2>/dev/null
                tmux new-session -ds "$session_name" -c "$selected"
            end
            if test -n "$TMUX"
                tmux switch-client -t "$session_name"
            else
                tmux attach-session -t "$session_name"
            end
        end
        commandline -f repaint
    end

    bind -M insert \cf tmux-sessionizer
    bind -M default \cf tmux-sessionizer
end

# --- Trending TUI Aliases ---
alias ld="lazydocker"
alias post="posting"
alias sr="serie"
alias yz="yazi"
