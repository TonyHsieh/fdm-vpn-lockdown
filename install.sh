#!/bin/bash
# Idempotent Installer for FDM VPN Lock with Active NordVPN Checks

set -e

BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
SYS_DIR="$HOME/.config/systemd/user"

echo "⚙️  Running environment pre-checks..."

# 1. Verify Free Download Manager binary exists via the /usr/bin/fdm symlink
if [ ! -f "/usr/bin/fdm" ]; then
    echo "❌ Error: Free Download Manager binary/symlink not found at /usr/bin/fdm."
    echo "   Please double check your paru installation."
    exit 1
fi

# 2. Verify NordVPN CLI package is installed
if ! command -v nordvpn &> /dev/null; then
    echo "❌ Error: NordVPN CLI tool could not be found."
    exit 1
fi

# 3. Check if NordVPN is actively running and connected right now
echo "🔍 Checking NordVPN connection status..."
if ! nordvpn status | grep -qi "Connected"; then
    echo "❌ Installation Aborted: NordVPN is not running or connected."
    echo "   Please connect to a NordVPN server ('nordvpn connect') before running this installer."
    exit 1
fi
echo "✓ NordVPN active connection confirmed."

echo "🚀 Starting installation deployment..."

# 4. Prepare Local Bin Paths
mkdir -p "$BIN_DIR"
cp fdm-gatekeeper.sh "$BIN_DIR/fdm-gatekeeper.sh"
chmod +x "$BIN_DIR/fdm-gatekeeper.sh"

# 5. Configure Desktop Application Shortcut Menu overrides
mkdir -p "$APP_DIR"
if [ -f "/usr/share/applications/freedownloadmanager.desktop" ]; then
    cp /usr/share/applications/freedownloadmanager.desktop "$APP_DIR/"
    sed -i "s|^Exec=.*|Exec=$BIN_DIR/fdm-gatekeeper.sh %u|" "$APP_DIR/freedownloadmanager.desktop"
    echo "✓ Desktop application menu entry secured."
else
    echo "⚠️  Original desktop file not found. Creating fallback entry..."
    cat << DESKTOP > "$APP_DIR/freedownloadmanager.desktop"
[Desktop Entry]
Version=1.0
Name=Free Download Manager (VPN Locked)
Exec=$BIN_DIR/fdm-gatekeeper.sh %u
Terminal=false
Type=Application
Icon=freedownloadmanager
Categories=Network;FileTransfer;
DESKTOP
fi

# 6. Deploy and Initialize User Systemd Daemon Services
mkdir -p "$SYS_DIR"
sed "s|/home/%u|$HOME|g" fdm-vpn-monitor.service > "$SYS_DIR/fdm-vpn-monitor.service"

echo "🔄 Reloading systemd configurations..."
systemctl --user daemon-reload
systemctl --user enable fdm-vpn-monitor.service
systemctl --user restart fdm-vpn-monitor.service

echo "✨ Done! Free Download Manager is now locked down tight to your NordVPN connection."
