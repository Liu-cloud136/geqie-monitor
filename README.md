# 鸽切数据监控系统

B站直播间弹幕监控与数据展示系统，基于 Flask + WebSocket 实时推送，支持关键词弹幕监控、数据统计、留言板、音乐播放等功能。

## 功能特性

- **弹幕监控**：实时监控B站直播间弹幕，按关键词（如"鸽切"）过滤并记录
- **实时推送**：基于 WebSocket (Socket.IO) 的实时数据推送，前端无需轮询
- **数据展示**：今日数据、历史数据、趋势图表，支持按日期查询
- **留言板**：随机用户名、敏感词过滤、禁言管理
- **音乐播放器**：支持预加载、队列播放的管理端音乐控制
- **邮件通知**：开播/关播/监控启动时自动发送邮件提醒
- **公告系统**：可配置的站点公告，支持一次性/持续显示
- **并发管理**：连接数限制与排队机制，防止过载
- **Docker 部署**：支持 x86 和 ARM64 架构，一键容器化部署

## 技术栈

| 层级 | 技术 |
|------|------|
| 后端 | Python 3.9+, Flask, Flask-SocketIO |
| 前端 | Bootstrap 5, Chart.js, Socket.IO Client |
| 数据库 | SQLite (连接池) |
| 异步 | asyncio, aiohttp, bilibili-api-python |
| 部署 | Docker, Docker Compose |

## 项目结构

```
├── jk.py                  # 主程序（Flask应用 + 弹幕监控）
├── config_manager.py      # 配置管理器
├── data_manager.py        # 数据存储与查询
├── cache_manager.py       # 缓存管理（TTL、LRU策略）
├── db_pool.py             # SQLite连接池
├── http_client.py         # 异步HTTP客户端
├── simple_http_client.py  # 同步HTTP客户端
├── clear_cache.py         # 缓存清理工具
├── fix_room_info.py       # 直播间信息修复工具
├── config.yaml.example    # 配置文件模板
├── requirements.txt       # Python依赖
├── Dockerfile             # Docker镜像构建
├── docker-compose.yml     # Docker Compose编排
├── templates/             # Jinja2 HTML模板
├── static/                # 静态资源（CSS/JS/第三方库）
└── song/                  # 音乐文件目录（需自行创建）
```

## 快速开始

### 1. 配置

```bash
cp config.yaml.example config.yaml
```

编辑 `config.yaml`，至少修改以下配置：

- `app.admin_password` — 管理员密码
- `bilibili.room_id` — 监控的B站直播间ID

可选配置：邮件通知、B站登录凭证等。

### 2. 本地运行

```bash
pip install -r requirements.txt
python jk.py
```

访问 `http://localhost:5000`

### 3. Docker 部署

```bash
# 构建并启动
docker compose up -d --build

# 查看日志
docker compose logs -f

# 停止
docker compose down
```

部署脚本（支持 start / stop / restart / logs / rebuild）：

```bash
bash docker-deploy.sh start
```

### 4. ARM64 设备部署

```bash
bash build-arm64-fast.sh
```

构建产物在 `1/` 目录下，传输至目标设备后 `docker load` 加载即可。

## API 概览

| 路径 | 说明 |
|------|------|
| `GET /` | 主页面 |
| `GET /api/today` | 今日数据 |
| `GET /api/date/<date>` | 指定日期数据 |
| `GET /api/history` | 历史数据 |
| `GET /api/room_info` | 直播间信息 |
| `GET /api/stats` | 统计概览 |
| `GET /api/music/list` | 音乐列表 |
| `GET /api/events` | SSE 实时事件流 |
| `GET /health` | 健康检查 |
| `POST /api/verify_password` | 密码验证 |
| WebSocket `connect/disconnect` | 连接管理（含排队） |
| WebSocket `chat_message` | 留言板消息 |

## 注意事项

- `config.yaml` 包含敏感信息，已在 `.gitignore` 中排除，**切勿提交至版本库**
- 生产环境建议使用 Docker 部署，并通过 volume 挂载 `config.yaml` 和 `geqie_data.db`
- 音乐文件放入 `song/` 目录，支持 mp3/wav/ogg/m4a/flac 格式
