# Memory Watchdog Service

Сервис для мониторинга оперативной памяти и автоматического перезапуска служб при превышении порогового значения.

## Установка и настройка

### 1. Создание скрипта мониторинга

Создайте файл скрипта (например, `/usr/local/bin/memory_watchdog.sh`):

```bash
sudo nano /usr/local/bin/memory_watchdog.sh
```

Пример содержимого скрипта:

```bash
#!/bin/bash

# Конфигурация
SERVICE_NAME="nginx"              # Замените на ваш сервис
MEMORY_THRESHOLD=85               # Порог использования памяти в %
CHECK_INTERVAL=30                 # Интервал проверки в секундах
LOG_FILE="/var/log/memory_watchdog.log"

# Функция логирования
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Функция получения использования памяти
get_memory_usage() {
    local memory_info=$(free | grep Mem)
    local total_memory=$(echo $memory_info | awk '{print $2}')
    local used_memory=$(echo $memory_info | awk '{print $3}')
    local memory_usage=$((used_memory * 100 / total_memory))
    echo $memory_usage
}

# Функция перезапуска сервиса
restart_service() {
    log_message "Память превысила порог ($MEMORY_THRESHOLD%). Перезапуск сервиса $SERVICE_NAME"
    
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        systemctl restart "$SERVICE_NAME"
        if [ $? -eq 0 ]; then
            log_message "Сервис $SERVICE_NAME успешно перезапущен"
        else
            log_message "Ошибка при перезапуске сервиса $SERVICE_NAME"
        fi
    else
        log_message "Сервис $SERVICE_NAME не активен"
    fi
}

# Основной цикл мониторинга
log_message "Запуск мониторинга памяти. Порог: $MEMORY_THRESHOLD%, Сервис: $SERVICE_NAME"

while true; do
    memory_usage=$(get_memory_usage)
    
    log_message "Использование памяти: $memory_usage%"
    
    if [ "$memory_usage" -ge "$MEMORY_THRESHOLD" ]; then
        log_message "ВНИМАНИЕ: Превышен порог памяти: $memory_usage% >= $MEMORY_THRESHOLD%"
        restart_service
    fi
    
    sleep $CHECK_INTERVAL
done
```

### 2. Настройка прав доступа

```bash
sudo chmod +x /usr/local/bin/memory_watchdog.sh
```

### 3. Создание сервиса systemd

Создайте файл сервиса:

```bash
sudo nano /etc/systemd/system/memory-watchdog.service
```

Добавьте содержимое:

```ini
[Unit]
Description=Memory Watchdog Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/local/bin/memory_watchdog.sh
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

### 4. Активация сервиса

```bash
sudo systemctl daemon-reload
sudo systemctl enable memory-watchdog.service
sudo systemctl start memory-watchdog.service
```

## Управление сервисом

### Проверка статуса
```bash
sudo systemctl status memory-watchdog.service
```

### Запуск сервиса
```bash
sudo systemctl start memory-watchdog.service
```

### Остановка сервиса
```bash
sudo systemctl stop memory-watchdog.service
```

### Перезапуск сервиса
```bash
sudo systemctl restart memory-watchdog.service
```

### Просмотр логов
```bash
sudo journalctl -u memory-watchdog.service -f
```

Или просмотр файла логов:
```bash
tail -f /var/log/memory_watchdog.log
```

## Настройка параметров

Для изменения параметров мониторинга отредактируйте переменные в начале скрипта `/usr/local/bin/memory_watchdog.sh`:

- `SERVICE_NAME` - имя службы для перезапуска
- `MEMORY_THRESHOLD` - порог использования памяти (в %)
- `CHECK_INTERVAL` - интервал проверки (в секундах)
- `LOG_FILE` - путь к файлу логов

## Примеры служб для мониторинга

- `nginx` - веб-сервер
- `mysql` или `mariadb` - база данных
- `apache2` - веб-сервер
- `postgresql` - база данных
- `redis-server` - кэш-сервер

## Примечания

1. Убедитесь, что указанное имя службы существует в системе
2. Скрипт требует права root для перезапуска служб
3. Рекомендуется протестировать сервис перед использованием в production
4. Для некоторых приложений может потребоваться дополнительная настройка перед перезапуском