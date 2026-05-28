#!/bin/bash

# ============================================
# 🎮 口袋游趣 — 一键启动脚本
# 双击此文件即可构建并启动本地 HTTP 服务
# 局域网内其他设备可通过 IP 地址访问
# ============================================

# 切换到项目目录
cd "$(dirname "$0")"

echo "========================"
echo "  🎮 口袋游趣 启动中..."
echo "========================"
echo ""

# ---- 1. 检查 Flutter 是否可用 ----
if ! command -v flutter &> /dev/null; then
    echo "❌ 未找到 Flutter 命令，请确保已安装 Flutter"
    echo "   安装指南: https://docs.flutter.dev/get-started/install/macos"
    read -n 1 -s -r -p "按任意键退出..."
    exit 1
fi

# ---- 2. 构建 Web 版本 ----
echo "📦 正在构建 Web 版本..."
echo ""
flutter clean 2>&1
flutter pub get 2>&1
flutter build web 2>&1
if [ $? -ne 0 ]; then
    echo ""
    echo "❌ 构建失败！请检查上方错误信息"
    read -n 1 -s -r -p "按任意键退出..."
    exit 1
fi
echo ""
echo "✅ 构建完成！"
echo ""

# ---- 3. 获取本机局域网 IP ----
IP=""
# 尝试常见网络接口
for iface in en0 en1 en5 en7 eth0; do
    IP=$(ipconfig getifaddr "$iface" 2>/dev/null)
    if [ -n "$IP" ]; then
        break
    fi
done

# 如果上面的方法没找到，用更通用的方式
if [ -z "$IP" ]; then
    IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -n 1)
fi

if [ -z "$IP" ]; then
    echo "⚠️  无法获取本机 IP 地址，将使用 localhost"
    IP="127.0.0.1"
fi

PORT=8080

echo "🌐 服务地址:"
echo "   本机:   http://localhost:$PORT"
echo "   局域网: http://$IP:$PORT"
echo ""
echo "📱 其他手机/平板在同一 WiFi 下访问局域网地址即可"
echo ""

# ---- 4. 启动 HTTP 服务 ----
echo "🚀 启动 HTTP 服务中..."
echo ""

cd build/web

# 后台启动 HTTP 服务
python3 -m http.server "$PORT" --bind "$IP" &
SERVER_PID=$!

# 等待服务启动
sleep 1

# 自动打开浏览器（用 IP 地址，方便直接复制到其他设备）
open "http://$IP:$PORT"

echo "✅ 服务已启动！"
echo ""
echo "   👉 浏览器已自动打开"
echo "   👉 局域网地址: http://$IP:$PORT"
echo ""
echo "   按 Ctrl+C 停止服务..."
echo ""

# 等待用户中断
trap "echo ''; echo '👋 正在关闭服务...'; kill $SERVER_PID 2>/dev/null; echo '✅ 服务已关闭'; exit 0" INT TERM
wait $SERVER_PID
