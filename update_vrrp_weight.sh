#! /bin/bash 

TRACK_FILE="/var/run/keepalived/vrrp_load.weight"
MAX_OFFSET=90

# При необходимости создаем файл
install -d -m 0755 "$(dirname "$TRACK_FILE")"
touch "$TRACK_FILE"
chmod 0644 "$TRACK_FILE"

# Средняя загрузка за минуту
load_1m=$(awk '{print $1}' /proc/loadavg)

# Кол-во ядер
if command -v nproc >/dev/null 2>&1; then
  cores=$(nproc)
else
  cores=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1)
fi
if [[ -z "${cores}" || "${cores}" -lt 1 ]]; then cores=1; fi

# Средняя нагрузка на одно ядро
ratio=$(awk -v l="${load_1m}" -v c="${cores}" 'BEGIN{ printf("%.4f", (c>0? l/c : l)) }')

# Записываем в переменную значения при нагрузке
raw=$(awk -v r="${ratio}" -v m="${MAX_OFFSET}" 'BEGIN{ v=int(r*m); if(v<0)v=0; if(v>m)v=m; print v }')
offset=$(( MAX_OFFSET - raw ))

# Грубая защита при очень большой нагрузке ( >1.5 )
if awk "BEGIN{exit !(${ratio}>=1.5)}"; then
  offset=0
fi

# Записываем получившееся значени в файл
echo "${offset}" > "${TRACK_FILE}"
