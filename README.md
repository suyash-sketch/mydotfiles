<p align="center" >
    <img src="kitty-herdr-terminal.gif" width="80%">
</p>


## 🚀 Installation
### Prerequisites

Install Git and Node.js (latest LTS recommended). without `npm`, the installer skips the Node-based language servers.

#### javascript runtime environment - nodeJs (latest LTS preferred)

* follow steps from official documentation of nodejs here:  
[nodeJs Official Docs](https://nodejs.org/en/download)  

Clone the repository and run the installer:

*On fedora:*
```
sudo dnf install -y git  
```
*On Ubuntu:*
```
sudo apt-get install -y git
```

```
git clone https://github.com/suyash-sketch/mydotfiles.git ~/dotfiles  
```

```
cd ~/dotfiles  
```

```
chmod +x install.sh  
```

```
./install.sh  
```

The installer installs system packages and tools, then links the Zsh, Fastfetch, Neovim, Starship, tmux, herdr, and Helix configs from this repository. Ghostty is linked when a graphical session is detected. Existing config files and directories at the destination are moved to timestamped `.backup.*` paths before linking. The `hypr`, `noctalia`, `omakase`, and `zed` directories are not installed by this script.

### Install tmux plugins

TPM (the tmux plugin manager) is included in this repository and is available through the tmux config link; you do not need to clone it separately. After installation, reload the tmux config:

```
tmux source-file ~/.config/tmux/tmux.conf
```

Then install the configured plugins from inside tmux by pressing the configured prefix (backtick, `` ` ``) followed by `Shift+i`:

```
`, then Shift+i
```

## 🪟 Windows & WSL Users: Setting Up Nerd Fonts

If you are using WSL, this installation script will skip installing local Linux fonts. Because your terminal is drawn by Windows, you must install the Nerd Font directly on your Windows host machine for icons (like Starship and Fastfetch) to render correctly in Windows Terminal, PowerShell, or Command Prompt.

Step 1: Download a Nerd Font  
1. Go to the [Nerd Fonts Releases page](https://www.nerdfonts.com/font-downloads)  

2. Download your preferred font (e.g., JetBrainsMono.zip).  

Step 2: Install the Font on Windows  
1. Extract the downloaded .zip folder.  

2. Select all the .ttf files inside, right-click, and select Install (or Install for all users).

Step 3: Configure Your Windows Applications  
Now you need to tell your Windows apps to use this font:  
* Windows Terminal:  
Open Settings (Ctrl + ,) --> Click on Defaults (under Profiles) --> Appearance --> Change the Font face to your new Nerd Font (e.g., JetBrainsMono NFP).  

* VS Code (Remote WSL):  
Open Settings (Ctrl + ,) --> Search for terminal font --> Set Terminal > Integrated: Font Family to 'JetBrainsMono Nerd Font'.  

* Legacy PowerShell / Command Prompt:  
Right-click the title bar --> Properties --> Font tab --> Select your Nerd Font from the list. *(Note: Windows Terminal is highly recommended over legacy consoles).*
