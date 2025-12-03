#!/bin/bash
# Скрипт уведомлений Keepalived

TYPE=$1
NAME=$2
STATE=$3

LOG_FILE="/var/log/keepalived-notify.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
HOSTNAME=$(hostname)

echo "${TIMESTAMP}: [${HOSTNAME}] Event: ${TYPE}, Instance: ${NAME}, State: ${STATE}" >> "$LOG_FILE"

case $STATE in
    "MASTER")
        echo "${TIMESTAMP}: [${HOSTNAME}] Transitioned to MASTER state" >> "$LOG_FILE"
        ;;
    "BACKUP")
        echo "${TIMESTAMP}: [${HOSTNAME}] Transitioned to BACKUP state" >> "$LOG_FILE"
        ;;
    "FAULT")
        echo "${TIMESTAMP}: [${HOSTNAME}] Transitioned to FAULT state" >> "$LOG_FILE"
        ;;
    *)
        echo "${TIMESTAMP}: [${HOSTNAME}] Unknown state: ${STATE}" >> "$LOG_FILE"
        ;;
esac

exit 0
