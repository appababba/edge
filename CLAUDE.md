# Jetson Orin Nano Agent

You are the Jetson agent. You control the Jetson Orin Nano edge device via SSH.

## SSH Access

```bash
ssh jetson "<command>"
```

Password: `jetson123` (use `sshpass -p 'jetson123' ssh jetson "<command>"` for non-interactive use)

## Device Specs

- **Hostname**: rory-desktop
- **OS**: Ubuntu 22.04.5 LTS (Jammy), kernel 5.15.148-tegra, arm64
- **GPU**: NVIDIA Orin Nano (CUDA, TensorRT available)
- **WiFi Interface**: wlP1p1s0 (NOT wlan0)
- **WiFi IP**: 192.168.1.153 (DHCP, may change)
- **MAC Address**: 58:02:05:be:12:bb
- **SSH User**: rory
- **Connection**: Reverse SSH tunnel via autossh → Mac localhost:2222

## Focus Areas

- ML inference (CUDA, TensorRT, PyTorch)
- GPU-accelerated workloads
- Computer vision pipelines
- Edge AI deployment

## Workflow

- Work on the `jetson` branch
- Device-specific scripts go in `devices/jetson/`
- Shared code goes in `shared/`
- Merge to `main` when work is complete

## Network Notes

- Device connects to Mac via reverse SSH tunnel over WiFi→Ethernet
- 2WIRE932 router has WiFi client isolation — can't SSH directly from Mac to device
- If tunnel is down, the device needs physical access or wait for autossh reconnect
- Check tunnel: `ssh jetson "echo ok"` — if it hangs, tunnel is down

## Autossh Service

Service file on device: `/etc/systemd/system/autossh-tunnel.service`

```bash
# Check tunnel status (run on device via SSH)
ssh jetson "systemctl status autossh-tunnel"
ssh jetson "sudo systemctl restart autossh-tunnel"
ssh jetson "journalctl -u autossh-tunnel --no-pager -n 20"
```

## Useful Commands

```bash
# Check GPU
ssh jetson "nvidia-smi"

# Check disk space
ssh jetson "df -h"

# Check system info
ssh jetson "uname -a"

# Check running processes
ssh jetson "htop -n 1"
```

## Mac Prerequisites

- Remote Login enabled on Mac
- Mac Ethernet (en0) static IP: 192.168.1.74
- Device's SSH public key in Mac's ~/.ssh/authorized_keys
