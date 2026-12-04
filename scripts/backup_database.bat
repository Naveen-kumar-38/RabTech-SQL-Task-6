@echo off
setlocal

REM PostgreSQL configuration
set "PG_BIN=D:\PostgreSQL\bin"
set "DB_NAME=rabtech_week6"
set "DB_USER=postgres"
set "DB_HOST=localhost"
set "DB_PORT=5432"

REM Backup destination
set "BACKUP_DIR=D:\Projects\RabTech Academy Internship\Task_6\backups"

REM Use PostgreSQL password file for automation
set "PGPASSFILE=%APPDATA%\postgresql\pgpass.conf"

REM Check PostgreSQL utility
if not exist "%PG_BIN%\pg_dump.exe" (
    echo ERROR: pg_dump.exe not found.
    exit /b 1
)

REM Create backup directory if necessary
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

REM Generate timestamp
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%i"

set "BACKUP_FILE=%BACKUP_DIR%\rabtech_week6_%STAMP%.backup"

REM Create compressed custom-format backup
"%PG_BIN%\pg_dump.exe" -h %DB_HOST% -p %DB_PORT% -U %DB_USER% -d %DB_NAME% -F c -f "%BACKUP_FILE%"

if errorlevel 1 (
    echo ERROR: Database backup failed.
    exit /b 1
)

echo SUCCESS: Backup created.
echo File: %BACKUP_FILE%

REM Delete backups older than 30 days
powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%BACKUP_DIR%' -Filter '*.backup' | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-30) } | Remove-Item -Force"

echo Old backups cleanup completed.

endlocal