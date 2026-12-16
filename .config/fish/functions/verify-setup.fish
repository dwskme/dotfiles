function verify-setup
    echo "=== Checking installations ==="

    if type -q go
        echo "✓ Go:" (go version)
    else
        echo "✗ Go: not installed"
    end

    if type -q python3
        echo "✓ Python:" (python3 --version)
    else
        echo "✗ Python: not installed"
    end

    if type -q node
        echo "✓ Node:" (node --version)
    else
        echo "✗ Node: not installed"
    end

    if type -q rustc
        echo "✓ Rust:" (rustc --version)
    else
        echo "✗ Rust: not installed"
    end

    if type -q nvm
        echo "✓ NVM installed"
    else
        echo "✗ NVM: not installed"
    end

    if type -q uv
        echo "✓ UV:" (uv --version)
    else
        echo "✗ UV: not installed"
    end

    if type -q micromamba
        echo "✓ Micromamba:" (micromamba --version)
    else
        echo "✗ Micromamba: not installed"
    end

    if type -q pnpm
        echo "✓ pnpm:" (pnpm --version)
    else
        echo "✗ pnpm: not installed"
    end

    if type -q docker
        echo "✓ Docker:" (docker --version)
    else
        echo "✗ Docker: not installed"
    end

    if type -q kubectl
        echo "✓ kubectl:" (kubectl version --client --short 2>/dev/null)
    else
        echo "✗ kubectl: not installed"
    end

    echo ""
    echo "=== Environment Variables ==="
    echo "GOPATH: $GOPATH"
    echo "CARGO_HOME: $CARGO_HOME"
    echo "MAMBA_ROOT_PREFIX: $MAMBA_ROOT_PREFIX"
    echo "NVM_DIR: $NVM_DIR"

    echo ""
    echo "=== PATH ==="
    echo $PATH | tr ' ' '\n'

    echo ""
    echo "Run py-install-tools / py-install-ai-tools / go-install-tools / rust-install-tools as needed."
end
