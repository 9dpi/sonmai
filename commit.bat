@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================
REM  Push code len repo 9dpi/sonmai
REM  Ghi de file da co (force push)
REM ============================================

REM --- Cau hinh ---
set REPO_URL=https://github.com/9dpi/sonmai.git
set BRANCH=main
set COMMIT_MSG=feat: cap nhat kho son mai voi cau truc moi

REM --- Kiem tra git ---
where git >nul 2>nul
if errorlevel 1 (
    echo [LOI] Khong tim thay git. Cai git truoc: https://git-scm.com
    pause
    exit /b 1
)

REM --- Kiem tra dang o trong repo ---
if not exist ".git" (
    echo [LOI] Thu muc hien tai khong phai git repo.
    echo Chay file nay trong thu muc code moi.
    pause
    exit /b 1
)

REM --- Kiem tra remote ---
git remote get-url origin >nul 2>nul
if errorlevel 1 (
    echo [INFO] Chua co remote origin, dang them...
    git remote add origin %REPO_URL%
) else (
    echo [INFO] Da co remote origin, cap nhat URL...
    git remote set-url origin %REPO_URL%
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
    echo [INFO] Da huy.
    pause
    exit /b 0
)

REM --- Add + commit ---
echo.
echo [1/3] Dang add file...
git add -A
if errorlevel 1 (
    echo [LOI] git add that bai.
    pause
    exit /b 1
)

echo [2/3] Dang commit...
git commit -m "%COMMIT_MSG%"
if errorlevel 1 (
    echo [INFO] Khong co thay doi de commit (hoac commit that bai).
    echo [INFO] Tiep tuc push...
)

REM --- Push (force) ---
echo [3/3] Dang push (force)...
git push -u origin %BRANCH% --force
if errorlevel 1 (
    echo.
    echo [LOI] Push that bai.
    echo Kiem tra:
    echo   - Da dang nhap GitHub chua? (git config --global user.name/email)
    echo   - Co quyen ghi vao repo khong?
    echo   - Branch %BRANCH% co ton tai khong?
    pause
    exit /b 1
)

echo.
echo ============================================
echo  XONG! Da push len %REPO_URL%
echo ============================================
pause
endlocal