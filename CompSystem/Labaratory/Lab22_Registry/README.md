# Лабораторная работа №22

## Системный реестр Windows

**Дисциплина:** Внедрение и поддержка компьютерных систем
**Выполнил:** Емельянов Павел Александрович, группа 28ИПО8481
**Дата:** 13.12.2026

---

## Цель работы

Изучить структуру системного реестра Windows, освоить просмотр, редактирование, экспорт, импорт и резервное копирование разделов реестра.

## Оборудование и ПО

| | |
|---|---|
| Компьютер | Dell XPS 8960, AMD Ryzen 5 3600, 16 ГБ ОЗУ |
| ОС | Windows 11 Pro Insider Preview, сборка 26200.5710 |
| Инструменты | `regedit.exe`, командная строка (`reg.exe`), PowerShell |

---

## 1. Структура реестра

Реестр — иерархическая база данных конфигурации Windows. На верхнем уровне расположены **кусты** (hives):

| Куст | Содержимое | Файл |
|---|---|---|
| `HKEY_LOCAL_MACHINE` (HKLM) | настройки компьютера и оборудования | `SYSTEM`, `SOFTWARE`, `SAM`, `SECURITY` |
| `HKEY_CURRENT_USER` (HKCU) | настройки текущего пользователя | `NTUSER.DAT` |
| `HKEY_CLASSES_ROOT` (HKCR) | сопоставления типов файлов и COM | объединяет HKLM\Software\Classes и HKCU\Software\Classes |
| `HKEY_USERS` (HKU) | профили всех пользователей | `NTUSER.DAT` каждого профиля |
| `HKEY_CURRENT_CONFIG` | текущая аппаратная конфигурация | формируется из HKLM\SYSTEM |

Разделы (ключи) содержат подразделы и **параметры** (значения) типов `REG_SZ`, `REG_DWORD`, `REG_QWORD`, `REG_BINARY`, `REG_MULTI_SZ`, `REG_EXPAND_SZ`.

## 2. Создание раздела и параметров

В редакторе реестра создан раздел `HKEY_CURRENT_USER\Software\Lab22_Emelyanov` и подраздел `Settings` со значениями:

![Раздел Lab22_Emelyanov в редакторе реестра](img/regedit.png)

| Параметр | Тип | Значение |
|---|---|---|
| `Student` | REG_SZ | Emelyanov Pavel, 28IPO8481 |
| `Group` | REG_SZ | 28IPO8481 |
| `LabNumber` | REG_DWORD | 22 (0x16) |
| `Settings\Theme` | REG_SZ | Dark |
| `Settings\Autosave` | REG_DWORD | 1 |

То же самое выполнено из командной строки:

```cmd
reg add HKCU\Software\Lab22_Emelyanov /v Student /t REG_SZ /d "Emelyanov Pavel, 28IPO8481" /f
reg add HKCU\Software\Lab22_Emelyanov /v Group /t REG_SZ /d "28IPO8481" /f
reg add HKCU\Software\Lab22_Emelyanov /v LabNumber /t REG_DWORD /d 22 /f
reg add HKCU\Software\Lab22_Emelyanov\Settings /v Theme /t REG_SZ /d "Dark" /f
reg add HKCU\Software\Lab22_Emelyanov\Settings /v Autosave /t REG_DWORD /d 1 /f
```

## 3. Экспорт, удаление и импорт

**Экспорт** создаёт текстовый `.reg`-файл, который можно использовать как резервную копию или для переноса настроек:

```cmd
reg export HKCU\Software\Lab22_Emelyanov D:\lab22_backup.reg /y
```

**Удаление** раздела:

```cmd
reg delete HKCU\Software\Lab22_Emelyanov /f
```

**Импорт** восстанавливает раздел из файла:

```cmd
reg import D:\lab22_backup.reg
```

![Экспорт, удаление, импорт и проверка раздела](img/reg_console.png)

После удаления `Test-Path` возвращает `False`, после импорта — `True`; значения `Student`, `Group`, `LabNumber`, `Theme`, `Autosave` восстановлены полностью. Файл резервной копии приложен к отчёту: [`lab22_backup.reg`](lab22_backup.reg).

Содержимое `.reg`-файла:

```reg
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Lab22_Emelyanov]
"Student"="Emelyanov Pavel, 28IPO8481"
"Group"="28IPO8481"
"LabNumber"=dword:00000016

[HKEY_CURRENT_USER\Software\Lab22_Emelyanov\Settings]
"Theme"="Dark"
"Autosave"=dword:00000001
```

## 4. Правила безопасной работы с реестром

1. Перед изменением **всегда экспортировать** изменяемый раздел (или создавать точку восстановления).
2. Не удалять незнакомые разделы: ошибка в `HKLM\SYSTEM` может сделать систему незагружаемой.
3. Использовать `.reg`-файлы с проверенным содержимым, а не скачанные из непроверенных источников.
4. Для массовых изменений применять групповые политики, а не прямой редактирование реестра.
5. Помнить, что 64- и 32-битные приложения видят разные ветки `HKLM\Software` (`Wow6432Node`).

## 5. Вывод

Изучена иерархия реестра и типы значений. Создан раздел `HKCU\Software\Lab22_Emelyanov` с пятью параметрами, выполнены экспорт в `.reg`, удаление и импорт с полным восстановлением данных. Освоены команды `reg add`, `reg query`, `reg export`, `reg delete`, `reg import` и работа в `regedit.exe`. Полученный `.reg`-файл может служить резервной копией пользовательских настроек.

---

## Контрольные вопросы

**1. Что такое реестр Windows?**

Реестр — централизованная иерархическая база данных параметров ОС, драйверов, служб и программ. В отличие от INI-файлов, он обеспечивает атомарный доступ, разграничение прав и единый механизм хранения настроек для всей системы.

**2. Какие кусты реестра существуют?**

`HKEY_LOCAL_MACHINE`, `HKEY_CURRENT_USER`, `HKEY_CLASSES_ROOT`, `HKEY_USERS`, `HKEY_CURRENT_CONFIG`. Физически кусты хранятся в файлах `SYSTEM`, `SOFTWARE`, `SAM`, `SECURITY`, `NTUSER.DAT` в `C:\Windows\System32\config` и в профилях пользователей.

**3. Чем отличается экспорт от резервной копии всей системы?**

`reg export` сохраняет только выбранный раздел в текстовый `.reg`-файл. Полная резервная копия реестра (точка восстановления, `wbadmin`, образ системы) включает все кусты и файлы ОС; восстановить из неё можно систему целиком, а `.reg`-файл предназначен для точечного восстановления настроек.
