# dotfiles

System configuration (nvim, vim, tmux, bash, starship) for macOS and Linux/WSL.

## Quick Setup

Run the setup script to automatically install dependencies and configure everything:

```bash
# Clone the repo first if you haven't already
git clone ssh://git@github.com/uditnbansal/dotfiles.git ~/.config/dotfiles

# Run the setup script
~/.config/dotfiles/setup.sh
```

The script will:
- Install required packages (neovim, tmux, ripgrep, zoxide, fzf, etc.)
- Install Starship prompt
- Install Rust toolchain
- Install tree-sitter-cli for Neovim
- Clone and setup git submodules (tmux plugin manager)
- Create all necessary symlinks

## Manual Setup

If you prefer to set things up manually:

### 1. Install Dependencies

**macOS:**
```bash
brew install vim neovim tmux ripgrep zoxide git curl unzip python3 nodejs npm
brew tap homebrew/cask-fonts
brew install --cask font-hack-nerd-font
```

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install -y vim tmux git curl unzip build-essential \
    python3 python3-pip nodejs npm ripgrep zoxide

# Neovim (latest from PPA)
sudo add-apt-repository ppa:neovim-ppa/unstable
sudo apt update && sudo apt install -y neovim
```

### 2. Install Starship Prompt
```bash
curl -sS https://starship.rs/install.sh | sh
```

### 3. Install fzf (from git for better shell integration)
```bash
mkdir -p ~/.local/third-party
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.local/third-party/fzf
~/.local/third-party/fzf/install
```

### 4. Install Rust (for tree-sitter, etc.)
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

### 5. Install tree-sitter-cli (for Neovim parsers)
```bash
npm i -g tree-sitter-cli
```

### 6. Clone Dotfiles
```bash
git clone ssh://git@github.com/uditnbansal/dotfiles.git ~/.config/dotfiles
cd ~/.config/dotfiles
git submodule update --init --recursive
```

### 7. Create Symlinks
```bash
DOTFILES=$HOME/.config/dotfiles
cd $HOME

# Shell
ln -sf $DOTFILES/shell/bash/bashrc .bashrc

# Git
ln -sf $DOTFILES/gitconfig .gitconfig

# Tmux
ln -sf $DOTFILES/tmux/tmux.conf .tmux.conf

# Neovim
ln -sf $DOTFILES/nvim ~/.config/nvim

# Starship
ln -sf $DOTFILES/shell/starship.toml ~/.config/starship.toml

# Vim (legacy)
ln -sf $DOTFILES/vim .vim
ln -sf .vim/vimrc .vimrc
```

## Post-Setup

1. Restart your terminal or run `source ~/.bashrc`
2. Open tmux and press `prefix + I` to install tmux plugins
3. Open nvim and let lazy.nvim install plugins automatically

## Structure

```
dotfiles/
├── gitconfig           # Git configuration
├── nvim/               # Neovim configuration
├── shell/
│   ├── bash/           # Bash-specific configs
│   │   └── bashrc      # Main bashrc
│   ├── aliases.sh      # Shell aliases
│   ├── exports.sh      # Environment variables
│   ├── functions.sh    # Shell functions
│   └── starship.toml   # Starship prompt config
├── tmux/
│   ├── tmux.conf       # Tmux configuration
│   └── tpm/            # Tmux Plugin Manager (submodule)
├── vim/                # Vim configuration (legacy)
└── setup.sh            # Automated setup script
```
