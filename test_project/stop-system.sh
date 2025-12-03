#!/bin/bash
# Скрипт для остановки системы

echo "🛑 Остановка отказоустойчивой системы..."

# Останавливаем контейнеры
docker-compose down

# Удаляем тома (опционально, закомментируйте если нужно сохранить данные)
# docker volume rm fault-tolerant-system_grafana-data
# docker volume rm fault-tolerant-system_victoriametrics-data
# docker volume rm fault-tolerant-system_lb1-logs
# docker volume rm fault-tolerant-system_lb2-logs

echo "✅ Система остановлена"