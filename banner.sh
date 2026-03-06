#!/usr/bin/env bash
# banner.sh - banner grabbing

banner_grab() {
    local host="$1"
    local port="$2"

    if ! command -v nc >/dev/null 2>&1; then
        echo ""
        return
    fi

    case "$port" in
        80|8080|8000)
            printf "HEAD / HTTP/1.0\r\n\r\n" | timeout "$TIMEOUT_SEC" nc -w "$TIMEOUT_SEC" "$host" "$port" 2>/dev/null | head -n1
            ;;
        21|22|23|25|110|143|587|993|995)
            timeout "$TIMEOUT_SEC" nc -w "$TIMEOUT_SEC" "$host" "$port" 2>/dev/null | head -n1
            ;;
        443)
            echo "HTTPS port, banner may not be plain-text"
            ;;
        3306|5432|1521)
            timeout "$TIMEOUT_SEC" nc -w "$TIMEOUT_SEC" "$host" "$port" 2>/dev/null | head -n1
            ;;
        5900|6379)
            timeout "$TIMEOUT_SEC" nc -w "$TIMEOUT_SEC" "$host" "$port" 2>/dev/null | head -n1
            ;;
        *)
            timeout "$TIMEOUT_SEC" nc -w "$TIMEOUT_SEC" "$host" "$port" 2>/dev/null | head -n1
            ;;
    esac
}

