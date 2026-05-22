#!/usr/bin/env bash
# =============================================================================
# setup_orchestrate_env.sh
# Sets up the development environment for watsonx Orchestrate ADK.
#
# What this script does:
#   1. Verifies Python 3.12+ is available
#   2. Installs packages from requirements.txt into the system Python path
#      (--break-system-packages, needed for MCP stdio tools)
#   3. Creates a virtual environment (orchestrate_venv)
#   4. Installs ibm-watsonx-orchestrate into the virtual environment
# =============================================================================

set -euo pipefail

# ── Colours ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helpers ───────────────────────────────────────────────────────────────────
info()    { echo -e "${CYAN}[INFO]${RESET}  $*"; }
success() { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}[ERROR]${RESET} $*" >&2; }
step()    { echo -e "\n${BOLD}── $* ${RESET}"; }

VENV_DIR="orchestrate_venv"

# ── Early exit: venv already set up ──────────────────────────────────────────
if [[ -d "$VENV_DIR" && -f "$VENV_DIR/bin/activate" ]]; then
    echo ""
    echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════════════════╗${RESET}"
    echo -e "${GREEN}${BOLD}║       Environment already set up — ready to go! ✅       ║${RESET}"
    echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    echo -e "  Activate your virtual environment with:"
    echo ""
    echo -e "    ${CYAN}source orchestrate_venv/bin/activate${RESET}"
    echo ""
    echo -e "  To force a full re-install, run:"
    echo ""
    echo -e "    ${CYAN}rm -rf orchestrate_venv && ./setup_orchestrate_env.sh${RESET}"
    echo ""
    exit 0
fi

# ── Fresh install ─────────────────────────────────────────────────────────────
echo ""
echo -e "${YELLOW}${BOLD}╔══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${YELLOW}${BOLD}║          Setting up wxO accelerator template ⏳          ║${RESET}"
echo -e "${YELLOW}${BOLD}╚══════════════════════════════════════════════════════════╝${RESET}"
echo ""

# ── Step 1: Locate a suitable Python binary ───────────────────────────────────
step "Step 1/4 — Checking Python version"

PYTHON_BIN=""

# Prefer an explicit python3.12+ binary; fall back to whatever python3 resolves to
for candidate in python3.13 python3.12 python3 python; do
    if command -v "$candidate" &>/dev/null; then
        version_string=$("$candidate" -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')" 2>/dev/null || true)
        major=$(echo "$version_string" | cut -d. -f1)
        minor=$(echo "$version_string" | cut -d. -f2)

        if [[ "$major" -ge 3 && "$minor" -ge 12 ]]; then
            PYTHON_BIN="$candidate"
            break
        fi
    fi
done

if [[ -z "$PYTHON_BIN" ]]; then
    error "Python 3.12 or above is required but was not found on this system."
    error ""
    error "Please install Python 3.12+ and make sure it is on your PATH."
    error "  • macOS (Homebrew) : brew install python@3.12"
    error "  • Ubuntu/Debian    : sudo apt install python3.12"
    error "  • pyenv            : pyenv install 3.12 && pyenv global 3.12"
    error "  • Download         : https://www.python.org/downloads/"
    exit 1
fi

FOUND_VERSION=$("$PYTHON_BIN" -c "import sys; print(sys.version.split()[0])")
success "Found Python $FOUND_VERSION  →  $PYTHON_BIN"

# ── Step 2: Install requirements.txt into the system Python path ──────────────
step "Step 2/4 — Installing MCP server dependencies"

REQUIREMENTS_FILE=".bob/mcp/requirements.txt"

if [[ ! -f "$REQUIREMENTS_FILE" ]]; then
    warn "$REQUIREMENTS_FILE not found in $(pwd) — skipping system-level install."
else
    info "Running: $PYTHON_BIN -m pip install -r $REQUIREMENTS_FILE --break-system-packages"
    if "$PYTHON_BIN" -m pip install -r "$REQUIREMENTS_FILE" --break-system-packages --quiet; then
        success "requirements.txt packages installed successfully."
    else
        # Some system Pythons don't need the flag; retry without it
        warn "--break-system-packages flag not supported on this system, retrying without it..."
        "$PYTHON_BIN" -m pip install -r "$REQUIREMENTS_FILE" --quiet
        success "requirements.txt packages installed successfully (without --break-system-packages)."
    fi
fi

# ── Step 3: Create the virtual environment ────────────────────────────────────
step "Step 3/4 — Creating virtual environment (orchestrate_venv)"

info "Running: $PYTHON_BIN -m venv $VENV_DIR"
"$PYTHON_BIN" -m venv "$VENV_DIR"
success "Virtual environment created at ./$VENV_DIR"

VENV_PYTHON="$VENV_DIR/bin/python"
VENV_PIP="$VENV_DIR/bin/pip"

# ── Step 4: Install ibm-watsonx-orchestrate inside the venv ──────────────────
step "Step 4/4 — Installing ibm-watsonx-orchestrate in the virtual environment"

info "Running: $VENV_PIP install ibm-watsonx-orchestrate --quiet"
"$VENV_PIP" install --upgrade pip --quiet
"$VENV_PIP" install ibm-watsonx-orchestrate --quiet
success "ibm-watsonx-orchestrate installed successfully."

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${GREEN}${BOLD}║          Environment setup complete! 🎉                  ║${RESET}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "${BOLD}To activate the virtual environment, run:${RESET}"
echo -e "${CYAN}  source $VENV_DIR/bin/activate${RESET}"
echo ""
echo -e "${BOLD}Virtual environment location:${RESET}"
source $VENV_DIR/bin/activate && which python
echo ""

# Made with Bob