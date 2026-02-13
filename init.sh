#!/bin/bash
# ============================================
# init.sh - 项目启动脚本
# ============================================
# 用于启动开发服务器和初始化环境
# ============================================

echo "============================================"
echo "  项目初始化脚本"
echo "============================================"

# 检查 Node.js
if ! command -v node &> /dev/null; then
    echo "[错误] Node.js 未安装"
    exit 1
fi

echo "[✓] Node.js 版本: $(node --version)"

# 检查依赖
if [ -f "package.json" ]; then
    echo "[*] 安装依赖..."
    npm install
    echo "[✓] 依赖安装完成"
fi

# 启动开发服务器（如果存在）
if [ -f "package.json" ] && grep -q '"dev"' package.json; then
    echo "[*] 启动开发服务器..."
    npm run dev &
    SERVER_PID=$!
    echo "[✓] 开发服务器已启动 (PID: $SERVER_PID)"
fi

echo ""
echo "============================================"
echo "  初始化完成"
echo "  开发服务器: http://localhost:3000"
echo "============================================"
