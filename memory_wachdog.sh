#!/bin/bash
#musikhin was here
# Конфигурация
SERVICE_NAME="your-service-name"  # Замените на имя вашего сервиса
MEMORY_THRESHOLD=85              # Порог использования памяти в %
CHECK_INTERVAL=60                # Интервал проверки в секундах
LOG_FILE="/var/log/memory_wachdog.log"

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
    log_message "Память превысила порог. Перезапуск сервиса $SERVICE_NAME"
    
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
log_message "Запуск мониторинга памяти. Порог: $MEMORY_THRESHOLD%"

while true; do
    memory_usage=$(get_memory_usage)
    
    log_message "Использование памяти: $memory_usage%"
    
    if [ "$memory_usage" -ge "$MEMORY_THRESHOLD" ]; then
        log_message "Превышен порог памяти: $memory_usage% >= $MEMORY_THRESHOLD%"
        restart_service
    fi
    
    sleep $CHECK_INTERVAL
done