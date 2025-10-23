@echo off
REM Build script for Windows executables
REM Создает standalone исполняемые файлы для Windows

echo ================================================
echo Building gohran-check for Windows
echo ================================================
echo.

REM Проверка наличия виртуального окружения
if not exist ".venv" (
    echo Error: Virtual environment not found!
    echo Please run: uv sync
    exit /b 1
)

REM Очистка предыдущих сборок
echo Cleaning previous builds...
if exist "build" rmdir /s /q build
if exist "dist" rmdir /s /q dist
if exist "*.spec" del /q *.spec

REM Сборка main.exe (gohran-check)
echo.
echo Building main executable (gohran-check.exe)...
uv run pyinstaller --onefile ^
    --name gohran-check ^
    --console ^
    --clean ^
    main.py

if %errorlevel% neq 0 (
    echo Error building gohran-check.exe
    exit /b 1
)

REM Сборка search.exe (gohran-search)
echo.
echo Building search executable (gohran-search.exe)...
uv run pyinstaller --onefile ^
    --name gohran-search ^
    --console ^
    --clean ^
    search.py

if %errorlevel% neq 0 (
    echo Error building gohran-search.exe
    exit /b 1
)

REM Создание директории для релиза
echo.
echo Creating release package...
if not exist "release\windows" mkdir release\windows

REM Копирование исполняемых файлов
copy dist\gohran-check.exe release\windows\
copy dist\gohran-search.exe release\windows\

REM Создание README для релиза
echo Creating release README...
(
echo # gohran-check - Windows Release
echo.
echo ## Установка
echo.
echo 1. Распакуйте архив в любую папку
echo 2. Создайте директорию `data` рядом с исполняемыми файлами
echo 3. Запустите из командной строки
echo.
echo ## Использование
echo.
echo ### Обновление реестра
echo ```
echo gohran-check.exe
echo ```
echo.
echo ### Поиск в реестре
echo ```
echo gohran-search.exe --name "ГОЗНАК"
echo gohran-search.exe --inn 7813252159
echo gohran-search.exe --inn 7813252159 --json
echo ```
echo.
echo ## Автоматический запуск
echo.
echo Используйте Task Scheduler для автоматического запуска gohran-check.exe
echo.
echo См. подробную документацию в docs/CRON_SETUP.md
) > release\windows\README.txt

REM Копирование документации
if not exist "release\windows\docs" mkdir release\windows\docs
xcopy /y /q docs\*.md release\windows\docs\

echo.
echo ================================================
echo Build completed successfully!
echo ================================================
echo.
echo Executables location: release\windows\
echo   - gohran-check.exe  (updates registry)
echo   - gohran-search.exe (searches in registry)
echo.
echo To create a distributable archive:
echo   powershell Compress-Archive -Path release\windows\* -DestinationPath gohran-check-windows.zip
echo.
