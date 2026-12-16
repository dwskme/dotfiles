# ==========================================================
# Rust (generated)
# ==========================================================
set -x CARGO_HOME "$HOME/.cargo"
set -x RUSTUP_HOME "$HOME/.rustup"
fish_add_path "$CARGO_HOME/bin"

function rust-install-tools
    echo "Installing Rust development tools..."
    rustup component add rls rust-src rust-analysis 2>/dev/null || true
    rustup component add rust-analyzer rustfmt clippy 2>/dev/null || true
    cargo install cargo-watch cargo-edit || true
    echo "✓ Rust tools installed!"
end
