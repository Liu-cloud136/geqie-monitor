@echo off
chcp 65001 >nul
title 鸽切数据监控系统

echo ============================================================
echo                    鸽切数据监控系统
echo ============================================================
echo.

REM 切换到脚本所在目录
cd /d "%~dp0"

REM 检查虚拟环境是否存在
if not exist "venv\Scripts\python.exe" (
    echo [错误] 未找到虚拟环境，请先运行：python -m venv venv
    echo.
    pause
    exit /b 1
)

REM 检查配置文件是否存在
if not exist "config.yaml" (
    echo [错误] 未找到配置文件 config.yaml
    echo [提示] 请复制 config.yaml.example 为 config.yaml 并修改配置
    echo.
    pause
    exit /b 1
)

echo [信息] 虚拟环境: venv
echo [信息] 配置文件: config.yaml
echo [信息] 正在启动服务...
echo.
echo ============================================================
echo 服务地址: http://localhost:5000
echo 按 Ctrl+C 停止服务
echo ============================================================
echo.

REM 激活虚拟环境并启动服务
call venv\Scripts\activate.bat
python jk.py

REM 服务停止后
echo.
echo ============================================================
echo 服务已停止
echo ============================================================
pause
