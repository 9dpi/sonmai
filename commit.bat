@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

cd /d "%~dp0"
set LOG_FILE=commit-log.txt
if exist "%LOG_FILE%" del "%LOG_FILE%"

call :log "=== BAT DAU: %date% %time% ==="

REM --- 1. Tao thu muc va file placeholder con thieu ---
call :log "[1/4] Tao file placeholder..."
for %%D in (
    "images\patterns\son-mai"
    "images\patterns\ky-thuat"
    "images\patterns\lang-nghe"
    "images\patterns\nghe-nhan"
    "images\patterns\tac-pham"
) do (
    if not exist "%%~D" mkdir "%%~D"
    if not exist "%%~D\README.md" (
        echo # Thu muc %%~nxD > "%%~D\README.md"
        call :log "  + Tao: %%~D\README.md"
    )
)

REM Tao anh placeholder 1x1 pixel (luon ghi de neu file cu bi rong 0 byte)
set JPG_B64=/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAABAAEBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAACf/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAD8AVN//2Q==
for %%F in (
    "images\patterns\son-mai\son-mai-mai-lo-lop-01.jpg"
    "images\patterns\son-mai\son-mai-mai-lo-lop-02.jpg"
    "images\patterns\son-mai\son-mai-mai-lo-lop-51.jpg"
) do (
    if not exist "%%~F" (
        powershell -NoProfile -Command "[IO.File]::WriteAllBytes('%%~fF', [Convert]::FromBase64String('%JPG_B64%'))"
        call :log "  + Tao anh: %%~F"
    )
)

REM --- 2. Go chan khoi .gitignore (neu co) ---
call :log "[2/4] Kiem tra .gitignore..."
if exist ".gitignore" (
    findstr /v /i "images patterns *.jpg *.md" .gitignore > .gitignore.tmp
    move /y .gitignore.tmp .gitignore >nul
)

REM --- 3. Chay Validator ---
call :log "[3/4] Chay validator..."
python scripts\validate.py >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] validate.py that bai! Xem log."
    goto :end_error
)
python scripts\validate_tokens.py >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] validate_tokens.py that bai! Xem log."
    goto :end_error
)
call :log "  -> Validator OK"

REM --- 4. Add, Commit, Push ---
call :log "[4/4] Dang commit va push..."
REM Dung -f de ep add cac file images/ ke ca neu truoc do bi ignore
git add -A -f images/ >> "%LOG_FILE%" 2>&1
git add -A >> "%LOG_FILE%" 2>&1

git diff --cached --quiet
if errorlevel 1 (
    git commit -m "fix: bo sung placeholder images va sua loi validator" >> "%LOG_FILE%" 2>&1
    git push >> "%LOG_FILE%" 2>&1
    if errorlevel 1 (
        call :log "[LOI] Push that bai. Kiem tra ket noi hoac quyen GitHub."
        goto :end_error
    )
    call :log "  -> Da commit va push thanh cong!"
) else (
    call :log "  -> Khong co thay doi moi de commit."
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
start "" notepad "%LOG_FILE%"
pause
exit /b 1

:log
echo %~1
echo %~1 >> "%LOG_FILE%"
exit /b 0