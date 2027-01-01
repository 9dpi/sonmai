@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

cd /d "%~dp0"

REM --- Sua loi Unicode cp1252 khi Python in tieng Viet ---
set PYTHONIOENCODING=utf-8
set PYTHONUTF8=1

set LOG_FILE=update-world-log.txt
if exist "%LOG_FILE%" del "%LOG_FILE%"

call :log "=== BAT DAU CAP NHAT THE GIOI SON MAI: %date% %time% ==="

REM --- 1. Kiem tra git ---
if not exist ".git" (
    call :log "[LOI] Khong phai git repo."
    goto :end_error
)

REM --- 2. Tim Python ---
set PYTHON_CMD=
for %%P in (python py python3) do (
    if not defined PYTHON_CMD (
        where %%P >nul 2>nul
        if not errorlevel 1 set PYTHON_CMD=%%P
    )
)
if not defined PYTHON_CMD (
    call :log "[LOI] Khong tim thay Python."
    goto :end_error
)
call :log "[1/4] Dung Python: %PYTHON_CMD%"

REM --- 3. Chay script cap nhat ---
call :log "[2/4] Dang chay scripts\update_world_lacquer.py..."
if not exist "scripts\update_world_lacquer.py" (
    call :log "[LOI] Khong tim thay scripts\update_world_lacquer.py"
    goto :end_error
)
%PYTHON_CMD% scripts\update_world_lacquer.py >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] Script cap nhat that bai. Xem log."
    goto :end_error
)

REM --- 4. Chay validator (neu co) ---
call :log "[3/4] Dang chay validator..."
if exist "scripts\validate.py" (
    %PYTHON_CMD% scripts\validate.py >> "%LOG_FILE%" 2>&1
    if errorlevel 1 (
        call :log "[LOI] validate.py that bai. Xem log."
        goto :end_error
    )
)

REM --- 5. Commit va Push ---
call :log "[4/4] Dang commit va push..."
git add -A >> "%LOG_FILE%" 2>&1

git diff --cached --quiet
if errorlevel 1 (
    git commit -m "chore: cap nhat du lieu the gioi son mai (%date%)" >> "%LOG_FILE%" 2>&1
    git push origin main >> "%LOG_FILE%" 2>&1
    if errorlevel 1 (
        call :log "[LOI] Push that bai. Kiem tra ket noi hoac quyen GitHub."
        goto :end_error
    )
    call :log "  -> Da commit va push thanh cong len 9dpi/sonmai!"
) else (
    call :log "  -> Khong co du lieu moi de commit."
)

call :log "=== HOAN TAT ==="
goto :end_ok

:end_ok
echo.
echo ============================================
echo  THANH CONG! Nhan phim bat ky de dong...
echo ============================================
pause >nul
exit /b 0

:end_error
echo.
echo ============================================
echo  CO LOI! Xem file %LOG_FILE%
echo ============================================
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
pause
exit /b 1

:log
echo %~1
echo %~1 >> "%LOG_FILE%"
exit /b 0