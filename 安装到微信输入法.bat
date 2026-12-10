@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

if not exist "%~dp0ktmw32.dll" (
    echo [错误] 未在当前目录找到 ktmw32.dll
    pause
    exit /b 1
)

set "WETYPE_DIR="
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "$p = Get-Process wetype_renderer,wetype_server,wetype_update,wetype_service -ErrorAction SilentlyContinue | Where-Object { $_.Path } | Select-Object -First 1 -ExpandProperty Path; if ($p) { Split-Path -Parent $p }"`) do (
    if exist "%%~P\wetype_renderer.exe" set "WETYPE_DIR=%%~P"
)

if "%WETYPE_DIR%"=="" (
    for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "Get-ChildItem 'C:\Program Files\Tencent\WeType','C:\Program Files (x86)\Tencent\WeType' -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'wetype_renderer.exe') } | Sort-Object { (Get-Item (Join-Path $_.FullName 'wetype_renderer.exe')).VersionInfo.FileVersionRaw } -Descending | Select-Object -First 1 -ExpandProperty FullName"`) do (
        set "WETYPE_DIR=%%~D"
    )
)

if "%WETYPE_DIR%"=="" (
    echo [错误] 未自动检测到微信输入法安装目录，请手动将 ktmw32.dll 复制到包含 wetype_renderer.exe 的版本目录。
    pause
    exit /b 1
)

echo 检测到微信输入法目录: %WETYPE_DIR%
taskkill /f /im wetype_renderer.exe >nul 2>&1
taskkill /f /im wetype_server.exe >nul 2>&1
taskkill /f /im wetype_update.exe >nul 2>&1
timeout /t 1 /nobreak >nul 2>&1 || ping -n 2 127.0.0.1 >nul
copy /y "%~dp0ktmw32.dll" "%WETYPE_DIR%\ktmw32.dll" >nul
if %errorlevel% neq 0 (
    echo [错误] 复制 ktmw32.dll 失败，请关闭占用后重试。
    pause
    exit /b 1
)

echo [成功] 插件已安装！微信输入法下次触发打字时将自动加载并启用：
echo   - 候选栏实时英译（第 1~4 项严格对齐）
echo   - Ctrl+1 / Ctrl+2 / Ctrl+3 / Ctrl+4 一键上屏译文
echo   - 若当前切换输入框尚未出现译文栏，请按 Shift 或 Ctrl+Space 切出中文打字触发重启，或运行「重启微信输入法.bat」
pause
