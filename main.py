#!/usr/bin/env python3
"""
Скрипт для мониторинга обновлений реестра на probpalata.gov.ru
Проверяет дату обновления и скачивает новый файл при наличии изменений.
"""

import sys
import os
import logging
from pathlib import Path
from datetime import datetime
from typing import Optional
import re

import httpx
from bs4 import BeautifulSoup


def get_data_dir() -> Path:
    """
    Определяет директорию для хранения данных в зависимости от платформы.

    Windows: %LOCALAPPDATA%\\gohran-check
    Linux/macOS: ./data или ~/.local/share/gohran-check (если запущен из установленного места)

    Returns:
        Path объект с путём к директории данных
    """
    if sys.platform == "win32":
        # Для Windows используем LOCALAPPDATA
        appdata = os.environ.get('LOCALAPPDATA')
        if appdata:
            data_dir = Path(appdata) / "gohran-check"
        else:
            # Fallback если LOCALAPPDATA не найден
            data_dir = Path.home() / "AppData" / "Local" / "gohran-check"
    else:
        # Для Linux/macOS - проверяем откуда запущен скрипт
        script_dir = Path(__file__).parent
        local_data = script_dir / "data"

        # Если есть локальная папка data (например при разработке), используем её
        if local_data.exists() or (script_dir / "pyproject.toml").exists():
            data_dir = local_data
        else:
            # Иначе используем стандартную директорию пользователя
            data_dir = Path.home() / ".local" / "share" / "gohran-check"

    # Создаём директорию если её нет
    data_dir.mkdir(parents=True, exist_ok=True)
    return data_dir


# Константы
REGISTRY_URL = "https://probpalata.gov.ru/deyatelnost/specuchyot/registry"
DATE_SELECTOR = ".page-inside__content__container > p:nth-child(2)"
DATA_DIR = get_data_dir()
CURRENT_FILE = DATA_DIR / "registry_current.csv"
LAST_UPDATE_FILE = DATA_DIR / "last_update.txt"

# Настройка логирования
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.StreamHandler(sys.stdout),
        logging.FileHandler(DATA_DIR / "gohran_check.log", encoding='utf-8')
    ]
)
logger = logging.getLogger(__name__)


def get_update_date() -> Optional[str]:
    """
    Получает дату обновления с сайта реестра.

    Returns:
        Строка с датой в формате DD.MM.YYYY или None при ошибке
    """
    try:
        logger.info(f"Получение даты обновления с {REGISTRY_URL}")

        with httpx.Client(timeout=30.0, follow_redirects=True) as client:
            response = client.get(REGISTRY_URL)
            response.raise_for_status()

        soup = BeautifulSoup(response.text, 'lxml')
        date_element = soup.select_one(DATE_SELECTOR)

        if not date_element:
            logger.error(f"Элемент с селектором {DATE_SELECTOR} не найден")
            return None

        # Извлекаем дату из текста "Дата обновления: 17.10.2025"
        date_text = date_element.get_text(strip=True)
        logger.info(f"Найден текст: {date_text}")

        match = re.search(r'(\d{2}\.\d{2}\.\d{4})', date_text)
        if match:
            date_str = match.group(1)
            logger.info(f"Извлечена дата: {date_str}")
            return date_str
        else:
            logger.error(f"Не удалось извлечь дату из текста: {date_text}")
            return None

    except httpx.HTTPError as e:
        logger.error(f"HTTP ошибка при получении страницы: {e}")
        return None
    except Exception as e:
        logger.error(f"Неожиданная ошибка при получении даты: {e}")
        return None


def get_last_saved_date() -> Optional[str]:
    """
    Читает последнюю сохраненную дату обновления из файла.

    Returns:
        Строка с датой или None если файл не существует
    """
    if LAST_UPDATE_FILE.exists():
        try:
            date_str = LAST_UPDATE_FILE.read_text(encoding='utf-8').strip()
            logger.info(f"Последняя сохраненная дата: {date_str}")
            return date_str
        except Exception as e:
            logger.error(f"Ошибка чтения файла с датой: {e}")
            return None
    else:
        logger.info("Файл с последней датой не найден")
        return None


def save_last_update_date(date_str: str) -> None:
    """
    Сохраняет дату последнего обновления в файл.

    Args:
        date_str: Дата в формате DD.MM.YYYY
    """
    try:
        LAST_UPDATE_FILE.write_text(date_str, encoding='utf-8')
        logger.info(f"Дата {date_str} сохранена в {LAST_UPDATE_FILE}")
    except Exception as e:
        logger.error(f"Ошибка сохранения даты: {e}")


def download_registry_file(date_str: str) -> bool:
    """
    Скачивает файл реестра по дате.

    Args:
        date_str: Дата в формате DD.MM.YYYY

    Returns:
        True если файл успешно скачан, False в противном случае
    """
    try:
        # Преобразуем дату из DD.MM.YYYY в DDMMYY для URL
        day, month, year = date_str.split('.')
        date_formatted = f"{day}{month}{year[2:]}"  # 171025

        file_url = f"https://probpalata.gov.ru/files/registry{date_formatted}.csv"
        logger.info(f"Скачивание файла: {file_url}")

        with httpx.Client(timeout=60.0, follow_redirects=True) as client:
            response = client.get(file_url)
            response.raise_for_status()

            # Проверяем что получили CSV (по заголовкам или содержимому)
            content_type = response.headers.get('content-type', '')
            logger.info(f"Content-Type: {content_type}")

            # Сохраняем файл
            CURRENT_FILE.write_bytes(response.content)
            file_size = len(response.content)
            logger.info(f"Файл успешно скачан: {CURRENT_FILE} ({file_size} байт)")

            return True

    except httpx.HTTPError as e:
        logger.error(f"HTTP ошибка при скачивании файла: {e}")
        return False
    except Exception as e:
        logger.error(f"Неожиданная ошибка при скачивании файла: {e}")
        return False


def main():
    """Основная функция скрипта."""
    logger.info("=" * 50)
    logger.info("Запуск скрипта проверки обновлений реестра")
    logger.info(f"Директория данных: {DATA_DIR}")
    logger.info("=" * 50)

    # Директория уже создана в get_data_dir(), но проверим ещё раз
    DATA_DIR.mkdir(parents=True, exist_ok=True)

    # Получаем текущую дату обновления с сайта
    current_date = get_update_date()
    if not current_date:
        logger.error("Не удалось получить дату обновления. Завершение.")
        sys.exit(1)

    # Получаем последнюю сохраненную дату
    last_date = get_last_saved_date()

    # Проверяем нужно ли обновление
    if last_date == current_date:
        logger.info(f"Обновлений нет. Текущая дата: {current_date}")
        sys.exit(0)

    logger.info(f"Обнаружено обновление! Старая дата: {last_date}, Новая дата: {current_date}")

    # Скачиваем новый файл
    if download_registry_file(current_date):
        # Сохраняем новую дату
        save_last_update_date(current_date)
        logger.info("Обновление успешно завершено!")
        sys.exit(0)
    else:
        logger.error("Не удалось скачать файл. Завершение.")
        sys.exit(1)


if __name__ == "__main__":
    main()
