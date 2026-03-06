#!/usr/bin/env bash
# tcp_scan.sh - TCP connect scanning

try_tcp_connect() {
    local host="$1"
    local port="$2"
    timeout "$TIMEOUT_SEC" bash -c "exec 3<>/dev/tcp/${host}/${port}" >/dev/null 2>&1
    return $?
}

scan_tcp_host() {
    local host="$1"

    for port in "${PORT_ARR[@]}"; do
        wait_for_slot
        {
            if try_tcp_connect "$host" "$port"; then
                if (( banner_grabbing )); then
                    banner=$(banner_grab "$host" "$port")
                    local out="$host:$port/tcp open - ${banner}"
                    echo "$out"
                    save_result "$OUTPUT_FILE" "$out"
                else
                    local out="$host:$port/tcp open"
                    echo "$out"
                    save_result "$OUTPUT_FILE" "$out"
                fi
            else
                if (( VERBOSE )); then
                    local out="$host:$port/tcp closed"
                    echo "$out" >&2
                    save_result "$OUTPUT_FILE" "$out"
                fi
            fi
        } &
    done

    wait
}
