# Установка для Linux

Подробное руководство по установке gohran-check на Linux системы.

## Оглавление
- [Быстрая установка](#быстрая-установка)
- [Автоматическая установка](#автоматическая-установка)
- [Ручная установка](#ручная-установка)
- [Установка из исходников](#установка-из-исходников)
- [Проверка установки](#проверка-установки)
- [Деинсталляция](#деинсталляция)

## Быстрая установка

### Вариант 1: Готовые исполняемые файлы (Самый простой)

```bash
# Скачать и распаковать
wget https://github.com/username/gohran-check/releases/download/v0.2.0/gohran-check-linux-v0.2.0.tar.gz
tar -xzf gohran-check-linux-v0.2.0.tar.gz
cd gohran-check

# Создать директории
mkdir data logs

# Установить права
chmod +x gohran-check gohran-search

# Запустить
./gohran-check
./gohran-search --help
```

**Не требует установки Python или зависимостей!**

### Вариант 2: Автоматическая установка из исходников

```bash
# Клонировать репозиторий
git clone https://github.com/username/gohran-check.git
cd gohran-check

# Запустить автоматическую установку
chmod +x install.sh
./install.sh
```

Скрипт автоматически:
- Определит ваш дистрибутив
- Установит Python (если нужно)
- Установит системные зависимости
- Установит uv
- Создаст виртуальное окружение
- Установит Python-зависимости
- Создаст скрипты-обёртки
- Предложит настроить PATH и cron

## Автоматическая установка

### Что делает install.sh

**Проверяет и устанавливает:**
1. Python 3.11+ (если не установлен)
2. Системные зависимости (gcc, libxml2-dev и др.)
3. uv (менеджер пакетов Python)
4. Виртуальное окружение
5. Python-зависимости проекта

**Создаёт:**
- Директории `data/` и `logs/`
- Скрипты-обёртки `gohran-check` и `gohran-search`
- Симлинки в PATH (опционально)
- Задачу cron (опционально)

### Поддерживаемые дистрибутивы

✅ **Ubuntu/Debian**
```bash
./install.sh
```

✅ **Fedora/RHEL/CentOS**
```bash
./install.sh
```

✅ **Arch/Manjaro**
```bash
./install.sh
```

✅ **Другие дистрибутивы**
- Скрипт попытается установить, но может потребоваться ручная установка зависимостей

### Интерактивные опции

Во время установки будут предложены:

**1. Добавление в PATH**
```
Выберите вариант:
  1) Создать симлинки в ~/.local/bin (рекомендуется)
  2) Создать симлинки в /usr/local/bin (требуется sudo)
  3) Пропустить
```

**2. Настройка автозапуска**
```
Запускать ежедневно в 9:00? (y/n)
```

### Логи установки

Все действия логируются в консоль с цветным выводом:
- 🔵 INFO - информационные сообщения
- 🟢 SUCCESS - успешные операции
- 🟡 WARNING - предупреждения
- 🔴 ERROR - ошибки

## Ручная установка

### Шаг 1: Установка Python

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install python3 python3-pip python3-venv
```

**Fedora/RHEL:**
```bash
sudo dnf install python3 python3-pip
```

**Arch/Manjaro:**
```bash
sudo pacman -S python python-pip
```

### Шаг 2: Установка системных зависимостей

**Ubuntu/Debian:**
```bash
sudo apt-get install -y \
    curl \
    build-essential \
    libxml2-dev \
    libxslt1-dev \
    zlib1g-dev
```

**Fedora/RHEL:**
```bash
sudo dnf install -y \
    curl \
    gcc \
    gcc-c++ \
    make \
    libxml2-devel \
    libxslt-devel \
    zlib-devel
```

**Arch/Manjaro:**
```bash
sudo pacman -S \
    curl \
    base-devel \
    libxml2 \
    libxslt
```

### Шаг 3: Установка uv

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.cargo/bin:$PATH"
```

> 📚 **Полное руководство по uv**: см. [UV_GUIDE.md](UV_GUIDE.md)

### Шаг 4: Настройка проекта

```bash
# Клонировать репозиторий
git clone https://github.com/username/gohran-check.git
cd gohran-check

# Создать виртуальное окружение
uv venv

# Установить зависимости
uv sync

# Создать директории
mkdir -p data logs
```

### Шаг 5: Создание скриптов-обёрток (опционально)

```bash
# gohran-check
cat > gohran-check << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
uv run python main.py "$@"
EOF
chmod +x gohran-check

# gohran-search
cat > gohran-search << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
uv run python search.py "$@"
EOF
chmod +x gohran-search
```

## Установка из исходников

### Использование uv (рекомендуется)

```bash
git clone https://github.com/username/gohran-check.git
cd gohran-check
uv sync
```

### Использование pip

```bash
git clone https://github.com/username/gohran-check.git
cd gohran-check
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt  # если есть
# или
pip install httpx beautifulsoup4 lxml
```

## Проверка установки

### После автоматической установки

```bash
# Проверить скрипты
./gohran-check --help  # должна быть справка
./gohran-search --help # должна быть справка

# Проверить PATH (если добавляли)
which gohran-check
which gohran-search

# Проверить cron (если настраивали)
crontab -l | grep gohran
```

### Тестовый запуск

```bash
# Обновить реестр
./gohran-check

# Проверить что файл скачался
ls -lh data/registry_current.csv

# Попробовать поиск
./gohran-search --inn 7813252159
```

## Настройка автозапуска

### Вручную через cron

```bash
# Открыть редактор cron
crontab -e

# Добавить строку (ежедневно в 9:00)
0 9 * * * cd /path/to/gohran-check && ./gohran-check >> logs/cron.log 2>&1
```

### Через systemd timer

Создайте `/etc/systemd/system/gohran-check.service`:

```ini
[Unit]
Description=Gohran Check - Update Registry
After=network.target

[Service]
Type=oneshot
User=youruser
WorkingDirectory=/path/to/gohran-check
ExecStart=/path/to/gohran-check/gohran-check
StandardOutput=append:/path/to/gohran-check/logs/systemd.log
StandardError=append:/path/to/gohran-check/logs/systemd.log
```

Создайте `/etc/systemd/system/gohran-check.timer`:

```ini
[Unit]
Description=Gohran Check Timer
Requires=gohran-check.service

[Timer]
OnCalendar=daily
OnCalendar=09:00
Persistent=true

[Install]
WantedBy=timers.target
```

Активируйте:

```bash
sudo systemctl daemon-reload
sudo systemctl enable gohran-check.timer
sudo systemctl start gohran-check.timer
```

## Деинсталляция

### Автоматическая

```bash
chmod +x uninstall.sh
./uninstall.sh
```

Удаляет:
- Виртуальное окружение
- Скрипты-обёртки
- Симлинки
- Задачи cron

Сохраняет:
- Данные (data/)
- Логи (logs/)
- Исходный код

### Ручная

```bash
# Удалить виртуальное окружение
rm -rf .venv

# Удалить скрипты
rm -f gohran-check gohran-search

# Удалить симлинки
rm -f ~/.local/bin/gohran-check ~/.local/bin/gohran-search
sudo rm -f /usr/local/bin/gohran-check /usr/local/bin/gohran-search

# Удалить cron
crontab -l | grep -v "gohran-check" | crontab -

# Полное удаление (включая данные)
cd ..
rm -rf gohran-check
```

## Troubleshooting

### Ошибка: "python3: command not found"

Установите Python:
```bash
# Ubuntu/Debian
sudo apt-get install python3

# Fedora/RHEL
sudo dnf install python3

# Arch
sudo pacman -S python
```

### Ошибка при установке lxml

Установите системные зависимости:
```bash
# Ubuntu/Debian
sudo apt-get install libxml2-dev libxslt1-dev

# Fedora/RHEL
sudo dnf install libxml2-devel libxslt-devel

# Arch
sudo pacman -S libxml2 libxslt
```

### uv не найден после установки

Добавьте в PATH:
```bash
export PATH="$HOME/.cargo/bin:$PATH"

# Добавьте в ~/.bashrc или ~/.zshrc
echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Скрипты не запускаются

Проверьте права:
```bash
chmod +x gohran-check gohran-search
```

### Ошибка импорта модулей

Активируйте виртуальное окружение:
```bash
source .venv/bin/activate
# или используйте
uv run python main.py
```

## Дополнительно

### Обновление

```bash
cd gohran-check
git pull
uv sync
```

### Переустановка

```bash
./uninstall.sh
./install.sh
```

### Логи

- **Основной лог**: `data/gohran_check.log`
- **Cron лог**: `logs/cron.log`
- **Systemd лог**: `journalctl -u gohran-check.service`

## См. также

- [README.md](../README.md) - основная документация
- [UV_GUIDE.md](UV_GUIDE.md) - полное руководство по работе с uv
- [CRON_SETUP.md](CRON_SETUP.md) - детальная настройка автозапуска
- [BUILD.md](BUILD.md) - сборка из исходников
