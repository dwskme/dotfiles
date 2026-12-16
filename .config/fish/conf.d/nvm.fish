# ==========================================================
# NVM for Fish (generated)
# ==========================================================
set -x NVM_DIR "$HOME/.nvm"

# Use bass to source nvm if available
if test -s "$NVM_DIR/nvm.sh"
    if type -q bass
        bass source $NVM_DIR/nvm.sh --no-use >/dev/null 2>&1
    else
        echo "WARNING: bass not installed. To auto-load NVM in fish, run: fisher install edc/bass"
    end
end

# A simple nvm function to call through bass if available
function nvm
    if type -q bass
        bass source $NVM_DIR/nvm.sh --no-use ';' nvm $argv
    else
        echo "nvm: bass not installed; install with: fisher install edc/bass"
    end
end

# Load default node version if alias exists
if test -f "$NVM_DIR/alias/default"
    set -l DEFAULT_NODE_VERSION (cat $NVM_DIR/alias/default 2>/dev/null)
    if test -n "$DEFAULT_NODE_VERSION"
        set -x PATH $NVM_DIR/versions/node/$DEFAULT_NODE_VERSION/bin $PATH
    end
end
