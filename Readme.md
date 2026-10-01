# Free Download Manager (FDM) NordVPN Lockdown & Kill-Switch

A production-grade, lightweight automation package designed for Arch Linux / CachyOS to ensure that **Free Download Manager (FDM)** never launches or leaks data over the public internet without an active, secure NordVPN connection.

## 🌟 Features

* **Dual-Layer Security Interlock:**
  1. **Launch Gatekeeper:** Modifies the system desktop shortcut configuration. Clicking the application menu icon triggers a validation check—if NordVPN is down, FDM is safely blocked from opening.
  2. **Active Runtime Monitor Daemon:** A persistent, lightweight background agent checks your network interface states every **3 seconds**. If your NordVPN tunnel drops mid-download, it issues an immediate `SIGKILL` (`pkill -9`) to FDM before data leaks across your public IP.
* **Desktop Notifications:** Leverages native system alerts (`notify-send`) to instantly warn you if an unsafe execution was prevented or if a live download process was emergency killed.
* **100% Idempotent Installer:** Safe to run repeatedly to apply updates, fix environment path shifts, or re-verify file health without corrupting configurations.
* **Clean Uninstaller:** Safely unwinds user configurations and returns FDM to native system behavior instantly.
* **Zero Root/Sudo Dependency:** Operates fully within your personal user namespace (`~/.local/` and `systemd --user`), keeping your core system footprint minimal and secure.

---

## 📂 Project Structure

```text
fdm-vpn-lockdown/
├── README.md               # This documentation file
├── fdm-gatekeeper.sh       # Interlock verification and launch logic
├── fdm-vpn-monitor.service # Systemd service tracking network interfaces
├── install.sh              # Idempotent deployment utility
└── uninstall.sh            # Complete environment cleanup utility
```

---

## 🚀 Installation & Removal

### Deploy Lockdown
```bash
./install.sh
```
* Pre-checks that both `fdm` and `nordvpn` CLI are present and that NordVPN is actively connected.
* Installs the gatekeeper to `~/.local/bin/fdm-gatekeeper.sh`.
* Configures application desktop entry override.
* Enables and starts `fdm-vpn-monitor.service` via `systemctl --user`.

### Uninstall & Restore Defaults
```bash
./uninstall.sh
```
* Stops and disables the systemd monitor daemon.
* Removes custom scripts and desktop shortcuts, reverting FDM to system defaults.

---

## 🔧 Troubleshooting & FAQ

### 1. NordVPN Fails to Connect ("We couldn't connect you to the VPN") / FDM Blocked
* **Symptom:** FDM will not launch (blocked by gatekeeper) or is immediately killed. Running `nordvpn connect` repeatedly fails with:
  > *"We couldn't connect you to the VPN. Please check your internet connection and try again."*  
  Meanwhile, `nordvpn account` still displays an active subscription.
* **Root Cause:** A silent authentication token or WireGuard key expiration on NordVPN's servers. The local client caches account status, but server-side handshake requests are rejected.
* **Diagnosis:** Inspect daemon logs for authentication/key errors:
  ```bash
  journalctl -u nordvpnd -n 30 --no-pager | grep -iE "invalidkey|auth_failed|expired"
  ```
  *(Look for `TelioError: InvalidKey` on NordLynx or `AUTH_FAILED,Authentication Rejected` on OpenVPN).*
* **Solution:** Force a session reset by logging out and back in:
  ```bash
  nordvpn logout
  nordvpn login
  ```
  *(Tip: To avoid opening a browser, generate a token from your [Nord Account Dashboard](https://my.nordaccount.com/admin/access-tokens/) and run `nordvpn login --token "<token>"`).*

---

### 2. Does Post-Quantum VPN (PQE) Slow Down Downloads?
* **Answer:** **No, throughput is virtually identical.**
* **How It Works:** Post-quantum encryption uses **ML-KEM** (NIST-standardized lattice cryptography) **only during the initial handshake** to securely negotiate session keys. Once connected, all bulk traffic (including multi-gigabyte downloads) is encrypted and decrypted using standard, hardware-accelerated **WireGuard symmetric ciphers (ChaCha20-Poly1305)**.
* **Compatibility Notes:**
  * Requires **NordLynx** protocol (`nordvpn set technology nordlynx`).
  * Incompatible with **Meshnet**, **Dedicated IP**, and **OpenVPN**.
* **Commands:**
  ```bash
  nordvpn set post-quantum enabled   # Turn on quantum-resistant handshake
  nordvpn set post-quantum disabled  # Turn off
  ```

---

### 3. Verifying the Kill-Switch Interlock
* **Check Tunnel Interface:**
  ```bash
  ip link show dev nordlynx
  ```
* **Verify Systemd User Daemon:**
  ```bash
  systemctl --user status fdm-vpn-monitor.service
  ```
* **Test Gatekeeper Manually:**
  ```bash
  ~/.local/bin/fdm-gatekeeper.sh --check-and-kill
  ```