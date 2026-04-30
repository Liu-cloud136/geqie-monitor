#!/bin/bash
# 每日凌晨4点自动重启容器
# 使用方法: 
# 1. 添加到系统crontab: crontab -e
# 2. 添加一行: 0 4 * * * /path/to/restart-daily.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="${SCRIPT_DIR}/log/restart-daily.log"

# 确保日志目录存在
mkdir -p "$(dirname "$LOG_FILE")"

# 记录日志
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "开始执行每日重启任务"

# 进入项目目录
cd "$SCRIPT_DIR" || {
    log "错误: 无法进入项目目录 $SCRIPT_DIR"
    exit 1
}

# 重启容器
log "停止 geqie-monitor 容器..."
docker compose stop geqie-monitor

log "等待5秒..."
sleep 5

log "启动 geqie-monitor 容器..."
docker compose start geqie-monitor

log "等待容器启动..."
sleep 10

# 检查容器状态
if docker ps | grep -q geqie-monitor; then
    log "✓ geqie-monitor 容器重启成功"
else
    log "✗ geqie-monitor 容器重启失败"
    exit 1
fi

log "每日重启任务完成"
