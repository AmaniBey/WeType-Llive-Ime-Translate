@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for %%R in ("C:\Program Files\Tencent\WeType" "C:\Program Files (x86)\Tencent\WeType") do (
    if exist "%%~R" (
        for /d %%D in ("%%~R\*") do (
            if exist "%%~D\ktmw32.dll" (
                taskkill /f /im wetype_renderer.exe >nul 2>&1
                taskkill /f /im wetype_server.exe >nul 2>&1
                taskkill /f /im wetype_update.exe >nul 2>&1
                timeout /t 1 /nobreak >nul 2>&1 || ping -n 2 127.0.0.1 >nul
                del /f /q "%%~D\ktmw32.dll"
                echo [已卸载] 已删除 %%~D\ktmw32.dll
            )
        )
    )
)
echo 完成。切换任意输入框重新调出微信输入法即可恢复原版行为。
pause
