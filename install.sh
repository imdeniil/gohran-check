#!/bin/bash
# Автоматическая установка gohran-check для Linux
# Устанавливает все необходимые зависимости и настраивает окружение

set -e  # Остановка при ошибке

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функции для вывода
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "\n${GREEN}==>${NC} $1"
}

# Проверка прав sudo
check_sudo() {
    if [ "$EUID" -eq 0 ]; then
        print_warning "Скрипт запущен от root. Рекомендуется запускать от обычного пользователя."
        read -p "Продолжить? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

# Определение дистрибутива
detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
        DISTRO_VERSION=$VERSION_ID
    else
        print_error "Не удалось определить дистрибутив Linux"
        exit 1
    fi
    print_info "Обнаружен дистрибутив: $DISTRO $DISTRO_VERSION"
}

# Проверка и установка Python
install_python() {
    print_step "Проверка Python..."

    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
        print_info "Python $PYTHON_VERSION уже установлен"

        # Проверка версии
        REQUIRED_VERSION="3.11"
        if [ "$(printf '%s\n' "$REQUIRED_VERSION" "$PYTHON_VERSION" | sort -V | head -n1)" != "$REQUIRED_VERSION" ]; then
            print_warning "Рекомендуется Python 3.11+, но можно попробовать с текущей версией"
        fi
    else
        print_info "Python не найден. Устанавливаем..."

        case $DISTRO in
            ubuntu|debian)
                sudo apt-get update
                sudo apt-get install -y python3 python3-pip python3-venv
                ;;
            fedora|rhel|centos)
                sudo dnf install -y python3 python3-pip
                ;;
            arch|manjaro)
                sudo pacman -S --noconfirm python python-pip
                ;;
            *)
                print_error "Неподдерживаемый дистрибутив для автоустановки Python"
                print_info "Установите Python 3.11+ вручную и запустите скрипт снова"
                exit 1
                ;;
        esac

        print_success "Python установлен"
    fi
}

# Установка системных зависимостей
install_system_deps() {
    print_step "Установка системных зависимостей..."

    case $DISTRO in
        ubuntu|debian)
            print_info "Установка пакетов для Ubuntu/Debian..."
            sudo apt-get update
            sudo apt-get install -y \
                curl \
                ca-certificates \
                build-essential \
                libxml2-dev \
                libxslt1-dev \
                zlib1g-dev
            ;;
        fedora|rhel|centos)
            print_info "Установка пакетов для Fedora/RHEL/CentOS..."
            sudo dnf install -y \
                curl \
                ca-certificates \
                gcc \
                gcc-c++ \
                make \
                libxml2-devel \
                libxslt-devel \
                zlib-devel
            ;;
        arch|manjaro)
            print_info "Установка пакетов для Arch/Manjaro..."
            sudo pacman -S --noconfirm \
                curl \
                ca-certificates \
                base-devel \
                libxml2 \
                libxslt
            ;;
        *)
            print_warning "Неизвестный дистрибутив. Пропускаем установку системных зависимостей."
            print_info "Возможно, потребуется установить: curl, gcc, libxml2-dev, libxslt-dev"
            ;;
    esac

    print_success "Системные зависимости установлены"
}

