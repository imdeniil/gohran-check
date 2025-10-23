# gohran-check

Автоматический мониторинг обновлений реестра Пробирной палаты России.

## Описание

Консольный скрипт для автоматической проверки обновлений реестра на сайте [probpalata.gov.ru](https://probpalata.gov.ru/deyatelnost/specuchyot/registry). При обнаружении новой версии реестра автоматически скачивает актуальный CSV-файл.

Предназначен для запуска по расписанию через cron (Linux/macOS) или Task Scheduler (Windows).

## Возможности

- Автоматическая проверка даты обновления реестра
- Скачивание только при наличии обновлений (экономия трафика)
- **Поиск организаций по названию или ИНН**
- Подробное логирование в файл и консоль
- Корректная обработка ошибок сети
- Простая настройка для автоматического запуска

## ⚡ Быстрый старт

### Windows (готовые .exe файлы)

1. **Скачайте и распакуйте** [`gohran-check-windows-v0.2.2.zip`](https://github.com/imdeniil/gohran-check/releases/latest)

2. **Обновите реестр:**
   ```cmd
   gohran-check.exe
   ```

   Вывод:
   ```
   2025-10-23 14:00:00 - INFO - ==================================================
   2025-10-23 14:00:00 - INFO - Запуск скрипта проверки обновлений реестра
   2025-10-23 14:00:00 - INFO - Директория данных: C:\Users\ВашеИмя\AppData\Local\gohran-check
   2025-10-23 14:00:00 - INFO - ==================================================
   2025-10-23 14:00:01 - INFO - Обнаружено обновление! Старая дата: None, Новая дата: 17.10.2025
   2025-10-23 14:00:02 - INFO - Файл успешно скачан (1234567 байт)
   2025-10-23 14:00:02 - INFO - Обновление успешно завершено!
   ```

3. **Найдите организацию:**
   ```cmd
   gohran-search.exe --name "ГОЗНАК"
   ```

   Вывод:
   ```
   Найдено: 1 организация(й)

   ════════════════════════════════════════════════════════════════
   Организация: АО "ГОЗНАК"
   ════════════════════════════════════════════════════════════════
   Номер спецучета: 12345
   Дата постановки: 15.03.2020
   ИНН: 7813252159
   ОКВЭД: 24.41 Производство драгоценных металлов
   ════════════════════════════════════════════════════════════════
   ```

4. **Получите результаты в JSON:**
   ```cmd
   gohran-search.exe --inn 7813252159 --json
   ```

   Вывод:
   ```json
   {
     "query": "7813252159",
     "search_type": "inn",
     "total_count": 1,
     "results": [
       {
         "name": "АО \"ГОЗНАК\"",
         "spec_number": "12345",
         "register_date": "15.03.2020",
         "inn": "7813252159",
         "okved": "24.41 Производство драгоценных металлов"
       }
     ]
   }
   ```

### Linux (из исходников)

1. **Клонируйте репозиторий и установите:**
   ```bash
   git clone https://github.com/imdeniil/gohran-check.git
   cd gohran-check
   chmod +x install.sh
   ./install.sh
   ```

2. **Обновите реестр:**
   ```bash
   ./gohran-check
   # или через uv
   uv run python main.py
   ```

3. **Найдите организацию:**
   ```bash
   ./gohran-search --name "ювелир"
   # или через uv
   uv run python search.py --name "ювелир"
   ```

4. **Экспорт в файл:**
   ```bash
   # Linux/macOS
   ./gohran-search --name "ГОЗНАК" --json > results.json

   # Windows PowerShell
   gohran-search.exe --name "ГОЗНАК" --json | Out-File -Encoding UTF8 results.json
   ```

### 📁 Где хранятся данные?

**Windows:**
- Директория: `%LOCALAPPDATA%\gohran-check\`
- Обычно: `C:\Users\ВашеИмя\AppData\Local\gohran-check\`
- Файлы:
  - `registry_current.csv` - скачанный реестр
  - `last_update.txt` - дата последнего обновления
  - `gohran_check.log` - логи приложения

**Linux:**
- При разработке: `./data/`
- При установке: `~/.local/share/gohran-check/`

## Требования

- Python 3.13 или выше
- [uv](https://github.com/astral-sh/uv) - менеджер пакетов Python

## Установка

### Вариант 1: Готовые исполняемые файлы (Рекомендуется)

Скачайте последний релиз для вашей платформы:
- **Windows**: `gohran-check-windows-v0.2.2.zip`
- **Linux**: `gohran-check-linux-v0.2.2.tar.gz`

**Windows:**
1. Распакуйте архив
2. Запустите `gohran-check.exe` для обновления реестра
3. Используйте `gohran-search.exe` для поиска

> 📁 **Данные автоматически сохраняются в** `%LOCALAPPDATA%\gohran-check\`
> Обычно: `C:\Users\ВашеИмя\AppData\Local\gohran-check\`
> Создание папок происходит автоматически при первом запуске

**Linux:**
```bash
tar -xzf gohran-check-linux-v0.2.2.tar.gz
cd gohran-check
chmod +x gohran-check gohran-search
./gohran-check  # Обновление реестра
./gohran-search --help  # Справка по поиску
```

**Или используйте автоматическую установку из исходников:**
```bash
git clone <url-репозитория>
cd gohranCheck
chmod +x install.sh
./install.sh  # Установит все автоматически!
```

Скрипт `install.sh` автоматически:
- Определит ваш дистрибутив Linux
- Установит Python и все необходимые зависимости
- Настроит виртуальное окружение
- Создаст удобные скрипты запуска
- Предложит настроить автозапуск через cron

Подробнее: [docs/INSTALL_LINUX.md](docs/INSTALL_LINUX.md)

### Вариант 2: Установка из исходного кода

#### 1. Установка uv

**Windows (PowerShell):**
```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

**Linux/macOS:**
```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

> 📚 **Подробное руководство по работе с uv**: см. [docs/UV_GUIDE.md](docs/UV_GUIDE.md)

#### 2. Клонирование и настройка проекта

```bash
# Клонировать репозиторий
git clone <url-репозитория>
cd gohranCheck

# Создать виртуальное окружение и установить зависимости
uv sync
```

### Вариант 3: Сборка из исходников

Инструкции по самостоятельной сборке исполняемых файлов см. в [docs/BUILD.md](docs/BUILD.md)

## Использование

### Обновление реестра

Запустите основной скрипт для проверки и скачивания обновлений:

```bash
uv run python main.py
```

### Поиск в реестре

После скачивания реестра можно искать организации:

**Поиск по названию (частичное совпадение):**
```bash
uv run python search.py --name "ГОЗНАК"
uv run python search.py -n "ювелир"
```

**Поиск по ИНН (точное совпадение):**
```bash
uv run python search.py --inn 7813252159
uv run python search.py -i 7813252159
```

**Вывод в формате JSON:**
```bash
uv run python search.py --inn 7813252159 --json
uv run python search.py -n "ювелир" --json

# Сохранение в файл (PowerShell)
uv run python search.py -n "ГОЗНАК" --json | Out-File -Encoding UTF8 result.json

# Сохранение в файл (Linux/macOS)
uv run python search.py -n "ГОЗНАК" --json > result.json
```

**Справка по командам поиска:**
```bash
uv run python search.py --help
```

### Автоматический запуск

#### Linux/macOS (cron)

1. Откройте редактор crontab:
```bash
crontab -e
```

2. Добавьте строку для ежедневного запуска в 9:00:
```bash
0 9 * * * cd /полный/путь/к/gohranCheck && /путь/к/uv run python main.py >> /var/log/gohran_check.log 2>&1
```

#### Windows (Task Scheduler)

1. Откройте планировщик задач (Task Scheduler)
2. Создайте новую задачу:
   - **Триггер**: ежедневно в нужное время
   - **Действие**: Запустить программу
     - Программа: `C:\Users\<username>\.cargo\bin\uv.exe`
     - Аргументы: `run python main.py`
     - Рабочая папка: `C:\путь\к\gohranCheck`

Подробные инструкции по настройке автозапуска см. в `docs/CRON_SETUP.md`

## Структура данных

После первого запуска в директории `data/` будут созданы:

- `registry_current.csv` - актуальный файл реестра
- `last_update.txt` - дата последнего обновления
- `gohran_check.log` - лог выполнения скрипта

## Структура реестра

CSV файл содержит следующие поля:
- Наименование организации
- Номер спецучета
- Дата постановки на специальный учет
- ИНН юр.лица или инд. предпринимателя
- Виды экономической деятельности (коды ОКВЭД и их расшифровка)

## Логирование

Скрипт ведет двойное логирование:
- В консоль (stdout) - для просмотра в реальном времени
- В файл `data/gohran_check.log` - для истории и отладки

Уровень логирования: INFO

## Коды завершения

- `0` - успешное выполнение или обновлений нет
- `1` - ошибка выполнения (проверьте логи)

## Примеры использования

```bash
# Обновить реестр
uv run python main.py

# Найти организацию ГОЗНАК
uv run python search.py -n "ГОЗНАК"

# Найти все ювелирные организации
uv run python search.py -n "ювелир"

# Найти организацию по ИНН
uv run python search.py -i 7813252159

# Получить результаты в JSON формате
uv run python search.py -i 7813252159 --json

# Сохранить результаты в файл
uv run python search.py -n "ювелир" --json > results.json

# Посмотреть все доступные опции поиска
uv run python search.py --help
```

## Сборка исполняемых файлов

Для создания standalone приложений:

**Windows:**
```cmd
build_scripts\build_windows.bat
```

**Linux:**
```bash
chmod +x build_scripts/build_linux.sh
./build_scripts/build_linux.sh
```

Подробнее см. [docs/BUILD.md](docs/BUILD.md)

## Разработка

Подробная техническая документация доступна в директории `docs/`:
- `UV_GUIDE.md` - руководство по работе с uv
- `BUILD.md` - инструкции по сборке
- `TRANSIT.md` - текущее состояние проекта
- `FILES.md` - файловая структура
- `TECH.md` - технический стек и архитектура
- `CRON_SETUP.md` - настройка автоматического запуска
- `JSON_API.md` - документация JSON API

## Лицензия

MIT

## Автор

Даниил
GitHub: [@imdeniil](https://github.com/imdeniil/)
Email: keemor821@gmail.com
