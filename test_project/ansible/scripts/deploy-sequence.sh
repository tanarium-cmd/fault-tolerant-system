#!/bin/bash
# Скрипт последовательного развертывания согласно заданию

set -e

echo "🚀 Запуск развертывания системы согласно заданию"
echo "================================================"

cd /home/ansible/ansible

# 1. Настройка SSH
echo ""
echo "1. 🔑 Настройка SSH подключения..."
./scripts/setup-ssh-keys.sh

# 2. Установка бэкендов
echo ""
echo "2. 🖥️  Установка бэкендов (playbook_backend.yml)..."
ansible-playbook playbooks/playbook_backend.yml -v
echo "✅ Бэкенды установлены"

# 3. Установка балансировщиков
echo ""
echo "3. ⚖️  Установка балансировщиков (playbook_lb.yml)..."
ansible-playbook playbooks/playbook_lb.yml -v
echo "✅ Балансировщики установлены"

# 4. Настройка кластеризации
echo ""
echo "4. 🏗️  Настройка кластеризации (playbook_cluster.yml)..."
ansible-playbook playbooks/playbook_cluster.yml -v
echo "✅ Кластеризация настроена"

# 5. Установка мониторинга
echo ""
echo "5. 📊 Установка мониторинга (playbook_monitoring.yml)..."
ansible-playbook playbooks/playbook_monitoring.yml -v
echo "✅ Мониторинг установлен"

# 6. Финальная проверка
echo ""
echo "6. ✅ Финальная проверка системы..."
./scripts/check-system.sh

echo ""
echo "🎉 Развертывание успешно завершено!"
echo "Срок выполнения всех задач: $(date)"