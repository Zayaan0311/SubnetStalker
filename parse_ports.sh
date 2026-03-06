#!/usr/bin/env bash
# parse_ports.sh - expand ports like 22,80,100-200

parse_ports() {
    local input="$1"
    local -a out=()
    IFS=',' read -ra parts <<<"$input"
    for p in "${parts[@]}"; do
        if [[ "$p" =~ ^([0-9]+)-([0-9]+)$ ]]; then
            start=${BASH_REMATCH[1]}
            end=${BASH_REMATCH[2]}
            for ((i=start; i<=end; i++)); do
                out+=("$i")
            done
        else
            out+=("$p")
        fi
    done
    IFS=$'\n' sorted=($(printf "%s\n" "${out[@]}" | sort -n -u))
    PORT_ARR=("${sorted[@]}")
}
