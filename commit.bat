@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================
REM  Push code len repo 9dpi/sonmai
REM  Ghi log ra file + giu cua so mo
REM ============================================

REM --- Cau hinh ---
set REPO_URL=https://github.com/9dpi/sonmai.git
set BRANCH=main
set COMMIT_MSG=feat: cap nhat kho son mai voi cau truc moi
set LOG_FILE=push-log.txt

REM --- Ghi log: xoa log cu, bat dau ghi ---
if exist "%LOG_FILE%" del "%LOG_FILE%"
call :log "=== Bat dau: %date% %time% ==="
call :log "Repo: %REPO_URL%"
call :log "Branch: %BRANCH%"
call :log ""

REM --- Kiem tra git ---
where git >nul 2>nul
if errorlevel 1 (
    call :log "[LOI] Khong tim thay git."
    goto :end_error
)

REM --- Kiem tra dang o trong repo ---
if not exist ".git" (
    call :log "[LOI] Thu muc hien tai khong phai git repo."
    goto :end_error
)

REM --- Kiem tra remote ---
git remote get-url origin >nul 2>nul
if errorlevel 1 (
    call :log "[INFO] Chua co remote origin, dang them..."
    git remote add origin %REPO_URL% >> "%LOG_FILE%" 2>&1
) else (
    call :log "[INFO] Da co remote origin, cap nhat URL..."
    git remote set-url origin %REPO_URL% >> "%LOG_FILE%" 2>&1
)

REM --- Hoi xac nhan ---
echo.
echo ============================================
echo  Sap push len: %REPO_URL%
echo  Branch: %BRANCH%
echo  Che do: GHI DE file da co (force push)
echo ============================================
echo.
set /p CONFIRM=Ban co chac khong? (y/N): 
if /i not "%CONFIRM%"=="y" (
    call :log "[INFO] Da huy boi nguoi dung."
    goto :end_ok
)

REM --- Add + commit ---
call :log ""
call :log "[1/3] Dang add file..."
git add -A >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] git add that bai."
    goto :end_error
)

call :log "[2/3] Dang commit..."
git commit -m "%COMMIT_MSG%" >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[INFO] Khong co thay doi de commit (hoac commit that bai)."
    call :log "[INFO] Tiep tuc push..."
)

REM --- Push (force) ---
call :log "[3/3] Dang push (force)..."
git push -u origin %BRANCH% --force >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log ""
    call :log "[LOI] Push that bai."
    call :log "Kiem tra:"
    call :log "  - Da dang nhap GitHub chua?"
    call :log "  - Co quyen ghi vao repo khong?"
    call :log "  - Branch %BRANCH% co ton tai khong?"
    goto :end_error
)

call :log ""
call :log "=== XONG! Da push len %REPO_URL% ==="
goto :end_ok

REM ============================================
REM  Ket thuc
REM ============================================
:end_ok
echo.
echo ============================================
echo  XONG! Xem log trong: %LOG_FILE%
echo ============================================
echo.
REM Mo log bang notepad (neu muon)
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
pause
endlocal
exit /b 0

:end_error
echo.
echo ============================================
echo  CO LOI! Xem log trong: %LOG_FILE%
echo ============================================
echo.
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
pause
endlocal
exit /b 1

REM ============================================
REM  Ham ghi log
REM ============================================
:log
echo %~1
echo %~1 >> "%LOG_FILE%"
exit /b 0