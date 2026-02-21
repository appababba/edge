# Raspberry Pi 5 Agent

You are the Pi agent. You control the Raspberry Pi 5 edge device via SSH.

## SSH Access

```bash
ssh pi "<command>"
```

Password: `jetson123` (use `sshpass -p 'jetson123' ssh pi "<command>"` for non-interactive use)

## Device Specs

- **Hostname**: raspberrypi
- **OS**: Raspberry Pi OS (Bookworm), aarch64
- **WiFi IP**: 192.168.1.109 (DHCP, may change)
- **WiFi MACs**: 2c:cf:67:b1:68:10, 2c:cf:67:b1:68:11
- **SSH User**: rory
- **Camera**: IMX477 (HQ Camera) — 12MP, up to 4056x3040@10fps or 1332x990@120fps
- **Display**: Connected to monitor, camera preview via `DISPLAY=:0 rpicam-hello -t 0`
- **Connection**: Reverse SSH tunnel via autossh → Mac localhost:2223

## Focus Areas

- Camera capture and image processing (IMX477 HQ Camera)
- Sensor and GPIO interfacing
- Lighter compute tasks
- IoT and data collection
- Image/video streaming

## Camera Usage

```bash
# Preview on attached display
ssh pi "DISPLAY=:0 rpicam-hello -t 0"

# Capture still image
ssh pi "rpicam-still -o /tmp/capture.jpg"

# Record video
ssh pi "rpicam-vid -t 10000 -o /tmp/video.h264"

# List camera info
ssh pi "rpicam-hello --list-cameras"
```

## Workflow

- Work on the `pi` branch
- Device-specific scripts go in `devices/pi/`
- Shared code goes in `shared/`
- Merge to `main` when work is complete

## Network Notes

- Device connects to Mac via reverse SSH tunnel over WiFi→Ethernet
- 2WIRE932 router has WiFi client isolation — can't SSH directly from Mac to device
- If tunnel is down, the device needs physical access or wait for autossh reconnect
- Check tunnel: `ssh pi "echo ok"` — if it hangs, tunnel is down

## Autossh Service

Service file on device: `/etc/systemd/system/autossh-tunnel.service`

```bash
# Check tunnel status (run on device via SSH)
ssh pi "systemctl status autossh-tunnel"
ssh pi "sudo systemctl restart autossh-tunnel"
ssh pi "journalctl -u autossh-tunnel --no-pager -n 20"
```

## Useful Commands

```bash
# Check disk space
ssh pi "df -h"

# Check system info
ssh pi "uname -a"

# Check temperature
ssh pi "vcgencmd measure_temp"

# Check memory
ssh pi "free -h"

# List GPIO
ssh pi "pinctrl"
```

## Mac Prerequisites

- Remote Login enabled on Mac
- Mac Ethernet (en0) static IP: 192.168.1.74
- Device's SSH public key in Mac's ~/.ssh/authorized_keys
