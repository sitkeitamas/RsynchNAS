#!/bin/bash
# Éjszakai S2S VPN ébren tartása sync ablakban (DSM task: 30 percenként 01:00–05:00).
set -uo pipefail
SCRIPT_DIR="/volume1/homes/sitkeitamas/scripts"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/sync_ssh_wait.sh"
LOG="${SCRIPT_DIR}/vpn_keepalive.log"
h=$((10#$(date +%H)))
if [[ "$h" -lt 1 || "$h" -ge 5 ]]; then
    exit 0
fi
echo "[$(date '+%Y-%m-%d %H:%M:%S')] keepalive" >> "$LOG"
vpn_wake_ederics "$LOG"
