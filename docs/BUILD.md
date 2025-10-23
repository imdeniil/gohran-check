# Инструкция по сборке

Руководство по созданию standalone исполняемых файлов для Windows и Linux.

## Оглавление
- [Требования](#требования)
- [Сборка для Windows](#сборка-для-windows)
- [Сборка для Linux](#сборка-для-linux)
- [Структура релиза](#структура-релиза)
- [Ручная сборка](#ручная-сборка)

## Требования

### Общие
- Python 3.13+
- uv (менеджер пакетов)
- Установленные зависимости проекта

### Установка зависимостей

```bash
# Синхронизация проекта (включая dev-зависимости)
uv sync --all-extras

# Или установка только PyInstaller
uv add --dev pyinstaller
```

## Сборка для Windows

### Автоматическая сборка

```cmd
# Из корня проекта
build_scripts\build_windows.bat
```

Скрипт выполнит:
1. Очистку предыдущих сборок
2. Сборку `gohran-check.exe`
3. Сборку `gohran-search.exe`
4. Создание директории `release/windows/`
5. Копирование файлов и документации
6. Создание README для релиза

### Результат

```
release/windows/
├── gohran-check.exe
├── gohran-search.exe
├── README.txt
└── docs/
    ├── CHANGELOG.md
    ├── CRON_SETUP.md
    ├── FILES.md
    ├── JSON_API.md
    ├── TECH.md
    └── TRANSIT.md
```

### Создание архива

```powershell
Compress-Archive -Path release\windows\* -DestinationPath gohran-check-windows-v0.2.0.zip
```

## Сборка для Linux

### Автоматическая сборка

```bash
# Из корня проекта
chmod +x build_scripts/build_linux.sh
./build_scripts/build_linux.sh
```

Скрипт выполнит:
1. Очистку предыдущих сборок
2. Сборку `gohran-check`
3. Сборку `gohran-search`
4. Создание директории `release/linux/`
5. Копирование файлов и документации
6. Установку прав на выполнение
7. Создание README для релиза

### Результат

```
release/linux/
├── gohran-check
├── gohran-search
├── README.md
└── docs/
    └── ... (документация)
```

### Создание архива

```bash
tar -czf gohran-check-linux-v0.2.0.tar.gz -C release/linux .
```

## Структура релиза

### Windows

Итоговый архив: `gohran-check-windows-v0.2.0.zip`

Содержимое:
- Два исполняемых файла (.exe)
- README.txt с инструкциями
- Полная документация в docs/

Размер: ~15-20 МБ

### Linux

Итоговый архив: `gohran-check-linux-v0.2.0.tar.gz`

Содержимое:
- Два исполняемых файла (без расширения)
- README.md с инструкциями
- Полная документация в docs/

Размер: ~15-20 МБ (сжатый ~8-10 МБ)

## Ручная сборка

### Сборка отдельных компонентов

**main.py (gohran-check):**
```bash
uv run pyinstaller --onefile --name gohran-check --console --clean main.py
```

**search.py (gohran-search):**
```bash
uv run pyinstaller --onefile --name gohran-search --console --clean search.py
```

### Параметры PyInstaller

- `--onefile` - создать один исполняемый файл
- `--name` - имя выходного файла
- `--console` - консольное приложение
- `--clean` - очистить кэш перед сборкой

### Дополнительные параметры (опционально)

```bash
# С иконкой
pyinstaller --onefile --icon=icon.ico --name gohran-check main.py

# С подробным логом сборки
pyinstaller --onefile --name gohran-check --log-level=DEBUG main.py

# Без консольного окна (для GUI)
pyinstaller --onefile --noconsole --name gohran-check main.py
```

## Тестирование сборки

### Windows

```cmd
# Перейти в папку с exe
cd dist

# Проверить help
gohran-search.exe --help

# Тестовый поиск (требуется файл реестра)
gohran-search.exe --inn 7813252159

# Создать data директорию
mkdir data

# Запустить обновление
gohran-check.exe
```

### Linux

```bash
# Перейти в папку с исполняемыми файлами
cd dist

# Установить права
chmod +x gohran-check gohran-search

# Проверить help
./gohran-search --help

# Тестовый поиск
./gohran-search --inn 7813252159

# Создать data директорию
mkdir data

# Запустить обновление
./gohran-check
```

## Устранение проблем

### Ошибка: "No module named..."

Решение: Убедитесь что все зависимости установлены:
```bash
uv sync
```

### Ошибка: "pyinstaller: command not found"

Решение:
```bash
uv add --dev pyinstaller
```

### Большой размер файла

PyInstaller включает весь Python runtime и зависимости.
Это нормально для standalone приложений.

Для уменьшения размера:
- Удалите неиспользуемые импорты
- Используйте `--exclude-module` для ненужных модулей

### Антивирус блокирует .exe

Некоторые антивирусы могут ложно определять PyInstaller-файлы как подозрительные.
Решения:
- Добавьте в исключения антивируса
- Подпишите код цифровой подписью
- Соберите на чистой системе

## Cross-compilation

PyInstaller **НЕ поддерживает** кросс-компиляцию.
Для сборки под:
- **Windows** - нужна Windows система
- **Linux** - нужна Linux система
- **macOS** - нужна macOS система

Для CI/CD используйте:
- GitHub Actions с разными runners
- Docker для Linux сборки
- VirtualBox/VMware для локальной сборки

## CI/CD пример (GitHub Actions)

```yaml
name: Build Releases

on:
  push:
    tags:
      - 'v*'

jobs:
  build-windows:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-python@v4
      - run: pip install uv
      - run: uv sync
      - run: build_scripts\build_windows.bat
      - uses: actions/upload-artifact@v3
        with:
          name: windows-build
          path: release/windows/

  build-linux:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-python@v4
      - run: pip install uv
      - run: uv sync
      - run: chmod +x build_scripts/build_linux.sh
      - run: ./build_scripts/build_linux.sh
      - uses: actions/upload-artifact@v3
        with:
          name: linux-build
          path: release/linux/
```

## Версионирование

При создании релиза обновите:
1. `pyproject.toml` - version
2. `docs/CHANGELOG.md` - новая версия
3. Имена архивов - gohran-check-{platform}-v{version}.{ext}

## См. также

- [PyInstaller Documentation](https://pyinstaller.org/en/stable/)
- [CHANGELOG.md](CHANGELOG.md) - история изменений
- [README.md](../README.md) - основная документация
