#!/bin/bash
# Clean Uninstaller for FDM VPN Lock

BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
SYS_DIR="$HOME/.config/systemd/user"

echo "🧹 Reverting security profiles and cleaning artifacts..."

# 1. Tear down Background Loop Services
echo "Stopping background daemon monitoring units..."
systemctl --user stop fdm-vpn-monitor.service || true
systemctl --user disable fdm-vpn-monitor.service || true
rm -f "$SYS_DIR/fdm-vpn-monitor.service"
systemctl --user daemon-reload

# 2. Clear Execution Logic binaries
if [ -f "$BIN_DIR/fdm-gatekeeper.sh" ]; then
    rm -f "$BIN_DIR/fdm-gatekeeper.sh"
    echo "✓ Security gatekeeper script removed."
fi

# 3. Restore Default App Shortcut behaviors
if [ -f "$APP_DIR/freedownloadmanager.desktop" ]; then
    rm -f "$APP_DIR/freedownloadmanager.desktop"
    echo "✓ Desktop shortcut reverted to system defaults."
fi

echo "✨ System successfully uninstalled and returned to stock configuration."
