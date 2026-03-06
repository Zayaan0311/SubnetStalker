#!/usr/bin/env bash
# output.sh - Saving scan results to a file

init_output() {
    local file="$1"
    mkdir -p "$(dirname "$file")" 2>/dev/null || true

    {
        printf "=== SubnetStalker scan started: %s ===\n" "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    } >>"$file"
}

# Save a line to the output file
save_result() {
    local file="$1"
    shift
    local line="$*"

    if [[ -z "$file" || -z "$line" ]]; then
        return 0
    fi

    printf "%s %s\n" "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "$line" >>"$file"
}