# Установка uv
install_uv() {
    print_step "Проверка и установка uv..."

    if command -v uv &> /dev/null; then
        UV_VERSION=$(uv --version | cut -d' ' -f2)
        print_info "uv $UV_VERSION уже установлен"
    else
        print_info "Установка uv (Python package manager)..."
        print_info "Официальный сайт: https://docs.astral.sh/uv/"

        # Установка uv через официальный скрипт
        if curl -LsSf https://astral.sh/uv/install.sh | sh; then
            print_success "uv установлен"
        else
            print_error "Ошибка установки uv"
            print_info "Установите вручную: https://docs.astral.sh/uv/getting-started/installation/"
            exit 1
        fi

        # Добавление в PATH для текущей сессии
        export PATH="$HOME/.cargo/bin:$PATH"

        # Проверка установки
        if command -v uv &> /dev/null; then
            UV_VERSION=$(uv --version | cut -d' ' -f2)
            print_success "uv $UV_VERSION успешно установлен и доступен"

            # Информация о добавлении в PATH
            print_info "Добавьте uv в PATH постоянно:"
            echo "    echo 'export PATH=\"\$HOME/.cargo/bin:\$PATH\"' >> ~/.bashrc"
            echo "    source ~/.bashrc"
        else
            print_error "uv установлен, но не найден в PATH"
            print_info "Добавьте в PATH: export PATH=\"\$HOME/.cargo/bin:\$PATH\""
            exit 1
        fi
    fi
}

# Создание виртуального окружения и установка зависимостей
setup_project() {
    print_step "Настройка проекта..."

    # Проверка наличия pyproject.toml
    if [ ! -f "pyproject.toml" ]; then
        print_error "pyproject.toml не найден в текущей директории"
        print_info "Убедитесь что вы находитесь в корне проекта"
        exit 1
    fi

    # Создание виртуального окружения
    if [ ! -d ".venv" ]; then
        print_info "Создание виртуального окружения с uv..."
        # uv venv создаст .venv по умолчанию
        uv venv
        print_success "Виртуальное окружение создано"
    else
        print_info "Виртуальное окружение уже существует"
    fi

    # Синхронизация зависимостей из pyproject.toml
    print_info "Синхронизация зависимостей проекта (uv sync)..."
    # uv sync устанавливает зависимости из pyproject.toml в .venv
    if uv sync; then
        print_success "Зависимости успешно установлены"
    else
        print_error "Ошибка установки зависимостей"
        print_info "Попробуйте запустить: uv sync --verbose"
        exit 1
    fi
}

# Создание директорий
create_directories() {
    print_step "Создание необходимых директорий..."

    mkdir -p data
    mkdir -p logs

    print_success "Директории созданы"
}

# Создание скриптов-обёрток
create_wrapper_scripts() {
    print_step "Создание скриптов-обёрток..."

    # gohran-check wrapper с использованием uv run
    cat > gohran-check << 'EOF'
#!/bin/bash
# Обёртка для запуска main.py через uv
# uv run автоматически использует виртуальное окружение проекта

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

# Запуск через uv run - автоматически использует .venv
exec uv run python main.py "$@"
EOF
    chmod +x gohran-check

    # gohran-search wrapper с использованием uv run
    cat > gohran-search << 'EOF'
#!/bin/bash
# Обёртка для запуска search.py через uv
# uv run автоматически использует виртуальное окружение проекта

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

# Запуск через uv run - автоматически использует .venv
exec uv run python search.py "$@"
EOF
    chmod +x gohran-search

    print_success "Скрипты-обёртки созданы: ./gohran-check и ./gohran-search"
    print_info "Используют 'uv run' для автоматического управления окружением"
}

# Предложение добавить в PATH
offer_add_to_path() {
    print_step "Настройка PATH..."

    INSTALL_DIR=$(pwd)

    echo ""
    print_info "Для удобного запуска из любой директории можно добавить скрипты в PATH"
    echo ""
    echo "Выберите вариант:"
    echo "  1) Создать симлинки в ~/.local/bin (рекомендуется)"
    echo "  2) Создать симлинки в /usr/local/bin (требуется sudo)"
    echo "  3) Пропустить"
    echo ""
    read -p "Ваш выбор [1/2/3]: " choice

    case $choice in
        1)
            mkdir -p ~/.local/bin
            ln -sf "$INSTALL_DIR/gohran-check" ~/.local/bin/gohran-check
            ln -sf "$INSTALL_DIR/gohran-search" ~/.local/bin/gohran-search
            print_success "Симлинки созданы в ~/.local/bin"

            if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
                print_warning "~/.local/bin не в PATH"
                print_info "Добавьте в ~/.bashrc или ~/.zshrc:"
                echo "    export PATH=\"\$HOME/.local/bin:\$PATH\""
            fi
            ;;
        2)
            sudo ln -sf "$INSTALL_DIR/gohran-check" /usr/local/bin/gohran-check
            sudo ln -sf "$INSTALL_DIR/gohran-search" /usr/local/bin/gohran-search
            print_success "Симлинки созданы в /usr/local/bin"
            ;;
        *)
            print_info "Пропущено"
            ;;
    esac
}

