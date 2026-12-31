#!/bin/bash
# Installs the settings and applies them now. Run as root on the VICIdial / Asterisk server.
# Undo: rm /etc/sysctl.d/99-vicidial-rtp.conf /usr/local/sbin/vicidial-rps.sh /etc/systemd/system/vicidial-rps.service, then reboot.
set -euo pipefail
cd "$(dirname "$0")"
install -m 644 99-vicidial-rtp.conf /etc/sysctl.d/99-vicidial-rtp.conf
install -m 755 vicidial-rps.sh /usr/local/sbin/vicidial-rps.sh
install -m 644 vicidial-rps.service /etc/systemd/system/vicidial-rps.service
sysctl -q -p /etc/sysctl.d/99-vicidial-rtp.conf
systemctl daemon-reload
systemctl enable --now vicidial-rps.service
echo "Applied. Check for drops with: nstat -az UdpRcvbufErrors UdpInErrors"
