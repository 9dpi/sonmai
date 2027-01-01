@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

set LOG_FILE=fix-all-log.txt
if exist "%LOG_FILE%" del "%LOG_FILE%"

call :log "=== Bat dau: %date% %time% ==="
call :log "Thu muc: %cd%"
call :log ""

if not exist ".git" (
    call :log "[LOI] Khong phai git repo."
    goto :end_error
)

REM --- Tim Python ---
call :log "[1/5] Tim Python..."
set PYTHON_CMD=
for %%P in (python py python3) do (
    if not defined PYTHON_CMD (
        where %%P >nul 2>nul
        if not errorlevel 1 (
            %%P --version >> "%LOG_FILE%" 2>&1
            if not errorlevel 1 set PYTHON_CMD=%%P
        )
    )
)
if not defined PYTHON_CMD (
    call :log "[LOI] Khong tim thay Python. Cai Python hoac bat App Execution Alias."
    goto :end_error
)
call :log "Dung Python: %PYTHON_CMD%"

REM --- Tao thu muc va file con thieu ---
call :log ""
call :log "[2/5] Tao thu muc va file con thieu..."
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$root=(Get-Location).Path;" ^
  "$dirs=@('images\patterns\son-mai','images\patterns\ky-thuat','images\patterns\lang-nghe','images\patterns\nghe-nhan','images\patterns\tac-pham','images\swatches');" ^
  "foreach($d in $dirs){if(-not(Test-Path $d)){New-Item -ItemType Directory -Path $d -Force|Out-Null; Write-Host ('Tao thu muc: '+$d)}};" ^
  "$jpgBase64='/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAABAAEBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAACf/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAD8AVN//2Q==';" ^
  "$jpgBytes=[Convert]::FromBase64String($jpgBase64);" ^
  "$imgs=@('images\patterns\son-mai\son-mai-mai-lo-lop-01.jpg','images\patterns\son-mai\son-mai-mai-lo-lop-02.jpg','images\patterns\son-mai\son-mai-mai-lo-lop-51.jpg');" ^
  "foreach($i in $imgs){if(-not(Test-Path $i)){[System.IO.File]::WriteAllBytes((Join-Path $root $i),$jpgBytes); Write-Host ('Tao anh placeholder: '+$i)}};" ^
  "$readmeDirs=@('images\patterns\lang-nghe','images\patterns\ky-thuat','images\patterns\nghe-nhan','images\patterns\tac-pham','images\patterns\son-mai');" ^
  "foreach($d in $readmeDirs){$r=Join-Path $d 'README.md'; if(-not(Test-Path $r)){Set-Content -Path $r -Value ('# '+ (Split-Path $d -Leaf)) -Encoding UTF8; Write-Host ('Tao README: '+$r)}}" >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] Tao file placeholder that bai."
    goto :end_error
)

REM --- Chay validator ---
call :log ""
call :log "[3/5] Chay validator..."
%PYTHON_CMD% scripts\validate.py >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] Validator that bai. Xem log."
    goto :end_error
)

call :log "[4/5] Chay validate_tokens.py..."
%PYTHON_CMD% scripts\validate_tokens.py >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] validate_tokens.py that bai. Xem log."
    goto :end_error
)

REM --- Commit & push ---
call :log ""
call :log "[5/5] Commit va push..."
git add -A >> "%LOG_FILE%" 2>&1
git commit -m "fix: them file placeholder va sua loi validator" >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[INFO] Khong co thay doi de commit."
)
git push >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    call :log "[LOI] Push that bai. Kiem tra dang nhap GitHub."
    goto :end_error
)

call :log ""
call :log "=== XONG! ==="
goto :end_ok

:end_ok
echo.
echo ============================================
echo  XONG! Log: %LOG_FILE%
echo ============================================
echo.
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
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
if exist "%LOG_FILE%" start "" notepad "%LOG_FILE%"
echo Nhan phim bat ky de dong...
pause >nul
endlocal
exit /b 1

:log
echo %~1
echo %~1 >> "%LOG_FILE%"
exit /b 0