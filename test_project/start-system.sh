#!/bin/bash
# Скрипт для запуска всей отказоустойчивой системы

set -e

echo "🚀 Запуск отказоустойчивой системы..."
echo "======================================"

# 1. Проверяем наличие docker-compose
if ! command -v docker-compose &> /dev/null; then
    echo "❌ docker-compose не установлен"
    exit 1
fi

# 2. Останавливаем систему если она уже запущена
echo "🛑 Остановка существующих контейнеров..."
docker-compose down 2>/dev/null || true

# 3. Создаем необходимые директории
echo "📁 Создание директорий..."
mkdir -p \
  lb1/files \
  lb2/files \
  backend1 \
  backend2 \
  monitoring/grafana-provisioning/datasources \
  monitoring/grafana-provisioning/dashboards \
  monitoring/dashboards

# 4. Запускаем систему
echo "🚀 Запуск контейнеров..."
docker-compose up -d

# 5. Ждем запуска всех сервисов
echo "⏱️ Ожидание запуска сервисов..."
sleep 10

# 6. Проверяем статус контейнеров
echo "📊 Статус контейнеров:"
docker-compose ps

# 7. Проверяем доступность VIP
echo "🔍 Проверка виртуального IP..."
if docker exec lb1 ip addr show eth0 | grep -q "172.20.0.100"; then
    echo "✅ VIP находится на lb1 (MASTER)"
elif docker exec lb2 ip addr show eth0 | grep -q "172.20.0.100"; then
    echo "✅ VIP находится на lb2 (MASTER)"
else
    echo "❌ VIP не найден"
fi

# 8. Проверяем доступность сервисов
echo "🌐 Проверка доступности сервисов..."

check_service() {
    local name=$1
    local url=$2
    if curl -s --max-time 5 "$url" > /dev/null; then
        echo "  ✅ $name доступен"
        return 0
    else
        echo "  ❌ $name недоступен"
        return 1
    fi
}

echo "Проверка балансировщиков:"
check_service "LB1" "http://localhost:80/lb-health"
check_service "LB2" "http://localhost:81/lb-health"

echo "Проверка бэкендов:"
check_service "Backend1" "http://localhost:8081/health"
check_service "Backend2" "http://localhost:8082/health"

echo "Проверка мониторинга:"
check_service "VictoriaMetrics" "http://localhost:8428/health"
check_service "Grafana" "http://localhost:3000/api/health"

# 9. Проверка балансировки
echo "⚖️ Проверка балансировки:"
for i in {1..5}; do
    response=$(curl -s http://localhost/)
    backend=$(echo "$response" | grep -o "Бэкенд [12]" || echo "Не определено")
    echo "  Запрос $i: $backend"
done

echo ""
echo "🎉 Система успешно запущена!"
echo ""
echo "📋 Доступные сервисы:"
echo "   Балансировщики:"
echo "   - LB1: http://localhost:80"
echo "   - LB2: http://localhost:81"
echo "   - VIP: http://172.20.0.100 (внутри сети Docker)"
echo ""
echo "   Бэкенды:"
echo "   - Backend1: http://localhost:8081"
echo "   - Backend2: http://localhost:8082"
echo ""
echo "   Мониторинг:"
echo "   - Grafana: http://localhost:3000 (admin/admin)"
echo "   - VictoriaMetrics: http://localhost:8428"
echo ""
echo "   Ansible:"
echo "   - Вход: docker exec -it ansible /bin/bash"
echo ""
echo "🔧 Команды для управления:"
echo "   Проверка балансировки: curl http://localhost/"
echo "   Проверка здоровья: curl http://localhost/lb-health"
echo "   Остановка системы: docker-compose down"
echo "   Перезапуск системы: docker-compose restart"
echo ""
echo "✅ Запуск завершен!"