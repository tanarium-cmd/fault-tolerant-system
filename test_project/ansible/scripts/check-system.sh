#!/bin/bash
# Проверка состояния системы после развертывания

echo "📊 Проверка состояния системы"

# Проверка балансировщиков
echo ""
echo "1. Проверка балансировщиков:"
for lb in lb1 lb2; do
    echo "  $lb:"
    if curl -s http://172.20.0.$(($(echo $lb | sed 's/lb//') + 9)):80/lb-health 2>/dev/null | grep -q healthy; then
        echo "    ✅ Health check: OK"
    else
        echo "    ❌ Health check: FAILED"
    fi
done

# Проверка бэкендов
echo ""
echo "2. Проверка бэкендов:"
for be in backend1 backend2; do
    echo "  $be:"
    if curl -s http://172.20.0.$(($(echo $be | sed 's/backend//') + 19)):8080/health 2>/dev/null | grep -q OK; then
        echo "    ✅ Health check: OK"
    else
        echo "    ❌ Health check: FAILED"
    fi
done

# Проверка мониторинга
echo ""
echo "3. Проверка мониторинга:"
echo "  VictoriaMetrics:"
if curl -s http://172.20.0.40:8428/health 2>/dev/null | grep -q OK; then
    echo "    ✅ Health check: OK"
else
    echo "    ❌ Health check: FAILED"
fi

echo "  Grafana:"
if curl -s http://172.20.0.41:3000/api/health 2>/dev/null | grep -q ok; then
    echo "    ✅ Health check: OK"
else
    echo "    ❌ Health check: FAILED"
fi

# Проверка балансировки
echo ""
echo "4. Проверка балансировки через VIP:"
for i in {1..5}; do
    response=$(curl -s http://172.20.0.100/ 2>/dev/null | grep -o "Бэкенд [12]")
    echo "  Запрос $i: $response"
done

echo ""
echo "🎉 Проверка системы завершена!"