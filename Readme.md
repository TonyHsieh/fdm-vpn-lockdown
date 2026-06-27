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