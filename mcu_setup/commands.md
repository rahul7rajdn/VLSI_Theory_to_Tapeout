# Raspberry Pi Networking & System Cheat Sheet

This document serves as a reference for managing network connections, remote access, and system identification on the Raspberry Pi (running Bookworm or newer).

---

## 1. Remote Access & SSH Management
Tools for establishing and securing remote connections to the Pi.

| Command | Description |
| :--- | :--- |
| `ssh username@hostname` | Connects to the Raspberry Pi over the network. |
| `ssh-keygen` | Generates a new SSH key pair (RSA or ED25519) for secure authentication. |
| `ssh-copy-id username@hostname` | Copies your public key to the Pi to enable passwordless login. |

---

## 2. Network Configuration & Diagnostics
Commands to manage the NetworkManager service and troubleshoot IP/DNS issues.

| Command | Description |
| :--- | :--- |
| `sudo nmtui` | Opens the text-based graphical interface for managing Wi-Fi and Ethernet. |
| `nmcli device status` | Shows the current status (connected, disconnected, unmanaged) of all interfaces. |
| `nmcli connection show` | Lists all saved network profiles and indicates which are currently active. |
| `ip -4 a` | Displays all assigned IPv4 addresses (useful for checking for APIPA `169.254` IPs). |
| `ifconfig` | Displays legacy network interface configuration and packet statistics. |

---

## 3. System Configuration & Hardware Info
Tools for modifying system-level settings and identifying the physical hardware.

| Command | Description |
| :--- | :--- |
| `sudo raspi-config` | Opens the official Raspberry Pi configuration menu (Interfaces, Boot, etc.). |
| `cat /proc/cpuinfo \| grep Serial` | Displays the Pi's unique hardware serial number. |

---

## 4. Git Remote Troubleshooting
Specific to the Georgia Tech environment and transitioning from HTTPS to SSH.

| Task | Command |
| :--- | :--- |
| **Check Remote URL** | `git remote -v` |
| **Switch to SSH** | `git remote set-url origin git@github.gatech.edu:username/repo.git` |
| **Force DHCP Sync** | `sudo nmcli connection down "Wired connection 1" && sudo nmcli connection up "Wired connection 1"` |
| **Fix DNS/DHCP Resolution** | `sudo nmcli con mod "Wired connection 1" ipv4.method auto ipv4.dns "130.207.244.244 8.8.8.8" && sudo nmcli con up "Wired connection 1"` |
| **Re-add SSH Key** | `ssh-add ~/.ssh/id_rsa` |

---

> [!TIP]
> **Pro-Tip for GT Users:** If you are getting a `169.254.x.x` IP on Ethernet, ensure your MAC address is registered at [start.gatech.edu](https://start.gatech.edu).

```bash
# Get your MAC address quickly (on the Pi)
cat /sys/class/net/eth0/address
```
