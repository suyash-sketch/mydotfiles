#!/bin/bash

# exit immediately if a command exits with a non zero status
set -e

# get the absolute path to the dotfiles dir 
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"


echo "Starting system setup..."

# 1. detect OS and install package-manager tools
if [ -f /etc/os-release ]; then
    . /etc/os-release

    if [ "$ID" = "fedora" ]; then
        echo "Detected Fedora. Installing tools via dnf..."
        # Removed tmux here
        sudo dnf install -y zsh neovim fastfetch helix curl eza zsh-autosuggestions zsh-syntax-highlighting unzip fontconfig clang clang-tools-extra cmake ninja-build lldb clang-format

    elif [ "$ID" = "ubuntu" ] || [ "$ID" = "debian" ]; then
        echo "Detected ubuntu/debian. Installing tools via apt..."
        sudo apt update
        sudo apt install -y software-properties-common
        
        # Add the Helix PPA so apt knows where to find it
        sudo add-apt-repository -y ppa:maveonair/helix-editor
        sudo apt update
        
        # Now apt can successfully install helix 
        sudo apt install -y zsh neovim fastfetch helix curl zsh-autosuggestions zsh-syntax-highlighting unzip fontconfig clang clangd cmake ninja-build lldb clang-format
    else
        # Removed tmux from the error message
        echo "Unsupported operating system: $ID. Please install zsh, neovim, fastfetch, curl manually."
    fi
else
    echo "Could not detect operating system. Please install zsh, neovim, fastfetch, curl manually."
fi

# 2. install starship via official script
if ! command -v starship &> /dev/null; then
    echo "Installing starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- -y
else
    echo "starship is already installed."
fi 

# 3. install herdr via official script
if ! command -v herdr &> /dev/null; then
    echo "Installing herdr..."
    curl -fsSL https://herdr.dev/install.sh | sh
else
    echo "herdr is already installed."
fi

# 4. install uv via official script
if ! command -v uv &> /dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
else
    echo "uv is already installed."
fi

# 4b. Install Python 3.13 using uv if python is missing
if ! command -v python3 &> /dev/null; then
    echo "Python 3 is not installed. Installing Python 3.13 via uv..."
    $HOME/.local/bin/uv python install 3.13
else
    echo "Python is already installed."
fi

# Install Nerd Fonts if a display is present AND we are NOT in WSL
# WSL via cmd, powershell etc, cannot read fonts stored inside the Linux ~/.local/share/fonts directory. You will still see broken icons.
if { [ -n "$WAYLAND_DISPLAY" ] || [ -n "$DISPLAY" ]; } && ! grep -qi microsoft /proc/version; then
    FONT_NAME="JetBrainsMono"
    FONT_DIR="$HOME/.local/share/fonts"
    
    if fc-list : family | grep -qi "$FONT_NAME Nerd Font"; then
        echo "$FONT_NAME Nerd Font is already installed."
    else
        echo "Installing $FONT_NAME Nerd Font..."
        mkdir -p "$FONT_DIR"
        
        # Download latest zip of the font from GitHub
        TEMP_ZIP="/tmp/${FONT_NAME}.zip"
        URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/v3.5.1/${FONT_NAME}.zip"
        
        curl -sL "$URL" -o "$TEMP_ZIP"
        unzip -q "$TEMP_ZIP" -d "$FONT_DIR"
        rm "$TEMP_ZIP"
        
        # Refresh system font cache
        fc-cache -f -v > /dev/null 2>&1
        echo "Nerd Font installed successfully."
    fi
else
    echo "Headless environment detected. Skipping Nerd Font installation."
fi

# Install Web LSPs (HTML, CSS, Tailwind, Typescript 7)
if command -v npm &> /dev/null; then
    echo "Installing Typscript compiler and HTML, CSS, and Tailwind language servers..."
    npm install -g typescript vscode-langservers-extracted @tailwindcss/language-server
else
    echo "NPM is not installed. Skipping Node-based language servers."
fi

# Install Python Language Server via uv
if command -v uv &> /dev/null; then
    echo "Installing Python LSP..."
    $HOME/.local/bin/uv tool install pyrefly
else
    echo "uv is not installed. Skipping Python LSP."
fi

# Link a config while preserving any existing real file or directory.
link_config() {
    source_path="$1"
    target_path="$2"

    if [ ! -e "$source_path" ]; then
        echo "Skipping missing config: $source_path"
        return
    fi

    mkdir -p "$(dirname "$target_path")"
    if [ -L "$target_path" ] && [ "$(readlink "$target_path")" = "$source_path" ]; then
        echo "Already linked: $target_path"
        return
    fi

    if [ -e "$target_path" ] || [ -L "$target_path" ]; then
        backup_path="${target_path}.backup.$(date +%Y%m%d%H%M%S)"
        echo "Backing up existing $target_path to $backup_path"
        mv "$target_path" "$backup_path"
    fi

    ln -s "$source_path" "$target_path"
    echo "Linked $target_path"
}

# Link shell and CLI tool configuration directories.
echo "Linking home and CLI configuration files..."
link_config "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"

for config in fastfetch nvim starship tmux herdr helix; do
    link_config "$DOTFILES_DIR/$config" "$HOME/.config/$config"
done

# Ghostty requires a graphical session. Headless machines skip it.
if [ -n "$WAYLAND_DISPLAY" ] || [ -n "$DISPLAY" ]; then
    echo "Graphical environment detected. Linking Ghostty..."
    link_config "$DOTFILES_DIR/ghostty" "$HOME/.config/ghostty"
else
    echo "Headless environment detected. Skipping Ghostty."
fi

# 6. change default shell to zsh
if [ "$SHELL" != "/usr/bin/zsh" ] && [ "$SHELL" != "/bin/zsh" ]; then
    echo "Changing default shell to zsh..."
    ZSH_PATH=$(which zsh)
    chsh -s "$ZSH_PATH"
fi

echo "Done! your system is fully set up"
