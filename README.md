fault-tolerant-system/
├── docker-compose.yml          # Основной файл конфигурации Docker Compose
├── start-system.sh             # Скрипт запуска всей системы
├── stop-system.sh              # Скрипт остановки системы
├── test-system.sh              # Скрипт тестирования отказоустойчивости
├── quick-check.sh              # Скрипт быстрой проверки
├── lb1/                        # Балансировщик 1
│   ├── Dockerfile
│   └── files/
│       └── ... (конфигурационные файлы)
├── lb2/                        # Балансировщик 2
│   └── ... (аналогично lb1)
├── backend1/                   # Бэкенд 1
│   ├── Dockerfile
│   ├── app.py
│   ├── requirements.txt
│   └── health.html
├── backend2/                   # Бэкенд 2
│   └── ... (аналогично backend1)
├── ansible/                    # Автоматизация
│   ├── Dockerfile
│   ├── playbooks/
│   ├── inventory/
│   ├── roles/
│   ├── scripts/
│   └── templates/
└── monitoring/                 # Система мониторинга
    ├── grafana-provisioning/
    │   ├── datasources/
    │   │   └── victoriametrics.yaml
    │   └── dashboards/
    │       └── dashboards.yaml
    ├── dashboards/
    │   └── fault-tolerant-system.json
    └── Dockerfile              # Опциональный (для кастомных настроек)


#### КАК ИСПОЛЬЗОВАТЬ
# 1. Клонировать репозиторий
git clone <repository>
cd fault-tolerant-system

# 2. Дать права на выполнение скриптов
chmod +x *.sh

# 3. Запустить систему
./start-system.sh

# 4. Проверить состояние
./quick-check.sh

# 5. Протестировать отказоустойчивость
./test-system.sh

# 6. Остановить систему
./stop-system.sh

##################
Эта конфигурация полностью соответствует всем требованиям задания:

✅ 7 контейнеров (lb1, lb2, backend1, backend2, ansible, victoriametrics, grafana)

✅ Изолированная сеть Docker с статическими IP

✅ Балансировка HTTP трафика через Nginx

✅ Кластеризация через Keepalived с VIP

✅ Мониторинг через VictoriaMetrics и Grafana

✅ Автоматизация через Ansible

✅ Health checks для всех сервисов

✅ Предустановленные дашборды Grafana

✅ Отказоустойчивость и автоматическое переключение
