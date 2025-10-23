# Настройка автоматического запуска

## Linux/macOS (cron)

### Установка задачи

1. Откройте редактор crontab:
```bash
crontab -e
```

2. Добавьте одну из следующих строк в зависимости от нужной периодичности:

#### Ежедневно в 9:00
```bash
0 9 * * * cd /path/to/gohranCheck && /path/to/uv run python main.py >> /var/log/gohran_check_cron.log 2>&1
```

#### Каждые 6 часов
```bash
0 */6 * * * cd /path/to/gohranCheck && /path/to/uv run python main.py >> /var/log/gohran_check_cron.log 2>&1
```

#### Каждый час
```bash
0 * * * * cd /path/to/gohranCheck && /path/to/uv run python main.py >> /var/log/gohran_check_cron.log 2>&1
```

### Определение путей

Чтобы узнать путь к uv:
```bash
which uv
# Обычно: /home/username/.cargo/bin/uv или /usr/local/bin/uv
```

Полный путь к проекту:
```bash
cd /path/to/gohranCheck
pwd
```

### Проверка работы cron

Просмотр логов:
```bash
# Системный лог выполнения (если настроен вывод в файл)
tail -f /var/log/gohran_check_cron.log

# Внутренний лог скрипта
tail -f /path/to/gohranCheck/data/gohran_check.log
```

Список активных задач:
```bash
crontab -l
```

### Формат crontab

```
┌───────────── минута (0 - 59)
│ ┌───────────── час (0 - 23)
│ │ ┌───────────── день месяца (1 - 31)
│ │ │ ┌───────────── месяц (1 - 12)
│ │ │ │ ┌───────────── день недели (0 - 6) (0 - воскресенье)
│ │ │ │ │
* * * * * команда для выполнения
```

### Примеры расписаний

```bash
# Каждый день в 2:30
30 2 * * * команда

# Каждый понедельник в 8:00
0 8 * * 1 команда

# Каждый первый день месяца в полночь
0 0 1 * * команда

# Каждые 15 минут
*/15 * * * * команда
```

---

## Windows (Task Scheduler)

### Создание задачи через GUI

1. Откройте **Task Scheduler** (Планировщик заданий):
   - Нажмите `Win + R`
   - Введите `taskschd.msc`
   - Нажмите Enter

2. В правой панели нажмите **Create Task** (Создать задачу)

### Вкладка General (Общие)

- **Name**: `GohranCheck`
- **Description**: `Проверка обновлений реестра Пробирной палаты`
- **Run whether user is logged on or not**: да
- **Run with highest privileges**: нет (необязательно)

### Вкладка Triggers (Триггеры)

Нажмите **New** и выберите:

#### Ежедневно в 9:00
- **Begin the task**: On a schedule
- **Settings**: Daily
- **Start**: выберите дату начала
- **Recur every**: 1 days
- **Start time**: 09:00:00

#### Каждые 6 часов
- **Begin the task**: On a schedule
- **Settings**: Daily
- **Repeat task every**: 6 hours
- **For a duration of**: Indefinitely

### Вкладка Actions (Действия)

Нажмите **New**:
- **Action**: Start a program
- **Program/script**: `C:\Users\<username>\.cargo\bin\uv.exe`
- **Add arguments**: `run python main.py`
- **Start in**: `C:\Users\<username>\Desktop\Coding\Jummy\gohranCheck`

> Замените `<username>` на ваше имя пользователя Windows

### Вкладка Conditions (Условия)

- **Start the task only if the computer is on AC power**: снять галочку (если ноутбук)
- **Wake the computer to run this task**: по желанию

### Вкладка Settings (Параметры)

- **Allow task to be run on demand**: да
- **If the task fails, restart every**: 10 minutes
- **Attempt to restart up to**: 3 times
- **Stop the task if it runs longer than**: 1 hour

### Определение путей в Windows

Открыть PowerShell и выполнить:

```powershell
# Путь к uv
where.exe uv
# Обычно: C:\Users\<username>\.cargo\bin\uv.exe

# Текущая директория проекта
cd C:\Users\<username>\Desktop\Coding\Jummy\gohranCheck
pwd
```

### Проверка работы задачи

1. В Task Scheduler найдите задачу `GohranCheck`
2. Правой кнопкой → **Run** для тестового запуска
3. Проверьте логи:
   - `C:\Users\<username>\Desktop\Coding\Jummy\gohranCheck\data\gohran_check.log`

### Создание задачи через командную строку (schtasks)

```cmd
schtasks /create /tn "GohranCheck" /tr "C:\Users\<username>\.cargo\bin\uv.exe run python main.py" /sc daily /st 09:00 /sd 2025/10/23 /ru SYSTEM /rl LIMITED /f
```

Параметры:
- `/tn` - имя задачи
- `/tr` - команда для выполнения
- `/sc` - расписание (daily, hourly, weekly)
- `/st` - время начала
- `/sd` - дата начала
- `/ru` - пользователь (SYSTEM или имя пользователя)

---

## Рекомендации

### Частота проверки

Реестр обновляется не чаще раза в день, поэтому рекомендуется:
- **Оптимально**: 1-2 раза в день (например, утром в 9:00)
- **Допустимо**: каждые 6 часов
- **Не рекомендуется**: чаще чем каждый час (избыточная нагрузка на сервер)

### Мониторинг

Периодически проверяйте логи на наличие ошибок:
```bash
# Linux/macOS
tail -n 50 /path/to/gohranCheck/data/gohran_check.log

# Windows PowerShell
Get-Content C:\path\to\gohranCheck\data\gohran_check.log -Tail 50
```

### Уведомления

Для получения уведомлений при успешном обновлении можно:
1. Настроить отправку email через SMTP
2. Использовать webhook (Telegram, Slack, Discord)
3. Записывать в системный журнал событий

Эти функции могут быть добавлены в будущих версиях.
