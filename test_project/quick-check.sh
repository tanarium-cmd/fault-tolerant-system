#!/bin/bash
# Быстрая проверка состояния системы

echo "🔍 Быстрая проверка системы..."

echo "1. Проверка контейнеров:"
docker-compose ps

echo ""
echo "2. Проверка сети:"
docker network inspect fault-tolerant-system_app-network | grep -A5 "Containers"

echo ""
echo "3. Проверка VIP:"
echo "   lb1:" $(docker exec lb1 ip addr show eth0 2>/dev/null | grep "172.20.0.100" || echo "нет VIP")
echo "   lb2:" $(docker exec lb2 ip addr show eth0 2>/dev/null | grep "172.20.0.100" || echo "нет VIP")

echo ""
echo "4. Быстрая проверка доступности:"
services=(
    "Балансировщик:http://localhost/lb-health"
    "Backend1:http://localhost:8081/health"
    "Backend2:http://localhost:8082/health"
    "Grafana:http://localhost:3000/api/health"
    "VictoriaMetrics:http://localhost:8428/health"
)

for service in "${services[@]}"; do
    name="${service%:*}"
    url="${service#*:}"
    if curl -s --max-time 3 "$url" > /dev/null; then
        echo "   ✅ $name доступен"
    else
        echo "   ❌ $name недоступен"
    fi
done

echo ""
echo "5. Проверка балансировки (3 запроса):"
for i in {1..3}; do
    response=$(curl -s http://localhost/ 2>/dev/null | grep -o "Бэкенд [12]" || echo "Ошибка")
    echo "   Запрос $i: $response"
done

echo ""
echo "✅ Проверка завершена!"