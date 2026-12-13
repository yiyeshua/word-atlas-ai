#!/usr/bin/env bash
# 词光 Word Atlas —— Android APK 一键构建脚本（Capacitor 版）
# 环境变量、签名、Gradle 均已固化，直接运行：bash build-apk.sh
set -e
cd "$(dirname "$0")"

# Android 工具链路径（已安装在本机 D 盘，避免每次重新排查）
export JAVA_HOME="/d/Android/jdk-21.0.13.1+2"
export ANDROID_HOME="/d/Android/Sdk"
export ANDROID_SDK_ROOT="/d/Android/Sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"

echo "== 构建环境 =="
echo "JAVA_HOME    = $JAVA_HOME"
echo "ANDROID_HOME = $ANDROID_HOME"
java -version 2>&1 | head -2
echo "=============="

# 本地 Gradle（wrapper 自带下载源太慢，已用国内镜像预下载并固化）
GRADLE_BIN="/d/Android/gradle-dist/gradle-8.14.3/bin/gradle.bat"

# 前端 dist 已由 npx cap add/sync 同步进 android 工程，无需重复复制
cd android
"$GRADLE_BIN" assembleRelease --no-daemon

echo ""
echo "=== APK 产物 ==="
ls -lh app/build/outputs/apk/release/*.apk 2>/dev/null || echo "未找到 APK"
