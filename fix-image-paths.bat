@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

set LOG_FILE=fix-images-log.txt
if exist "%LOG_FILE%" del "%LOG_FILE%"

call :log "=== Bat dau: %date% %time% ==="
call :log "Thu muc: %cd%"
call :log ""

if not exist ".git" (
    call :log "[LOI] Khong phai git repo."
    goto :end_error
)

if not exist "fix-image-paths.ps1" (
    call :log "[LOI] Khong tim thay fix-image-paths.ps1."
    goto :end_error
)

echo.
echo ============================================
echo  Sap sua TAT CA file .md trong repo.
echo ============================================
echo.
set /p CONFIRM=Ban co chac khong? (y/N): 
if /i not "%CONFIRM%"=="y" (
    call :log "[INFO] Da huy."
    goto :end_ok
)

call :log "[1/3] Dang backup..."
git add -A >> "%LOG_FILE%" 2>&1
git commit -m "backup: truoc khi sua duong dan anh" >> "%LOG_FILE%" 2>&1
if errorlevel 1 call :log "[INFO] Khong co thay doi de backup."

call :log ""
call :log "[2/3] Dang sua duong dan anh..."
powershell -NoProfile -ExecutionPolicy Bypass -File "fix-image-paths.ps1" >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] PowerShell that bai."
    goto :end_error
)

call :log ""
call :log "[3/3] Dang kiem tra ket qua..."
git diff --stat >> "%LOG_FILE%" 2>&1

call :log ""
call :log "=== XONG! ==="
goto :end_ok

:end_ok
echo.
echo ============================================
echo  XONG! Log: %LOG_FILE%
echo ============================================
echo.
if exist "%LOG_FILE%" (
    start "" notepad "%LOG_FILE%"
) else (
    echo [CANH BAO] Khong tim thay file log.
)
echo Nhan phim bat ky de dong...
pause >nul
endlocal
exit /b 0

:end_error
echo.
echo ============================================
echo  CO LOI! Log: %LOG_FILE%
echo ============================================
echo.
if exist "%LOG_FILE%" (
    start "" notepad "%LOG_FILE%"
) else (
    echo [CANH BAO] Khong tim thay file log.
)
echo Nhan phim bat ky de dong...
pause >nul
endlocal
exit /b 1

:log
echo %~1
echo %~1 >> "%LOG_FILE%"
exit /b 0