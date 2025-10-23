#!/usr/bin/env python3
"""
Модуль для поиска информации в реестре.
Поддерживает поиск по названию организации и ИНН.
"""

import csv
import sys
import os
import json
from pathlib import Path
from typing import List, Dict, Optional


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

    return data_dir


# Константы
DATA_DIR = get_data_dir()
CURRENT_FILE = DATA_DIR / "registry_current.csv"

# Индексы колонок в CSV
COL_NAME = 0
COL_SPEC_NUMBER = 1
COL_REGISTER_DATE = 2
COL_INN = 3
COL_OKVED = 4


def read_registry() -> List[Dict[str, str]]:
    """
    Читает CSV файл реестра и возвращает список словарей.

    Returns:
        Список словарей с данными организаций

    Raises:
        FileNotFoundError: если файл реестра не найден
        Exception: при других ошибках чтения
    """
    if not CURRENT_FILE.exists():
        raise FileNotFoundError(
            f"Файл реестра не найден: {CURRENT_FILE}\n"
            f"Запустите сначала gohran-check для скачивания реестра"
        )

    organizations = []

    try:
        with open(CURRENT_FILE, 'r', encoding='utf-8-sig') as f:
            reader = csv.reader(f)

            # Пропускаем заголовок
            header = next(reader)

            for row in reader:
                if len(row) >= 5:
                    org = {
                        'name': row[COL_NAME].strip(),
                        'spec_number': row[COL_SPEC_NUMBER].strip(),
                        'register_date': row[COL_REGISTER_DATE].strip(),
                        'inn': row[COL_INN].strip(),
                        'okved': row[COL_OKVED].strip()
                    }
                    organizations.append(org)

    except Exception as e:
        raise Exception(f"Ошибка чтения файла реестра: {e}")

    return organizations


def search_by_name(query: str) -> List[Dict[str, str]]:
    """
    Поиск организаций по названию (частичное совпадение, без учета регистра).

    Args:
        query: Строка для поиска в названии организации

    Returns:
        Список найденных организаций
    """
    organizations = read_registry()
    query_lower = query.lower()

    results = [
        org for org in organizations
        if query_lower in org['name'].lower()
    ]

    return results


def search_by_inn(inn: str) -> Optional[Dict[str, str]]:
    """
    Поиск организации по ИНН (точное совпадение).

    Args:
        inn: ИНН для поиска

    Returns:
        Словарь с данными организации или None если не найдено
    """
    organizations = read_registry()
    inn_clean = inn.strip()

    for org in organizations:
        if org['inn'] == inn_clean:
            return org

    return None


def format_organization(org: Dict[str, str], detailed: bool = True) -> str:
    """
    Форматирует данные организации для вывода.

    Args:
        org: Словарь с данными организации
        detailed: Показывать подробную информацию

    Returns:
        Отформатированная строка
    """
    if detailed:
        return f"""
{'=' * 80}
Наименование:     {org['name']}
Номер спецучета:  {org['spec_number']}
Дата постановки:  {org['register_date']}
ИНН:              {org['inn']}
Коды ОКВЭД:       {org['okved']}
{'=' * 80}
"""
    else:
        return f"{org['name']} (ИНН: {org['inn']})"


def print_search_results(results: List[Dict[str, str]], query: str, search_type: str, json_output: bool = False):
    """
    Выводит результаты поиска в консоль или JSON.

    Args:
        results: Список найденных организаций
        query: Поисковый запрос
        search_type: Тип поиска ('name' или 'inn')
        json_output: Выводить результаты в формате JSON
    """
    if json_output:
        # JSON вывод
        output = {
            "query": query,
            "search_type": search_type,
            "total_count": len(results),
            "results": results
        }
        print(json.dumps(output, ensure_ascii=False, indent=2))
        return

    # Обычный текстовый вывод
    if not results:
        print(f"\nОрганизации не найдены по запросу: {query}")
        return

    if len(results) == 1:
        print(f"\nНайдена 1 организация:")
        print(format_organization(results[0], detailed=True))
    else:
        print(f"\nНайдено организаций: {len(results)}")

        # Если результатов много, показываем краткий список
        if len(results) <= 10:
            for org in results:
                print(format_organization(org, detailed=True))
        else:
            print("\nПоказаны первые 10 результатов (краткий вид):")
            for org in results[:10]:
                print(f"  - {format_organization(org, detailed=False)}")
            print(f"\n... и еще {len(results) - 10} организаций")
            print("Уточните запрос для более точных результатов")


def main():
    """
    Точка входа для CLI поиска.
    Использует аргументы командной строки.
    """
    import argparse

    parser = argparse.ArgumentParser(
        description='Поиск организаций в реестре Пробирной палаты',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Примеры использования:

  # Поиск по названию
  uv run python search.py --name "ГОЗНАК"
  uv run python search.py -n "ювелир"

  # Поиск по ИНН
  uv run python search.py --inn 7813252159
  uv run python search.py -i 7813252159

  # Вывод в JSON формате
  uv run python search.py -n "ГОЗНАК" --json
  uv run python search.py -i 7813252159 --json
        """
    )

    search_group = parser.add_mutually_exclusive_group(required=True)
    search_group.add_argument(
        '-n', '--name',
        type=str,
        help='Поиск по названию организации (частичное совпадение)'
    )
    search_group.add_argument(
        '-i', '--inn',
        type=str,
        help='Поиск по ИНН (точное совпадение)'
    )

    parser.add_argument(
        '--json',
        action='store_true',
        help='Вывод результатов в формате JSON'
    )

    args = parser.parse_args()

    try:
        if args.name:
            results = search_by_name(args.name)
            print_search_results(results, args.name, 'name', json_output=args.json)

        elif args.inn:
            result = search_by_inn(args.inn)
            if result:
                print_search_results([result], args.inn, 'inn', json_output=args.json)
            else:
                if args.json:
                    # JSON вывод для пустого результата
                    output = {
                        "query": args.inn,
                        "search_type": "inn",
                        "total_count": 0,
                        "results": [],
                        "error": "Организация не найдена"
                    }
                    print(json.dumps(output, ensure_ascii=False, indent=2))
                else:
                    print(f"\nОрганизация с ИНН {args.inn} не найдена")

    except FileNotFoundError as e:
        if args.json:
            error_output = {"error": str(e)}
            print(json.dumps(error_output, ensure_ascii=False, indent=2), file=sys.stderr)
        else:
            print(f"\nОшибка: {e}", file=sys.stderr)
        sys.exit(1)

    except Exception as e:
        if args.json:
            error_output = {"error": f"Неожиданная ошибка: {str(e)}"}
            print(json.dumps(error_output, ensure_ascii=False, indent=2), file=sys.stderr)
        else:
            print(f"\nНеожиданная ошибка: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
