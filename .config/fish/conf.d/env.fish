# ==========================================================
# Environment Configuration (generated)
# ==========================================================
# Evaluate brew prefix at fish runtime so it stays accurate if brew moves.
if type -q brew
    set -x BREW_PREFIX (brew --prefix)
else
    set -x BREW_PREFIX ""
end

# Basic PATHs
fish_add_path "$HOME/.local/bin"

if test -n "$BREW_PREFIX"
    fish_add_path "$BREW_PREFIX/bin"
    fish_add_path "$BREW_PREFIX/sbin"
end

# NVM for Fish (NVM_DIR will be set by installer)
set -x NVM_DIR "$HOME/.nvm"

# Go
set -x GOPATH "$HOME/go"
set -x GOBIN "$GOPATH/bin"
fish_add_path "$GOBIN"

# Java
set -x JAVA_HOME (command /usr/libexec/java_home 2>/dev/null || echo "")
if test -n "$JAVA_HOME"
    fish_add_path "$JAVA_HOME/bin"
end

# Cargo / Rust
set -x CARGO_HOME "$HOME/.cargo"
fish_add_path "$CARGO_HOME/bin"

# Ruby via Homebrew (if present)
if test -d "$BREW_PREFIX/opt/ruby/bin"
    fish_add_path "$BREW_PREFIX/opt/ruby/bin"
end

# GNU coreutils gnubin
if test -d "$BREW_PREFIX/opt/coreutils/libexec/gnubin"
    fish_add_path "$BREW_PREFIX/opt/coreutils/libexec/gnubin"
end
if test -d "$BREW_PREFIX/opt/findutils/libexec/gnubin"
    fish_add_path "$BREW_PREFIX/opt/findutils/libexec/gnubin"
end
if test -d "$BREW_PREFIX/opt/gnu-sed/libexec/gnubin"
    fish_add_path "$BREW_PREFIX/opt/gnu-sed/libexec/gnubin"
end
if test -d "$BREW_PREFIX/opt/gnu-tar/libexec/gnubin"
    fish_add_path "$BREW_PREFIX/opt/gnu-tar/libexec/gnubin"
end
if test -d "$BREW_PREFIX/opt/grep/libexec/gnubin"
    fish_add_path "$BREW_PREFIX/opt/grep/libexec/gnubin"
end

# Editors
set -x EDITOR 'nvim'
set -x VISUAL 'nvim'
set -x PAGER 'less'
set -x LESS '-R'

# XDG
set -x XDG_CONFIG_HOME "$HOME/.config"
set -x XDG_CACHE_HOME "$HOME/.cache"
set -x XDG_DATA_HOME "$HOME/.local/share"

# App specific
set -x DOCKER_CONFIG "$XDG_CONFIG_HOME/docker"
set -x KUBECONFIG "$XDG_CONFIG_HOME/kube/config"
set -x npm_config_prefix "$HOME/.local"

# Locale - set LANG; avoid setting LC_ALL unless absolutely necessary
set -x LANG "en_US.UTF-8"

# Micromamba placeholders
set -x MAMBA_EXE (command -v micromamba)
set -x MAMBA_ROOT_PREFIX "$HOME/micromamba"
