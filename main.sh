#!/usr/bin/env bash
set -uo pipefail
IFS=$'\n\t'

source ./parse_ports.sh
source ./output.sh
source ./ping_scan.sh
source ./tcp_scan.sh
source ./udp_scan.sh
source ./banner.sh
source ./utils.sh

# Default Values
PORTS="1-1024"
TIMEOUT_SEC=3
CONCURRENCY=100
VERBOSE=0
PING_SCAN=0
TCP_SCAN=1
UDP_SCAN=0
banner_grabbing=0
OUTPUT_FILE=""
TARGETS=()

usage() {
    cat <<EOF
Usage: $0 -h <host> [-p ports] [-sn] [-sU] [-sV] [-v] [-o output_file]
  -h <host>     Target host (IP or hostname). Can be used multiple times.
  -p <ports>    Ports (e.g., 22,80,443 or 1-1000)
  -sn           Ping scan only
  -sU           UDP scan
  -sV           Banner grabbing (tcp)
  -v            Verbose
  -o <file>     Save results (append) to file
EOF
    exit 1
}

if (( $# == 0 )); then usage; fi

while (( "$#" )); do
    case "$1" in
        -h) shift; TARGETS+=("$1"); shift ;;
        -p) shift; PORTS="$1"; shift ;;
        -sn) PING_SCAN=1; TCP_SCAN=0; shift ;;
        -sU) UDP_SCAN=1; TCP_SCAN=0; shift ;;
        -sV) banner_grabbing=1; shift ;;
        -v) VERBOSE=1; shift ;;
        -o) shift; OUTPUT_FILE="$1"; shift ;;
        *) echo "Unknown option: $1"; usage ;;
    esac
done

# initialize output if requested
if [[ -n "$OUTPUT_FILE" ]]; then
    init_output "$OUTPUT_FILE"
fi

parse_ports "$PORTS"

# Run scans
for host in "${TARGETS[@]}"; do
    echo "=== Target: $host ==="
    save_result "$OUTPUT_FILE" "=== Target: $host ==="

    if (( PING_SCAN )); then
        if is_host_alive "$host"; then
            echo "Host $host is up"
            save_result "$OUTPUT_FILE" "Host $host is up"
        else
            echo "Host $host is down"
            save_result "$OUTPUT_FILE" "Host $host is down"
        fi
        continue
    fi

    if (( TCP_SCAN )); then
        echo "[*] TCP Scan on $host"
        save_result "$OUTPUT_FILE" "[*] TCP Scan on $host"
        scan_tcp_host "$host"
    fi

    if (( UDP_SCAN )); then
        echo "[*] UDP Scan on $host"
        save_result "$OUTPUT_FILE" "[*] UDP Scan on $host"
        scan_udp_host "$host"
    fi
done

# if -o -> final message
if [[ -n "$OUTPUT_FILE" ]]; then
    echo "Results appended to: $OUTPUT_FILE"
fi
