@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%~1' -Verb RunAs"
    exit /b
)

echo 正在结束旧的微信输入法进程...
taskkill /f /im wetype_renderer.exe >nul 2>&1
taskkill /f /im wetype_server.exe >nul 2>&1
taskkill /f /im wetype_update.exe >nul 2>&1
ping -n 2 127.0.0.1 >nul

echo [完成] 已清理 wetype_renderer.exe / wetype_server.exe / wetype_update.exe。
echo 请点击任意文本输入框，按 Shift 或 Ctrl+Space 切出微信输入法并敲一个拼音字母，
echo 系统会自动拉起全新的输入法进程并加载最新的 ktmw32.dll。
if /i "%~1"=="--nopause" exit /b 0
pause
