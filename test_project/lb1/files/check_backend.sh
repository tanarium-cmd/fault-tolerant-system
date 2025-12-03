#!/bin/bash
# Скрипт проверки доступности бэкендов

LOG_FILE="/var/log/keepalived-check.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

BACKEND1="${BACKEND1:-172.20.0.20:8080}"
BACKEND2="${BACKEND2:-172.20.0.21:8080}"

check_backend() {
    local backend=$1
    local name=$2
    
    if curl -s --max-time 3 "http://${backend}/health" > /dev/null 2>&1; then
        echo "${TIMESTAMP}: Backend ${name} is HEALTHY" >> "$LOG_FILE"
        return 0
    else
        echo "${TIMESTAMP}: Backend ${name} is UNHEALTHY" >> "$LOG_FILE"
        return 1
    fi
}

echo "${TIMESTAMP}: Starting health check..." >> "$LOG_FILE"

HEALTHY_COUNT=0

if check_backend "$BACKEND1" "backend1"; then
    HEALTHY_COUNT=$((HEALTHY_COUNT + 1))
fi

if check_backend "$BACKEND2" "backend2"; then
    HEALTHY_COUNT=$((HEALTHY_COUNT + 1))
fi

if [ "$HEALTHY_COUNT" -ge 1 ]; then
    echo "${TIMESTAMP}: Health check PASSED (${HEALTHY_COUNT}/2 healthy)" >> "$LOG_FILE"
    exit 0
else
    echo "${TIMESTAMP}: Health check FAILED (0/2 healthy)" >> "$LOG_FILE"
    exit 1
fi
