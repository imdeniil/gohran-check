#!/bin/bash
# Скрипт деинсталляции gohran-check

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Деинсталляция gohran-check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

print_warning "Это удалит:"
echo "  - Виртуальное окружение (.venv)"
echo "  - Скрипты-обёртки (gohran-check, gohran-search)"
echo "  - Симлинки из ~/.local/bin или /usr/local/bin"
echo "  - Задачи cron"
echo ""
print_info "НЕ будет удалено:"
echo "  - Данные (data/)"
echo "  - Логи (logs/)"
echo "  - Исходный код"
echo ""

read -p "Продолжить деинсталляцию? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Отменено"
    exit 0
fi

# Удаление виртуального окружения
if [ -d ".venv" ]; then
    print_info "Удаление виртуального окружения..."
    rm -rf .venv
fi

# Удаление скриптов-обёрток
if [ -f "gohran-check" ]; then
    print_info "Удаление gohran-check..."
    rm -f gohran-check
fi

if [ -f "gohran-search" ]; then
    print_info "Удаление gohran-search..."
    rm -f gohran-search
fi

# Удаление симлинков
if [ -L ~/.local/bin/gohran-check ]; then
    print_info "Удаление симлинка из ~/.local/bin/gohran-check..."
    rm -f ~/.local/bin/gohran-check
fi

if [ -L ~/.local/bin/gohran-search ]; then
    print_info "Удаление симлинка из ~/.local/bin/gohran-search..."
    rm -f ~/.local/bin/gohran-search
fi

if [ -L /usr/local/bin/gohran-check ]; then
    print_info "Удаление симлинка из /usr/local/bin/gohran-check..."
    sudo rm -f /usr/local/bin/gohran-check
fi

if [ -L /usr/local/bin/gohran-search ]; then
    print_info "Удаление симлинка из /usr/local/bin/gohran-search..."
    sudo rm -f /usr/local/bin/gohran-search
fi

# Удаление cron задач
print_info "Удаление задач cron..."
crontab -l 2>/dev/null | grep -v "gohran-check" | crontab - || true

echo ""
print_info "Деинсталляция завершена"
echo ""
print_info "Для полного удаления также удалите:"
echo "  - Данные: rm -rf data/"
echo "  - Логи: rm -rf logs/"
echo "  - Весь проект: cd .. && rm -rf $(basename $(pwd))"
echo ""
