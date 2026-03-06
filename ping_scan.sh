#!/usr/bin/env bash
# ping_scan.sh - host discovery using ICMP

is_host_alive() {
    local host="$1"
    if ping -c 1 -W 1 "$host" >/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}
