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
call :log "[1/5] Dung Python: %PYTHON_CMD%"

REM --- 2b. Dem so hien vat TRUOC khi cap nhat ---
set TOTAL_BEFORE=0
for /f "usebackq delims=" %%A in (`%PYTHON_CMD% -c "import json,pathlib; p=pathlib.Path('data/world-lacquer.json'); print(json.loads(p.read_text(encoding='utf-8')).get('total',0) if p.exists() else 0)" 2^>nul`) do set TOTAL_BEFORE=%%A
call :log "[2/5] Tong hien vat truoc khi cap nhat: !TOTAL_BEFORE!"

REM --- 3. Chay script cap nhat ---
call :log "[3/5] Dang chay scripts\update_world_lacquer.py..."
if not exist "scripts\update_world_lacquer.py" (
    call :log "[LOI] Khong tim thay scripts\update_world_lacquer.py"
    goto :end_error
)
%PYTHON_CMD% scripts\update_world_lacquer.py > "%LOG_FILE%.tmp" 2>&1
set SCRIPT_RC=%errorlevel%
type "%LOG_FILE%.tmp" >> "%LOG_FILE%"
type "%LOG_FILE%.tmp"
del "%LOG_FILE%.tmp" >nul 2>&1

if not "%SCRIPT_RC%"=="0" (
    call :log "[LOI] Script cap nhat that bai (exit code %SCRIPT_RC%). Xem log."
    goto :end_error
)

REM --- 3b. Dem so hien vat SAU khi cap nhat ---
set TOTAL_AFTER=0
for /f "usebackq delims=" %%A in (`%PYTHON_CMD% -c "import json,pathlib; p=pathlib.Path('data/world-lacquer.json'); d=json.loads(p.read_text(encoding='utf-8')); print(d.get('total',0)); print(d.get('newThisRun',0))" 2^>nul`) do (
    if "!TOTAL_AFTER!"=="0" (
        set TOTAL_AFTER=%%A
    ) else (
        set NEW_THIS_RUN=%%A
    )
)
if not defined NEW_THIS_RUN set NEW_THIS_RUN=0

set /a DELTA=TOTAL_AFTER-TOTAL_BEFORE

call :log ""
call :log "================ THONG KE CAP NHAT ================"
call :log "  Truoc khi chay : !TOTAL_BEFORE! hien vat"
call :log "  Sau khi chay   : !TOTAL_AFTER! hien vat"
call :log "  Chenh lech     : !DELTA! hien vat moi"
call :log "  newThisRun     : !NEW_THIS_RUN! (theo script)"
call :log "==================================================="
call :log ""

REM --- 4. Chay validator (neu co) ---
call :log "[4/5] Dang chay validator..."
if exist "scripts\validate.py" (
    %PYTHON_CMD% scripts\validate.py >> "%LOG_FILE%" 2>&1
    if errorlevel 1 (
        call :log "[LOI] validate.py that bai. Xem log."
        goto :end_error
    )
)

REM --- 5. Commit va Push ---
call :log "[5/5] Dang commit va push..."
git add -A >> "%LOG_FILE%" 2>&1

git diff --cached --quiet
if errorlevel 1 (
    git commit -m "chore: cap nhat the gioi son mai (+!DELTA! hien vat, tong !TOTAL_AFTER!)" >> "%LOG_FILE%" 2>&1
    git push origin main >> "%LOG_FILE%" 2>&1
    if errorlevel 1 (
        call :log "[LOI] Push that bai. Kiem tra ket noi hoac quyen GitHub."
        goto :end_error
    )
    call :log "  -> Da commit va push thanh cong (+!DELTA! hien vat, tong !TOTAL_AFTER!)"
) else (
    call :log "  -> Khong co du lieu moi de commit (!DELTA! hien vat moi)."
)

call :log "=== HOAN TAT ==="
goto :end_ok

:end_ok
echo.
echo ============================================
echo  THANH CONG!
echo  +!DELTA! hien vat moi  |  Tong: !TOTAL_AFTER!
echo  Log: %LOG_FILE%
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