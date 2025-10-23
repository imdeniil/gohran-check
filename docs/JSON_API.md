# JSON API документация

## Обзор

Модуль поиска `search.py` поддерживает вывод результатов в формате JSON для программной интеграции с другими системами.

## Использование

Добавьте флаг `--json` к любой команде поиска:

```bash
uv run python search.py --name "ГОЗНАК" --json
uv run python search.py --inn 7813252159 --json
```

## Формат ответа

### Успешный поиск (один результат)

```json
{
  "query": "7813252159",
  "search_type": "inn",
  "total_count": 1,
  "results": [
    {
      "name": "АО \"ГОЗНАК\"",
      "spec_number": "ЮЛ7803007678",
      "register_date": "15.03.2021",
      "inn": "7813252159",
      "okved": "24.41, 26.52, 32.12, ..."
    }
  ]
}
```

### Успешный поиск (несколько результатов)

```json
{
  "query": "ювелир",
  "search_type": "name",
  "total_count": 241,
  "results": [
    {
      "name": "ООО \"Ювелирный завод\"",
      "spec_number": "ЮЛ1234567890",
      "register_date": "01.01.2020",
      "inn": "1234567890",
      "okved": "32.12, ..."
    },
    {
      "name": "ИП Ювелиров",
      "spec_number": "ИП9876543210",
      "register_date": "15.05.2019",
      "inn": "9876543210",
      "okved": "32.12, 47.77, ..."
    }
  ]
}
```

### Ничего не найдено

```json
{
  "query": "9999999999",
  "search_type": "inn",
  "total_count": 0,
  "results": [],
  "error": "Организация не найдена"
}
```

### Ошибка выполнения

```json
{
  "error": "Файл реестра не найден: /path/to/registry_current.csv\nЗапустите сначала: uv run python main.py"
}
```

## Структура полей

### Корневой объект

| Поле | Тип | Описание |
|------|-----|----------|
| `query` | string | Поисковый запрос |
| `search_type` | string | Тип поиска: "name" или "inn" |
| `total_count` | integer | Общее количество найденных результатов |
| `results` | array | Массив объектов организаций |
| `error` | string | Сообщение об ошибке (только при ошибках) |

### Объект организации

| Поле | Тип | Описание |
|------|-----|----------|
| `name` | string | Наименование организации |
| `spec_number` | string | Номер спецучета |
| `register_date` | string | Дата постановки на специальный учет (DD.MM.YYYY) |
| `inn` | string | ИНН юридического лица или ИП |
| `okved` | string | Коды ОКВЭД через запятую |

## Сохранение в файл

### Windows (PowerShell)

```powershell
# Сохранение результатов в файл
uv run python search.py -n "ювелир" --json | Out-File -Encoding UTF8 results.json

# Обработка результатов в PowerShell
$data = Get-Content results.json | ConvertFrom-Json
Write-Host "Найдено: $($data.total_count) организаций"
```

### Linux/macOS (Bash)

```bash
# Сохранение результатов в файл
uv run python search.py -n "ювелир" --json > results.json

# Обработка с помощью jq
cat results.json | jq '.total_count'
cat results.json | jq '.results[0].name'
```

## Примеры интеграции

### Python

```python
import subprocess
import json

# Выполнение поиска
result = subprocess.run(
    ["uv", "run", "python", "search.py", "-i", "7813252159", "--json"],
    capture_output=True,
    text=True
)

# Парсинг JSON
data = json.loads(result.stdout)

if data["total_count"] > 0:
    org = data["results"][0]
    print(f"Найдена: {org['name']}")
    print(f"ИНН: {org['inn']}")
else:
    print("Организация не найдена")
```

### Node.js

```javascript
const { execSync } = require('child_process');

// Выполнение поиска
const output = execSync('uv run python search.py -i 7813252159 --json', {
  encoding: 'utf-8'
});

// Парсинг JSON
const data = JSON.parse(output);

if (data.total_count > 0) {
  const org = data.results[0];
  console.log(`Найдена: ${org.name}`);
  console.log(`ИНН: ${org.inn}`);
} else {
  console.log('Организация не найдена');
}
```

### cURL и jq (для API интеграции)

```bash
# Если search.py запущен как HTTP сервис, можно использовать curl
# Пример локальной обработки:

# Получить количество результатов
uv run python search.py -n "ювелир" --json | jq '.total_count'

# Получить список ИНН
uv run python search.py -n "ювелир" --json | jq '.results[].inn'

# Получить первые 5 организаций
uv run python search.py -n "ювелир" --json | jq '.results[:5]'
```

## Обработка ошибок

При использовании JSON API проверяйте:

1. **Код возврата процесса** - `0` при успехе, `1` при ошибке
2. **Наличие поля `error`** в JSON - указывает на ошибку
3. **Поле `total_count`** - для проверки наличия результатов

```python
import subprocess
import json
import sys

try:
    result = subprocess.run(
        ["uv", "run", "python", "search.py", "-i", "7813252159", "--json"],
        capture_output=True,
        text=True,
        check=False  # Не выбрасывать исключение при ненулевом коде
    )

    data = json.loads(result.stdout if result.returncode == 0 else result.stderr)

    if "error" in data:
        print(f"Ошибка: {data['error']}", file=sys.stderr)
        sys.exit(1)

    # Обработка результатов
    print(f"Найдено: {data['total_count']}")

except json.JSONDecodeError as e:
    print(f"Ошибка парсинга JSON: {e}", file=sys.stderr)
    sys.exit(1)
```

## Кодировка

- JSON всегда выводится в UTF-8
- Используется `ensure_ascii=False` для корректного отображения кириллицы
- При сохранении в файл в Windows используйте UTF-8 кодировку

## Ограничения

- JSON вывод всегда включает **все** найденные результаты (без пагинации)
- Для больших наборов результатов рекомендуется фильтровать после получения
- Размер JSON зависит от количества найденных организаций

## См. также

- [README.md](../README.md) - основная документация
- [TECH.md](TECH.md) - технические детали реализации
