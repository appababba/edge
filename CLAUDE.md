# Edge Devices

## Quick Reference — SSH from Mac

SSH config aliases in `~/.ssh/config`:

| Device | Command | Port | User |
|--------|---------|------|------|
| Jetson Orin Nano | `ssh jetson` | 2222 | rory |
| Raspberry Pi 5   | `ssh pi` | 2223 | rory |

Password for both: `jetson123`

Both devices run `autossh-tunnel.service` that auto-connects on boot. Just power them on and wait ~30-60 seconds.

## Device Information

### Jetson Orin Nano
- **Hostname**: rory-desktop
- **OS**: Ubuntu 22.04.5 LTS (Jammy), kernel 5.15.148-tegra, arm64
- **WiFi Interface**: wlP1p1s0 (NOT wlan0)
- **WiFi IP**: 192.168.1.153 (DHCP, may change)
- **MAC Address**: 58:02:05:be:12:bb
- **SSH User**: rory
- **Autossh**: Reverse tunnel → Mac localhost:2222

### Raspberry Pi 5
- **Hostname**: raspberrypi
- **OS**: Raspberry Pi OS (Bookworm), aarch64
- **WiFi IP**: 192.168.1.109 (DHCP, may change)
- **WiFi MACs**: 2c:cf:67:b1:68:10, 2c:cf:67:b1:68:11
- **SSH User**: rory
- **Camera**: IMX477 (HQ Camera) — 12MP, up to 4056x3040@10fps or 1332x990@120fps
- **Autossh**: Reverse tunnel → Mac localhost:2223
- **Display**: Connected to monitor, camera preview via `DISPLAY=:0 rpicam-hello -t 0`

### Mac (Mac mini)
- **Ethernet IP (en0)**: 192.168.1.74 (static) — **devices connect to this**
- **WiFi IP (en1)**: 192.168.1.151
- **WiFi Network**: 2WIRE932
- **Gateway**: 192.168.1.254
- **Ethernet MAC (en0)**: 18:4a:53:14:d9:ec
- **SSH**: Remote Login enabled, port 22

## How It Works

Both devices connect to the Mac via reverse SSH tunnels over WiFi→Ethernet:

```
Jetson (WiFi) ──autossh──→ Mac en0 (Ethernet :74) ←──autossh── Pi (WiFi)
                  ↓                                       ↓
           localhost:2222                          localhost:2223
```

Direct Mac→device SSH doesn't work because the 2WIRE932 router has WiFi client isolation. Wired↔WiFi works, so devices initiate the connection to the Mac's Ethernet interface.

## Autossh Service (on both devices)

Service file: `/etc/systemd/system/autossh-tunnel.service`
- Uses SSH key auth (`~/.ssh/id_ed25519` → Mac's `~/.ssh/authorized_keys`)
- ServerAliveInterval=30, auto-restarts on disconnect
- Enabled at boot

```bash
sudo systemctl status autossh-tunnel     # check status
sudo systemctl restart autossh-tunnel    # restart
sudo systemctl stop autossh-tunnel       # stop
journalctl -u autossh-tunnel -f          # view logs
```

## Prerequisites (Mac)

These are already configured but must remain in place:
1. **Remote Login**: enabled (System Settings > General > Sharing > Remote Login)
2. **Ethernet**: static IP 192.168.1.74 on en0 (`sudo networksetup -setmanual "Ethernet" 192.168.1.74 255.255.255.0 192.168.1.254`)
3. **Authorized keys**: `~/.ssh/authorized_keys` contains public keys from both devices

## Important Notes
- Jetson uses `wlP1p1s0` not `wlan0` for WiFi
- Device IPs change via DHCP — find by MAC if needed (Jetson: `58:02:05:be:12:bb`)
- 2WIRE932 router has WiFi client isolation — WiFi↔WiFi blocked, Wired↔WiFi works
- Do NOT add host routes for device IPs on en0 — creates bogus permanent ARP entries
- If tunnels aren't connecting, check Mac's Remote Login is on and en0 has IP .74

## Resolved Issues

### Tailscale Network Extension (fixed)
The Tailscale network extension was blocking all local subnet traffic. Fixed by disabling it:
- GUI: System Settings > General > Login Items & Extensions > Network Extensions > Disable Tailscale
- Terminal: `sudo systemextensionsctl uninstall W5364U7YZB io.tailscale.ipn.macsys.network-extension`
- Verify: `systemextensionsctl list` should show no Tailscale extension
