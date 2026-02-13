@echo off
chcp 65001 >nul
title AI自动开发系统

echo ============================================
echo   AI自动开发系统 - 启动器
echo   基于 Anthropic 论文
echo   适配 GLM-5 + Windows
echo ============================================
echo.

cd /d E:\opcode-enhanced\auto-dev

echo [1] 检查运行环境...
where node >nul 2>&1
if errorlevel 1 (
    echo [错误] Node.js 未安装，请先安装 Node.js
    pause
    exit /b 1
)

where git >nul 2>&1
if errorlevel 1 (
    echo [错误] Git 未安装，请先安装 Git
    pause
    exit /b 1
)

echo [✓] 环境检查通过
echo.

echo [2] 检查项目文件...
if not exist tasks.json (
    echo [!] tasks.json 不存在，将使用默认配置
)
if not exist progress.txt (
    echo [!] progress.txt 不存在，将创建
)
if not exist CLAUDE.md (
    echo [!] CLAUDE.md 不存在，将创建
)
echo [✓] 文件检查完成
echo.

echo [3] 启动循环执行...
echo.
echo ============================================
echo   使用说明
echo ============================================
echo 1. 此脚本会自动循环调用 Claude Code
echo 2. 每次迭代处理一个任务
echo 3. 完成后自动进入下一个任务
echo 4. 按 Ctrl+C 可中断
echo.
echo 启动中...
echo.

powershell -ExecutionPolicy Bypass -File "run.ps1"

pause
