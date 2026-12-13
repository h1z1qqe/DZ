# Лабораторная работа №26

## Управление системными службами Linux (systemd)

**Дисциплина:** Внедрение и поддержка компьютерных систем
**Выполнил:** Емельянов Павел Александрович, группа 28ИПО8481
**Дата:** 13.12.2026

---

## Цель работы

Изучить систему инициализации systemd, управление службами (units): запуск, остановку, перезапуск, автозагрузку, просмотр состояния и таймеров.

## Оборудование и ПО

| | |
|---|---|
| Среда | WSL 2, Ubuntu 24.04 LTS (systemd включён) |
| Ядро | 6.18.58.1-microsoft-standard-WSL2 |
| Инструменты | `systemctl`, `journalctl`, unit-файлы `/usr/lib/systemd/system` |

---

## 1. systemd и unit-файлы

**systemd** — система инициализации и менеджер служб Linux. Она запускается как PID 1 и управляет **юнитами** (units):

| Тип unit | Назначение |
|---|---|
| `.service` | служба (демон) |
| `.socket` | сокет активации |
| `.timer` | таймер (аналог cron) |
| `.mount` | точка монтирования |
| `.target` | группа юнитов (аналог уровня запуска) |

Основные команды:

```bash
systemctl start|stop|restart|reload <service>
systemctl enable|disable <service>
systemctl status <service>
systemctl list-units --type=service
systemctl list-unit-files --state=enabled
```

![Состояние systemd, запущенные службы, статус cron и таймеры](img/linux_services.png)

## 2. Состояние системы и запущенные службы

`systemctl is-system-running` вернул **running** — система загружена полностью, аварийных юнитов нет.

| Служба | Состояние | Назначение |
|---|---|---|
| `cron.service` | active (running) | планировщик заданий |
| `dbus.service` | active (running) | системная шина D-Bus |
| `getty@tty1.service` | active (running) | консоль входа |
| `rsyslog.service` | active (running) | системный журнал |
| `snapd.service` | active (running) | менеджер пакетов Snap |
| `systemd-journald.service` | active (running) | журнал systemd |

## 3. Подробный статус службы

```bash
systemctl status cron
```

| Поле | Значение |
|---|---|
| Loaded | `loaded (/usr/lib/systemd/system/cron.service; enabled; preset: enabled)` |
| Active | `active (running)`, запущена 13.12.2026 05:36:49 MSK |
| Main PID | 205 (cron) |
| Tasks | 1 (limit: 9471) |
| Memory | 432.0K (peak 1.5M) |
| CGroup | `/system.slice/cron.service` |

Служба **включена в автозагрузку** (`is-enabled` → `enabled`), поэтому стартует при каждой загрузке. Команда `systemctl restart cron` перезапустила её, после чего `is-active` снова вернул `active`.

## 4. Автозагрузка и таймеры

| Юнит | Состояние |
|---|---|
| `apparmor.service` | enabled |
| `apport.service` | enabled |
| `cloud-config.service` | enabled |
| `cloud-final.service` | enabled |
| `cron.service` | enabled |
| `systemd-tmpfiles-clean.timer` | сработает через 14 мин |
| `apt-daily-upgrade.timer` | ежедневно |
| `apt-daily.timer` | ежедневно |
| `motd-news.timer` | ежедневно |

Таймеры systemd заменяют cron для системных задач: они привязаны к unit-файлам, ведут журнал и поддерживают монотонные и календарные расписания.

## 5. Вывод

Изучена система systemd: типы юнитов, команды управления и проверки состояния. Система находится в состоянии `running`; исследованы службы `cron`, `dbus`, `rsyslog`, `snapd`, `systemd-journald`. Служба `cron` включена в автозагрузку, успешно перезапущена и активна. Рассмотрены включённые юниты и системные таймеры (`apt-daily`, `systemd-tmpfiles-clean`, `motd-news`).

---

## Контрольные вопросы

**1. Что такое служба (демон) в Linux?**

Служба — фоновый процесс, который не привязан к терминалу и выполняет системную функцию: планирование задач (cron), журналирование (rsyslog), сеть (NetworkManager), печать (cups). В systemd служба описывается unit-файлом `.service` с секциями `[Unit]`, `[Service]`, `[Install]`.

**2. Чем отличаются `start` и `enable`?**

`systemctl start` запускает службу сейчас, до перезагрузки. `systemctl enable` создаёт символические ссылки в каталоге целевого target, чтобы служба автоматически стартовала при загрузке; она может быть включена, но не запущена, и наоборот.

**3. Как посмотреть журнал службы?**

`journalctl -u <service>` — журнал конкретной службы; `journalctl -u cron -f` — в реальном времени; `systemctl status <service>` показывает последние строки журнала и состояние; для старых систем — `/var/log/syslog` или `rsyslog`.
