#! /bin/bash

HOST="192.168.2.4"
PORT=80
FILE="/var/www/html/my_site/index.nginx-debian.html"

# Проверка порта
timeout 2 bash -c "echo > /dev/tcp/$HOST/$PORT" 2>/dev/null || exit 1

# Проверка файла
[[ -f "$FILE" ]] || exit 1

exit 0

