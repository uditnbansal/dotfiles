#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# Dotfiles Setup Script
# Automated setup for a new machine with all the dev tools and configs
# ============================================================================

DOTFILES="${HOME}/.config/dotfiles"
THIRD_PARTY="${HOME}/.local/third-party"
NO_SUDO="${NO_SUDO:-0}"  # Set NO_SUDO=1 to skip steps requiring sudo

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ============================================================================
# Detect OS
# ============================================================================
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ -f /etc/debian_version ]]; then
        echo "debian"
    elif [[ -f /etc/redhat-release ]]; then
        echo "redhat"
    else
        echo "unknown"
    fi
}

OS=$(detect_os)
info "Detected OS: $OS"

# ============================================================================
# Install packages based on OS
# ============================================================================
install_packages() {
    if [[ "$NO_SUDO" == "1" ]]; then
        warn "Skipping package installation (NO_SUDO=1)"
        return
    fi

    info "Installing packages..."

    case $OS in
        macos)
            if ! command -v brew &>/dev/null; then
                info "Installing Homebrew..."
                /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            fi
            brew install vim neovim tmux ripgrep zoxide git curl unzip \
                python3 nodejs npm build-essential
            brew tap homebrew/cask-fonts
            brew install --cask font-hack-nerd-font
            ;;
        debian)
            sudo apt update -y
            sudo apt install -y \
                vim tmux git curl unzip \
                build-essential gcc g++ make cmake pkg-config \
                python3 python3-pip \
                nodejs npm \
                ripgrep zoxide
            # Neovim from PPA for latest version
            if ! command -v nvim &>/dev/null; then
                info "Adding Neovim PPA..."
                sudo apt-get install -y software-properties-common
                sudo add-apt-repository -y ppa:neovim-ppa/unstable
                sudo apt update -y
                sudo apt install -y neovim
            fi
            ;;
        redhat)
            sudo dnf install -y \
                vim neovim tmux git curl unzip \
                gcc gcc-c++ make cmake \
                python3 python3-pip \
                nodejs npm \
                ripgrep zoxide
            ;;
        *)
            error "Unknown OS. Please install packages manually."
            exit 1
            ;;
    esac
    success "Packages installed"
}

# ============================================================================
# Install Starship prompt
# ============================================================================
install_starship() {
    if ! command -v starship &>/dev/null; then
        if [[ "$NO_SUDO" == "1" ]]; then
            info "Installing Starship to ~/.local/bin (no sudo)..."
            curl -sS https://starship.rs/install.sh | sh -s -- -y -b "${HOME}/.local/bin"
        else
            info "Installing Starship..."
            curl -sS https://starship.rs/install.sh | sudo sh -s -- -y
        fi
        success "Starship installed"
    else
        success "Starship already installed"
    fi
}

# ============================================================================
# Install Rust
# ============================================================================
install_rust() {
    if ! command -v rustc &>/dev/null; then
        info "Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        source "${HOME}/.cargo/env"
        success "Rust installed"
    else
        success "Rust already installed"
    fi
}

# ============================================================================
# Install fzf from git (better integration than package manager)
# ============================================================================
install_fzf() {
    if [[ ! -d "${THIRD_PARTY}/fzf" ]]; then
        info "Installing fzf from git..."
        mkdir -p "${THIRD_PARTY}"
        git clone --depth 1 https://github.com/junegunn/fzf.git "${THIRD_PARTY}/fzf"
        "${THIRD_PARTY}/fzf/install" --all --no-bash --no-zsh --no-fish
        success "fzf installed"
    else
        success "fzf already installed"
    fi
}

# ============================================================================
# Install tree-sitter-cli (for Neovim)
# ============================================================================
install_treesitter() {
    if ! command -v tree-sitter &>/dev/null; then
        if [[ "$NO_SUDO" == "1" ]]; then
            info "Installing tree-sitter-cli to user prefix (no sudo)..."
            npm i -g tree-sitter-cli 2>/dev/null || warn "tree-sitter-cli install failed (npm may need --prefix)"
        else
            info "Installing tree-sitter-cli..."
            sudo npm i -g tree-sitter-cli
        fi
        success "tree-sitter-cli installed"
    else
        success "tree-sitter-cli already installed"
    fi
}

# ============================================================================
# Clone dotfiles repo
# ============================================================================
clone_dotfiles() {
    if [[ ! -d "${DOTFILES}" ]]; then
        info "Cloning dotfiles..."
        mkdir -p "${HOME}/.config"
        git clone ssh://git@github.com/uditnbansal/dotfiles.git "${DOTFILES}"
        success "Dotfiles cloned"
    else
        success "Dotfiles already exist"
    fi

    info "Initializing git submodules..."
    cd "${DOTFILES}"
    git submodule update --init --recursive
    success "Submodules initialized"
}

# ============================================================================
# Create symlinks
# ============================================================================
create_symlinks() {
    info "Creating symlinks..."

    # Backup existing files
    backup_if_exists() {
        local file=$1
        if [[ -e "$file" && ! -L "$file" ]]; then
            warn "Backing up existing $file to ${file}.bak"
            mv "$file" "${file}.bak"
        elif [[ -L "$file" ]]; then
            rm "$file"
        fi
    }

    cd "${HOME}"

    # Shell configs
    backup_if_exists "${HOME}/.bashrc"
    ln -sf "${DOTFILES}/shell/bash/bashrc" "${HOME}/.bashrc"
    success "Linked .bashrc"

    # Git config
    backup_if_exists "${HOME}/.gitconfig"
    ln -sf "${DOTFILES}/gitconfig" "${HOME}/.gitconfig"
    success "Linked .gitconfig"

    # Tmux config
    backup_if_exists "${HOME}/.tmux.conf"
    ln -sf "${DOTFILES}/tmux/tmux.conf" "${HOME}/.tmux.conf"
    success "Linked .tmux.conf"

    # Neovim config
    mkdir -p "${HOME}/.config"
    backup_if_exists "${HOME}/.config/nvim"
    ln -sf "${DOTFILES}/nvim" "${HOME}/.config/nvim"
    success "Linked nvim config"

    # Starship config
    backup_if_exists "${HOME}/.config/starship.toml"
    ln -sf "${DOTFILES}/shell/starship.toml" "${HOME}/.config/starship.toml"
    success "Linked starship.toml"

    # Vim config (legacy)
    backup_if_exists "${HOME}/.vim"
    ln -sf "${DOTFILES}/vim" "${HOME}/.vim"
    backup_if_exists "${HOME}/.vimrc"
    ln -sf "${HOME}/.vim/vimrc" "${HOME}/.vimrc"
    success "Linked vim config"

    success "All symlinks created"
}

# ============================================================================
# Main
# ============================================================================
main() {
    # Parse args
    for arg in "$@"; do
        case $arg in
            --no-sudo) NO_SUDO=1 ;;
            *) warn "Unknown argument: $arg" ;;
        esac
    done

    echo ""
    echo "=============================================="
    echo "         Dotfiles Setup Script"
    [[ "$NO_SUDO" == "1" ]] && echo "         (no-sudo mode)"
    echo "=============================================="
    echo ""

    install_packages
    install_starship
    install_rust
    install_fzf
    install_treesitter
    clone_dotfiles
    create_symlinks

    echo ""
    success "Setup complete! 🎉"
    echo ""
    info "Next steps:"
    echo "  1. Restart your terminal or run: source ~/.bashrc"
    echo "  2. Open tmux and press prefix + I to install tmux plugins"
    echo "  3. Open nvim and let lazy.nvim install plugins"
    echo ""
}

main "$@"

