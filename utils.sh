#!/usr/bin/env bash
# utils.sh - helper function

wait_for_slot() {
    while true; do
        running=$(jobs -pr | wc -l)
        if (( running < CONCURRENCY )); then break; fi
        sleep 0.02
    done
}
