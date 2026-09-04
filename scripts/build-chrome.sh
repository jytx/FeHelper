#!/usr/bin/env bash
# ============================================================
# FeHelper Chrome 版构建脚本（Run & Debug 统一入口）
# 用法: ./scripts/build-chrome.sh
# 产物: output-chrome/apps —— 在 Chrome 中以「加载已解压的扩展程序」指向该目录
# 日志: logs/build-chrome.log
# ============================================================
set -euo pipefail

# 切到项目根目录（保证脚本可在任意位置调用）
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

# 日志统一输出到 logs/ 目录
mkdir -p logs
LOG_FILE="logs/build-chrome.log"

# 依赖检查：缺失时自动安装
if [ ! -d node_modules ] || [ ! -x node_modules/.bin/gulp ]; then
    echo "→ 未发现可用依赖，开始安装..." | tee -a "${LOG_FILE}"
    npm install --no-audit --no-fund 2>&1 | tee -a "${LOG_FILE}"
fi

echo "→ 开始构建 Chrome 版本..." | tee -a "${LOG_FILE}"
./node_modules/.bin/gulp 2>&1 | tee "${LOG_FILE}"

# 构建产物校验：核心文件缺失即视为构建失败
for f in \
    output-chrome/apps/manifest.json \
    output-chrome/apps/popup/index.html \
    output-chrome/apps/popup/index.js \
    output-chrome/apps/background/background.js \
    output-chrome/apps/background/awesome.js \
    output-chrome/apps/background/statistics.js
do
    if [ ! -f "$f" ]; then
        echo "✗ 构建产物校验失败：缺少 $f" | tee -a "${LOG_FILE}"
        exit 1
    fi
done

echo "✓ 构建完成，产物目录: output-chrome/apps（日志: ${LOG_FILE}）"
