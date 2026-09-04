@echo off
chcp 65001 >nul
:: title2doi 开机自启注册（需要管理员，会弹 UAC）
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 正在请求管理员权限...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

set "VBS=%~dp0title2doi_start.vbs"

echo [INFO] 注册开机自启任务（指向 title2doi_start.vbs）...
schtasks /Create /TN "title2doi" /TR "wscript.exe \"%VBS%\"" /SC ONLOGON /F

if %errorlevel% equ 0 (
    echo [OK] 注册成功！登录电脑时自动启动 title2doi。
    echo.
    echo 立即测试启动...
    wscript.exe "%VBS%"
    echo [OK] 服务已触发，5秒后检查...
    timeout /t 5 /nobreak >nul
    curl -s -o nul -w "服务状态 HTTP %%http_code%%" http://localhost:5000/
    echo.
) else (
    echo [FAIL] 注册失败
)
echo.
pause
