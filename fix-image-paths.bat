@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================
REM  Sua duong dan anh tuyen doi -> tuong doi
REM  Chay trong thu muc goc repo (noi co .git)
REM ============================================

set LOG_FILE=fix-images-log.txt
if exist "%LOG_FILE%" del "%LOG_FILE%"

call :log "=== Bat dau: %date% %time% ==="
call :log "Thu muc: %cd%"
call :log ""

REM --- Kiem tra dang o trong repo ---
if not exist ".git" (
    call :log "[LOI] Khong phai git repo. Chay file nay trong thu muc goc repo."
    goto :end_error
)

REM --- Hoi xac nhan ---
echo.
echo ============================================
echo  Sap sua TAT CA file .md trong repo:
echo  - Duong dan anh bat dau bang /  ->  tuong doi
echo  - Se SUA THAT (khong phai chay thu)
echo ============================================
echo.
set /p CONFIRM=Ban co chac khong? (y/N): 
if /i not "%CONFIRM%"=="y" (
    call :log "[INFO] Da huy."
    goto :end_ok
)

REM --- Backup truoc khi sua ---
call :log "[1/3] Dang backup..."
if not exist ".git" (
    call :log "[LOI] Khong co .git, khong the backup tu dong."
    goto :end_error
)
git add -A >> "%LOG_FILE%" 2>&1
git commit -m "backup: truoc khi sua duong dan anh" >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[INFO] Khong co thay doi de backup (hoac commit that bai)."
    call :log "[INFO] Tiep tuc..."
)

REM --- Goi PowerShell de sua ---
call :log ""
call :log "[2/3] Dang sua duong dan anh..."
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$root = (Get-Location).Path;" ^
  "$files = Get-ChildItem -Path $root -Recurse -Filter *.md -File | Where-Object { $_.FullName -notmatch '\\(\.git|node_modules|\.venv|venv)\\' };" ^
  "Write-Host ('Tim thay ' + $files.Count + ' file .md');" ^
  "$total = 0;" ^
  "foreach ($f in $files) {" ^
  "  $text = Get-Content -Raw -Encoding UTF8 $f.FullName;" ^
  "  $orig = $text;" ^
  "  $dir = $f.DirectoryName;" ^
  "  $text = [regex]::Replace($text, '(!\[[^\]]*\]\()(/[^)\s]+)(\))', { param($m) $alt=$m.Groups[1].Value; $p=$m.Groups[2].Value; $close=$m.Groups[3].Value; $target=Join-Path $root $p.TrimStart('/'); $rel=[System.IO.Path]::GetRelativePath($dir,$target) -replace '\\','/'; $new=$alt+$rel+$close; if($rel -ne $p){ Write-Host ('  ' + $f.Name + ': ' + $p + ' -> ' + $rel); $script:total++ }; return $new });" ^
  "  $text = [regex]::Replace($text, '(<img[^>]*\ssrc=\") (/[^\"\s]+) (\")', { param($m) $pre=$m.Groups[1].Value; $p=$m.Groups[2].Value; $post=$m.Groups[3].Value; $target=Join-Path $root $p.TrimStart('/'); $rel=[System.IO.Path]::GetRelativePath($dir,$target) -replace '\\','/'; $new=$pre+$rel+$post; if($rel -ne $p){ Write-Host ('  ' + $f.Name + ': ' + $p + ' -> ' + $rel); $script:total++ }; return $new });" ^
  "  if ($text -ne $orig) { [System.IO.File]::WriteAllText($f.FullName, $text, [System.Text.UTF8Encoding]::new($false)) };" ^
  "}" ^
  "Write-Host ('Tong cong: ' + $total + ' thay doi')" >> "%LOG_FILE%" 2>&1

if errorlevel 1 (
    call :log "[LOI] PowerShell that bai. Xem log."
    goto :end_error
)

REM --- Kiem tra ket qua ---
call :log ""
call :log "[3/3] Dang kiem tra ket qua..."
git diff --stat >> "%LOG_FILE%" 2>&1

call :log ""
call :log "=== XONG! Xem log trong: %LOG_FILE% ==="
goto :end_ok

:end_ok
echo.
echo ============================================
echo  XONG! Xem log: %LOG_FILE%
echo ============================================
echo.
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
pause
endlocal
exit /b 0

:end_error
echo.
echo ============================================
echo  CO LOI! Xem log: %LOG_FILE%
echo ============================================
echo.
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
pause
endlocal
exit /b 1

:log
echo %~1
echo %~1 >> "%LOG_FILE%"
exit /b 0