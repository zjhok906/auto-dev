@echo off
chcp 65001 >nul
title AI自动开发系统 - 全自动循环

echo.
echo   ╔════════════════════════════════════════════════╗
echo   ║     AI 自动开发系统 - 全自动循环执行器          ║
echo   ║                                                ║
echo   ║  基于 Anthropic 论文                            ║
echo   ║  《Effective Harnesses for Long-Running Agents》║
echo   ║                                                ║
echo   ║  适配: GLM-5 + Windows                         ║
echo   ╚════════════════════════════════════════════════╝
echo.

cd /d E:\opcode-enhanced\auto-dev

echo [启动中...]
echo.

powershell -ExecutionPolicy Bypass -Command "& { .\auto-loop.ps1 }"

pause
