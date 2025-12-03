#!/bin/bash
# Скрипт запуска контейнера

echo "Starting Load Balancer (Node ID: ${NODE_ID}, Priority: ${NODE_PRIORITY})"

# Проверяем конфигурацию Nginx
nginx -t

# Запускаем Keepalived в фоновом режиме
echo "Starting Keepalived..."
keepalived -n -l -D -f /etc/keepalived/keepalived.conf &

# Ждем запуска Keepalived
sleep 2

# Запускаем Nginx
exec "$@"
