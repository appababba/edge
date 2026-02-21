#!/bin/bash
# Run this on the Raspberry Pi to set up autossh reverse tunnel to Mac

sudo apt-get install -y autossh

echo '[Unit]
Description=AutoSSH reverse tunnel to Mac
After=network-online.target
Wants=network-online.target

[Service]
User=rory
Environment=AUTOSSH_GATETIME=0
ExecStart=/usr/bin/autossh -M 0 -N -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o StrictHostKeyChecking=no -o ExitOnForwardFailure=yes -R 2223:localhost:22 rorycameron@192.168.1.74
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target' | sudo tee /etc/systemd/system/autossh-tunnel.service > /dev/null

sudo systemctl daemon-reload
sudo systemctl enable autossh-tunnel
sudo systemctl restart autossh-tunnel
sleep 3
sudo systemctl status autossh-tunnel --no-pager
