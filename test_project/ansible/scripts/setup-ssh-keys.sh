#!/bin/bash
# Настройка SSH ключей для доступа Ansible ко всем хостам

set -e

echo "🔑 Настройка SSH ключей для Ansible"

# Создаем SSH ключ если его нет
if [ ! -f /home/ansible/.ssh/id_rsa ]; then
    echo "Создаем новый SSH ключ..."
    ssh-keygen -t rsa -b 4096 -f /home/ansible/.ssh/id_rsa -N "" -q
    chmod 600 /home/ansible/.ssh/id_rsa
    chmod 644 /home/ansible/.ssh/id_rsa.pub
fi

echo "📋 Список хостов из инвентаря:"
HOSTS=$(grep 'ansible_host=' /home/ansible/ansible/inventory/hosts.ini | cut -d'=' -f2 | sort -u)
echo "$HOSTS"

echo ""
echo "📡 Копирование SSH ключей на хосты..."

for host in $HOSTS; do
    echo "Обрабатываем $host..."
    
    # Ждем пока хост станет доступен
    for i in {1..30}; do
        if timeout 2 bash -c "cat < /dev/null > /dev/tcp/$host/22" 2>/dev/null; then
            echo "  ✅ SSH порт открыт"
            break
        fi
        if [ $i -eq 30 ]; then
            echo "  ⚠️  Пропускаем $host (недоступен)"
            continue 2
        fi
        sleep 2
    done
    
    # Копируем ключ
    sshpass -p 'root' ssh-copy-id -o StrictHostKeyChecking=no -i /home/ansible/.ssh/id_rsa.pub root@$host 2>/dev/null && \
        echo "  ✅ Ключ скопирован" || \
        echo "  ⚠️  Не удалось скопировать ключ"
done

echo ""
echo "✅ Настройка SSH завершена!"