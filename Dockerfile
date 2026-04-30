# 阶段1: 构建依赖
FROM python:3.10-slim AS builder

WORKDIR /app

# 安装构建依赖
RUN apt-get update && apt-get install -y \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# 复制依赖文件并安装
COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# 阶段2: 最终运行镜像
FROM python:3.10-slim AS final

WORKDIR /app

# 从 builder 阶段复制 Python 包
COPY --from=builder /root/.local /root/.local

# 确保 PATH 包含用户安装的包
ENV PATH=/root/.local/bin:$PATH

# 创建必要的目录
RUN mkdir -p /app/song /app/data

# 复制应用代码
COPY . .

# 暴露端口
EXPOSE 5000

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:5000/health', timeout=5)" || exit 1

# 启动应用
CMD ["python", "jk.py"]
