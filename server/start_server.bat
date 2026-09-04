@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ============================================
echo   title2doi 内网服务启动
echo   访问地址: http://DESKTOP-RMTMNVR:5000
echo ============================================
echo.

:: 用 waitress 优先，装不上就退回 Flask（Windows 内部工具够用）
python -c "import waitress" >nul 2>&1
if %errorlevel% equ 0 (
    echo [INFO] 使用 waitress 生产服务器
    python -c "from app import app; from waitress import serve; serve(app, host='0.0.0.0', port=5000)"
) else (
    echo [INFO] 使用 Flask 服务器（建议安装 waitress 更稳定）
    python run.py
)
