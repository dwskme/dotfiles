# ==========================================================
# Go (generated)
# ==========================================================
set -x GOPATH "$HOME/go"
set -x GOBIN "$GOPATH/bin"
set -x GO111MODULE on
set -x GOPRIVATE ""
set -x GOPROXY "https://proxy.golang.org,direct"

fish_add_path "$GOBIN"

function go-install-tools
    echo "Installing Go development tools..."
    go install golang.org/x/tools/gopls@latest
    go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
    go install github.com/go-delve/delve/cmd/dlv@latest
    go install github.com/cosmtrek/air@latest || true
    echo "✓ Go tools installed!"
end
