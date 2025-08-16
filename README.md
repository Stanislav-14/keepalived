# Домашнее задание к занятию "`Disaster recovery и Keepalived`" - `Кутейкин Станислав`

**ЗДРАВСТВУЙТЕ!**

---

### Задание 1

*Немного не дочитал до конца задание какие именно сведения для ответа на задания нужно представить. Поэтому просто опишу, надеюсь все правильно сделал, ну вроде работает. Хотя пришлось повозиться, жаль не было никаких занятий по cisco packet tracer.*
*Итак настройка интерфейса любого*
enable
configure
interface
ip address

*Включение HSRP*
interface
standby 1 ip
standby 1 priority
standby 1 preempt

*Привел только началы команд, дальше согласно заданиям данные. Плюс сам файл с циско лежит тут*

---

---

### Задание 2

*Сделал все по заданию, скриншоты и скрипт ниже*

```bash
#! /bin/bash

HOST="192.168.2.4"
PORT=80
FILE="/var/www/html/my_site/index.nginx-debian.html"

# Проверка порта
timeout 2 bash -c "echo > /dev/tcp/$HOST/$PORT" 2>/dev/null || exit 1

# Проверка файла
[[ -f "$FILE" ]] || exit 1

exit 0
```

![img2](img/img2.1.png)

![img2.1](img/img2.png)

---

---

### Задание 3

*С этим заданием было поинтереснее и документацию почитал и ИИ послушал. Скриншоты надеюсь будут читаем, делал сразу общими с двух экранов 3-х ВМ*

![img3.1](img/img3.1.png)
![img3.2](img/img3.2.png)
![img3.3](img/img3.3.png)

```bash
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
```

```json
#vrrp_script chk_web {
#    script "/etc/keepalived/check_web.sh"
#    interval 3      # каждые 3 секунд 
#}

vrrp_track_file vrrp_load_file {
    file "/var/run/keepalived/vrrp_load.weight"
    init_file 0
}

vrrp_instance VI_1 {
        state MASTER
        interface enp0s3
        virtual_router_id 15
        priority 100
        advert_int 1

        virtual_ipaddress {
              192.168.2.15/24
        }

 #       track_script {
  #            chk_web
   #     }
        track_file {
              vrrp_load_file
        }
}
```

*Это скрипт с первой ВМ на которой была отработка второго задания, лишнее закомментировал, Остальные ВМ одинаковые. State MASTER не влияет ни на что, все равно сервис сам определяет ВМ с наименьшей нагрузкой*

---

**Надеюсь все правильно. СПАСИБО ЗА ПРОВЕРКУ!**
