#!/bin/bash
set -e  # Exit on error

echo "Starting system setup..."

echo "Updating system..."
sudo apt update && sudo apt upgrade -y

echo "Installing packages..."
sudo apt install -y \
  curl \
  wget \
  fzf \
  micro \
  git \
  gnome-tweaks \
  python3-pip \
  python3-virtualenv

echo "Installing Google Chrome..."
wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt install -y ./google-chrome-stable_current_amd64.deb
rm google-chrome-stable_current_amd64.deb

echo "Installing Visual Studio Code..."
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
sudo sh -c 'echo "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" > /etc/apt/sources.list.d/vscode.list'
sudo apt update
sudo apt install -y code
rm packages.microsoft.gpg

echo "Disabling GNOME tiling prompt..."
gsettings set org.gnome.shell.extensions.tiling-assistant enable-tiling-popup false || true

echo "Updating ~/.bashrc configurations..."

BASHRC="$HOME/.bashrc"

if ! grep -q "fzf keybindings" "$BASHRC"; then
  echo "" >> "$BASHRC"
  echo "# Enable fzf keybindings and completion" >> "$BASHRC"
  echo "[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash" >> "$BASHRC"
  echo "[ -f /usr/share/doc/fzf/examples/completion.bash ] && source /usr/share/doc/fzf/examples/completion.bash" >> "$BASHRC"
fi

if ! grep -q "export EDITOR=micro" "$BASHRC"; then
  echo "" >> "$BASHRC"
  echo "# Set micro as default editor" >> "$BASHRC"
  echo "export EDITOR=micro" >> "$BASHRC"
  echo "export VISUAL=micro" >> "$BASHRC"
fi

if ! grep -q "alias python=python3" "$BASHRC"; then
  echo "" >> "$BASHRC"
  echo "# Use python3 as python" >> "$BASHRC"
  echo "alias python=python3" >> "$BASHRC"
fi

echo "Installing Docker..."
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
rm get-docker.sh

echo "Adding user to docker group..."
sudo usermod -aG docker $USER

echo "Installing Docker Compose..."
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
  -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

echo "Setup complete."
echo ""
echo "Note: Please log out and log back in, or run 'newgrp docker' for Docker group to take effect."
echo "Then run 'source ~/.bashrc' to activate the updated shell configuration."
