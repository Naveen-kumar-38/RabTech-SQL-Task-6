@echo off
setlocal

set "PG_BIN=D:\PostgreSQL\bin"
set "DB_USER=postgres"
set "DB_HOST=localhost"
set "DB_PORT=5432"
set "RESTORE_DB=rabtech_week6_restore"
set "PGPASSFILE=%APPDATA%\postgresql\pgpass.conf"

REM Supply backup file path as an argument
if "%~1"=="" (
    echo Usage: restore_database.bat "path-to-backup-file"
    exit /b 1
)

set "BACKUP_FILE=%~1"

if not exist "%BACKUP_FILE%" (
    echo ERROR: Backup file not found.
    exit /b 1
)

REM Create a separate database for recovery testing
"%PG_BIN%\createdb.exe" -h %DB_HOST% -p %DB_PORT% -U %DB_USER% %RESTORE_DB%

if errorlevel 1 (
    echo ERROR: Could not create restore database.
    echo Check whether %RESTORE_DB% already exists.
    exit /b 1
)

REM Restore the backup
"%PG_BIN%\pg_restore.exe" -h %DB_HOST% -p %DB_PORT% -U %DB_USER% -d %RESTORE_DB% --no-owner --no-privileges "%BACKUP_FILE%"

if errorlevel 1 (
    echo ERROR: Restore failed.
    exit /b 1
)

echo SUCCESS: Database restored to %RESTORE_DB%.

endlocal