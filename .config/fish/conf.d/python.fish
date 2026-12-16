# ==========================================================
# Python (generated)
# ==========================================================
set -x PYTHONUNBUFFERED 1
set -x PYTHONDONTWRITEBYTECODE 1
set -x PIP_REQUIRE_VIRTUALENV false
set -x UV_PYTHON_PREFERENCE only-managed

# UV completions
if type -q uv
    uv generate-shell-completion fish | source
end

function py-install-tools
    echo "Installing Python development tools..."
    uv tool install jupyterlab || true
    uv tool install ipython || true
    uv tool install ruff || true
    uv tool install mlflow || true
    uv tool install mypy || true
    uv tool install pytest || true
    uv tool install pre-commit || true
    uv tool install bandit || true
    echo "✓ Python tools installed!"
end

function py-install-ai-tools
    echo "Installing AI/ML Python packages..."
    uv tool install chromadb || true
    uv tool install litellm || true
    uv tool install huggingface-hub || true
    echo "✓ AI/ML tools installed!"
end
