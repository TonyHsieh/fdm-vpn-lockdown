#!/bin/bash
# Description: Gatekeeper launcher and runtime check utility for FDM

VPN_INT="nordlynx" # Default for NordVPN native WireGuard protocol

check_vpn() {
    # 1. Check if the network interface exists
    if ! ip link show dev "$VPN_INT" > /dev/null 2>&1; then
        return 1
    fi
    
    # 2. Double-check via NordVPN status CLI to verify it's connected
    if command -v nordvpn &> /dev/null; then
        if ! nordvpn status | grep -qi "Connected"; then
            return 1
        fi
    fi
    
    return 0
}

case "$1" in
    --check-and-kill)
        # Daemon mode loop: Check if FDM is running, then verify VPN status
        if pgrep -f "freedownloadmanager" > /dev/null || pgrep -x "fdm" > /dev/null; then
            if ! check_vpn; then
                pkill -9 -f "freedownloadmanager"
                pkill -9 -x "fdm"
                notify-send -u critical "VPN Drop Protection" "NordVPN connection dropped! Free Download Manager was instantly killed."
            fi
        fi
        ;;
    *)
        # Normal execution launcher path
        if check_vpn; then
            echo "NordVPN active and connected. Launching FDM..."
            /usr/bin/fdm "$@" &
        else
            notify-send -u critical "Security Block" "Free Download Manager blocked! NordVPN is not active or connected."
            echo "Error: NordVPN is down. Aborting launch."
            exit 1
        fi
        ;;
esac
