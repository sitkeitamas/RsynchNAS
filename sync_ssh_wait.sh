#!/bin/bash
# SSH elérhetőség várakozás (VPN felállás / DSM reboot után).
# Használat: source sync_ssh_wait.sh && ssh_wait_reachable "$HOST" "$PORT" "$USER" "$LOG_FILE" log

vpn_wake_ederics() {
    local logfile="${1:-/dev/null}" logfn="${2:-}"
    local targets=(192.168.10.1 192.168.9.19 192.168.9.29)
    for target in "${targets[@]}"; do
        ping -c 2 -W 3 "$target" >/dev/null 2>&1 || true
    done
    if [[ -n "$logfn" ]] && declare -f "$logfn" >/dev/null 2>&1; then
        "$logfn" "VPN wake ping: ${targets[*]}"
    elif [[ "$logfile" != "/dev/null" ]]; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] VPN wake ping: ${targets[*]}" >> "$logfile"
    fi
}

ssh_wait_reachable() {
    local host="$1" port="$2" user="$3" logfile="${4:-/dev/null}" logfn="${5:-}"
    local tries="${SSH_WAIT_TRIES:-10}" delay="${SSH_WAIT_DELAY_SEC:-30}"
    local opts="${SSH_WAIT_OPTS:--o ConnectTimeout=15 -o BatchMode=yes -o ServerAliveInterval=5}"
    local i=0
    vpn_wake_ederics "$logfile" "$logfn"
    while [[ "$i" -lt "$tries" ]]; do
        if ssh $opts -p "$port" "${user}@${host}" true 2>/dev/null; then
            return 0
        fi
        if [[ -n "$logfn" ]] && declare -f "$logfn" >/dev/null 2>&1; then
            "$logfn" "SSH várakozás ($((i + 1))/${tries}) — ${user}@${host}:${port} (VPN?)"
        elif [[ "$logfile" != "/dev/null" ]]; then
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] SSH várakozás ($((i + 1))/${tries}) — ${user}@${host}:${port}" >> "$logfile"
        fi
        sleep "$delay"
        i=$((i + 1))
        if (( i % 3 == 0 )); then
            vpn_wake_ederics "$logfile" "$logfn"
        fi
    done
    return 1
}