# Настройка cron (опционально)
offer_cron_setup() {
    print_step "Настройка автоматического запуска..."

    echo ""
    print_info "Настроить автоматический запуск через cron?"
    read -p "Запускать ежедневно в 9:00? (y/n): " -n 1 -r
    echo

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        INSTALL_DIR=$(pwd)
        CRON_CMD="0 9 * * * cd $INSTALL_DIR && ./gohran-check >> $INSTALL_DIR/logs/cron.log 2>&1"

        # Проверка существующего cron
        (crontab -l 2>/dev/null | grep -v "gohran-check"; echo "$CRON_CMD") | crontab -

        print_success "Задача cron добавлена (ежедневно в 9:00)"
        print_info "Просмотреть: crontab -l"
        print_info "Логи будут в: $INSTALL_DIR/logs/cron.log"
    else
        print_info "Настройку cron можно выполнить позже. См. docs/CRON_SETUP.md"
    fi
}

# Проверка установки
verify_installation() {
    print_step "Проверка установки..."

    if [ -f "gohran-check" ] && [ -f "gohran-search" ] && [ -d ".venv" ]; then
        print_success "Установка завершена успешно!"
        return 0
    else
        print_error "Установка не завершена полностью"
        return 1
    fi
}

# Вывод инструкций по использованию
print_usage() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${GREEN}✓ Установка завершена!${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Использование:"
    echo ""
    echo "  ${BLUE}Обновить реестр:${NC}"
    echo "    ./gohran-check"
    echo ""
    echo "  ${BLUE}Поиск в реестре:${NC}"
    echo "    ./gohran-search --name \"ГОЗНАК\""
    echo "    ./gohran-search --inn 7813252159"
    echo "    ./gohran-search --inn 7813252159 --json"
    echo ""
    echo "  ${BLUE}Или напрямую через uv run:${NC}"
    echo "    uv run python main.py"
    echo "    uv run python search.py --name \"ГОЗНАК\""
    echo ""
    echo "  ${BLUE}Справка:${NC}"
    echo "    ./gohran-search --help"
    echo ""
    echo "${YELLOW}Виртуальное окружение:${NC}"
    echo "  Находится в: .venv/"
    echo "  Управляется через: uv"
    echo "  Активация (опционально): source .venv/bin/activate"
    echo ""
    echo "${YELLOW}Логи:${NC}"
    echo "  - Основной лог: data/gohran_check.log"
    echo "  - Cron лог: logs/cron.log"
    echo ""
    echo "${YELLOW}Документация:${NC}"
    echo "  - README.md - основная документация"
    echo "  - docs/INSTALL_LINUX.md - детальная установка"
    echo "  - docs/CRON_SETUP.md - настройка автозапуска"
    echo "  - docs/JSON_API.md - JSON API"
    echo ""
    echo "${YELLOW}Обновление зависимостей:${NC}"
    echo "  uv sync --upgrade"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Основная функция
main() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  Установка gohran-check для Linux"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    check_sudo
    detect_distro
    install_python
    install_system_deps
    install_uv
    setup_project
    create_directories
    create_wrapper_scripts
    offer_add_to_path
    offer_cron_setup

    if verify_installation; then
        print_usage
    else
        print_error "Возникли проблемы при установке. Проверьте логи выше."
        exit 1
    fi
}

# Запуск
main "$@"
