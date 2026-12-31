#!/bin/bash
# Spread the network card's receive work across all CPUs (RPS). Best effort: always exits 0.
# RPS lives in /sys and is lost at reboot, so vicidial-rps.service runs this at every boot.
set -u
NIC="$(ip -o route show default 2>/dev/null | awk '{print $5; exit}')"
[ -n "$NIC" ] || exit 0
MASK="$(python3 -c 'import os;print("%x"%((1<<os.cpu_count())-1))' 2>/dev/null || echo ff)"
for q in /sys/class/net/"$NIC"/queues/rx-*/rps_cpus; do echo "$MASK" > "$q" 2>/dev/null || true; done
echo $((16*1024)) > /proc/sys/net/core/rps_sock_flow_entries 2>/dev/null || true
for q in /sys/class/net/"$NIC"/queues/rx-*/rps_flow_cnt; do echo 4096 > "$q" 2>/dev/null || true; done
exit 0
