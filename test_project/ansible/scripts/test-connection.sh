#!/bin/bash
# Тестирование подключения ко всем хостам

echo "🔍 Тестирование подключения Ansible"

cd /home/ansible/ansible

echo "1. Проверка инвентаря..."
ansible-inventory --list

echo ""
echo "2. Ping всех хостов..."
if ansible all_hosts -m ping; then
    echo "✅ Все хосты доступны"
else
    echo "❌ Есть проблемы с подключением"
    exit 1
fi

echo ""
echo "3. Проверка системной информации..."
ansible all_hosts -m setup -a "gather_subset=min" | grep -E "(ansible_distribution|ansible_memtotal_mb|ansible_processor_vcpus)"

echo ""
echo "🎯 Тестирование завершено успешно!"