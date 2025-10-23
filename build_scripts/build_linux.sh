#!/bin/bash
# Build script for Linux executables
# Создает standalone исполняемые файлы для Linux

set -e  # Exit on error

echo "================================================"
echo "Building gohran-check for Linux"
echo "================================================"
echo

# Проверка наличия виртуального окружения
if [ ! -d ".venv" ]; then
    echo "Error: Virtual environment not found!"
    echo "Please run: uv sync"
    exit 1
fi

# Очистка предыдущих сборок
echo "Cleaning previous builds..."
rm -rf build dist *.spec

# Сборка main (gohran-check)
echo
echo "Building main executable (gohran-check)..."
uv run pyinstaller --onefile \
    --name gohran-check \
    --console \
    --clean \
    main.py

# Сборка search (gohran-search)
echo
echo "Building search executable (gohran-search)..."
uv run pyinstaller --onefile \
    --name gohran-search \
    --console \
    --clean \
    search.py

# Создание директории для релиза
echo
echo "Creating release package..."
mkdir -p release/linux

# Копирование исполняемых файлов
cp dist/gohran-check release/linux/
cp dist/gohran-search release/linux/

# Установка прав на выполнение
chmod +x release/linux/gohran-check
chmod +x release/linux/gohran-search

# Создание README для релиза
cat > release/linux/README.md << 'EOF'
# gohran-check - Linux Release

## Установка

1. Распакуйте архив в любую папку
2. Создайте директорию `data` рядом с исполняемыми файлами
3. Убедитесь что файлы имеют права на выполнение:
   ```bash
   chmod +x gohran-check gohran-search
   ```

## Использование

### Обновление реестра
```bash
./gohran-check
```

### Поиск в реестре
```bash
./gohran-search --name "ГОЗНАК"
./gohran-search --inn 7813252159
./gohran-search --inn 7813252159 --json
```

## Автоматический запуск

Добавьте в crontab для ежедневного запуска в 9:00:
```bash
crontab -e
# Добавьте строку:
0 9 * * * cd /path/to/gohran-check && ./gohran-check >> /var/log/gohran.log 2>&1
```

См. подробную документацию в docs/CRON_SETUP.md
EOF

# Копирование документации
mkdir -p release/linux/docs
cp docs/*.md release/linux/docs/

echo
echo "================================================"
echo "Build completed successfully!"
echo "================================================"
echo
echo "Executables location: release/linux/"
echo "  - gohran-check  (updates registry)"
echo "  - gohran-search (searches in registry)"
echo
echo "To create a distributable archive:"
echo "  tar -czf gohran-check-linux.tar.gz -C release/linux ."
echo
