#!/usr/bin/env bash
# udp_scan.sh - UDP scanning

try_udp_connect() {
    local host="$1"
    local port="$2"

    if command -v nc >/dev/null 2>&1; then
        timeout "$TIMEOUT_SEC" nc -u -z -w "$TIMEOUT_SEC" "$host" "$port" 2>/dev/null
        return $?
    else
        return 2
    fi
}


scan_udp_host() {
    local host="$1"

    for port in "${PORT_ARR[@]}"; do
        wait_for_slot
        {
            if try_udp_connect "$host" "$port"; then
                local out="$host:$port/udp open"
                echo "$out"
                save_result "$OUTPUT_FILE" "$out"
            else
                local out="$host:$port/udp closed"
                echo "$out"
                save_result "$OUTPUT_FILE" "$out"
            fi
        } &
    done

    wait
}
