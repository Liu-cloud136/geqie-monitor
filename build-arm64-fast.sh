#!/bin/bash
# ARM64 快速构建脚本 - 修复版

set -e

echo "🐦 鸽切数据监控系统 - ARM64 快速构建"
echo "========================================"

# 检查当前架构
CURRENT_ARCH=$(uname -m)
echo "当前系统架构: $CURRENT_ARCH"

echo "🔧 准备构建环境..."

# 初始化构建器
docker buildx create --name multiarch-builder --use --bootstrap 2>/dev/null || true

echo "🚀 开始快速构建 ARM64 镜像..."
IMAGE_NAME="geqie-monitor-arm64"
TAG="fast-17-4"

echo "🔨 使用多阶段构建..."
echo "目标平台: linux/arm64"
echo "镜像名称: $IMAGE_NAME:$TAG"

# 使用多阶段构建，分离依赖安装和应用代码
if docker buildx build \
    --platform linux/arm64 \
    --target=final \
    -t "$IMAGE_NAME:$TAG" \
    --load \
    --no-cache \
    --progress=plain \
    .; then
echo "✅ ARM64 镜像快速构建完成！"
echo ""
echo "💡 构建优化说明:"
echo "   - 使用多阶段构建分离依赖安装"
echo "   - 使用国内镜像源加速依赖下载"
echo "   - 分离构建时依赖和运行时依赖"
echo ""
echo "📋 镜像信息:"
docker images | grep "$IMAGE_NAME" || echo "镜像已构建但需要手动加载"
echo ""

# 创建输出目录
OUTPUT_DIR="/workspace/1"
mkdir -p "$OUTPUT_DIR"
echo "💾 保存镜像到: $OUTPUT_DIR/$IMAGE_NAME-$TAG.tar"

# 保存镜像到 tar 文件
docker save -o "$OUTPUT_DIR/$IMAGE_NAME-$TAG.tar" "$IMAGE_NAME:$TAG"

echo "✅ 镜像已保存为: $OUTPUT_DIR/$IMAGE_NAME-$TAG.tar"
echo ""
echo "📦 镜像大小:"
du -h "$OUTPUT_DIR/$IMAGE_NAME-$TAG.tar"
echo ""
echo "🚀 在 ARM64 设备上部署:"
echo "   1. 传输镜像: scp $OUTPUT_DIR/$IMAGE_NAME-$TAG.tar <user>@<target-host>:/root/"
echo "   2. 加载镜像: docker load -i $IMAGE_NAME-$TAG.tar"
echo "   3. 运行容器: docker run -d --name geqie-monitor -p 5000:5000 \\"
echo "      -v ./config.yaml:/app/config.yaml:ro \\"
echo "      -v ./geqie_data.db:/app/geqie_data.db:rw \\"
echo "      --restart unless-stopped \\"
echo "      $IMAGE_NAME:$TAG"
echo ""
echo "⏰ 设置每日自动重启:"
echo "   1. 复制重启脚本: scp restart-daily.sh <user>@<target-host>:/root/"
echo "   2. 在服务器上添加定时任务:"
echo "      crontab -e"
echo "   3. 添加以下内容（每日凌晨4点重启）:"
echo "      0 4 * * * /root/restart-daily.sh"
else
    echo "❌ 快速构建失败，尝试简化构建..."
    
    # 回退到简化构建
    if docker buildx build \
        --platform linux/arm64 \
        -t "$IMAGE_NAME:simple" \
        --load \
        --progress=plain \
        .; then
        echo "✅ 简化 ARM64 镜像构建完成！"

        # 保存简化镜像
        OUTPUT_DIR="/workspace/1"
        mkdir -p "$OUTPUT_DIR"
        echo "💾 保存镜像到: $OUTPUT_DIR/$IMAGE_NAME-simple.tar"
        docker save -o "$OUTPUT_DIR/$IMAGE_NAME-simple.tar" "$IMAGE_NAME:simple"
        echo "✅ 镜像已保存为: $OUTPUT_DIR/$IMAGE_NAME-simple.tar"
    else
        echo "❌ 所有构建方案均失败"
        echo ""
        echo "🔧 建议:"
        echo "   1. 检查网络连接"
        echo "   2. 在 ARM64 设备上直接构建"
        echo "   3. 使用 docker-compose build 构建"
        exit 1
    fi
fi