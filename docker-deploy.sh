#!/bin/bash

# 鸽切监控系统 - Docker 快速部署脚本

set -e

echo "=========================================="
echo "  鸽切监控系统 Docker 部署工具"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查 Docker 和 Docker Compose
check_docker() {
    echo -e "${YELLOW}检查 Docker 环境...${NC}"

    if ! command -v docker &> /dev/null; then
        echo -e "${RED}错误: 未找到 Docker${NC}"
        echo "请先安装 Docker: https://docs.docker.com/get-docker/"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        echo -e "${RED}错误: 未找到 Docker Compose${NC}"
        echo "请先安装 Docker Compose: https://docs.docker.com/compose/install/"
        exit 1
    fi

    echo -e "${GREEN}✓ Docker 环境检查通过${NC}"
    echo ""
}

# 创建必要的目录
create_directories() {
    echo -e "${YELLOW}创建必要的目录...${NC}"

    mkdir -p data
    mkdir -p song

    echo -e "${GREEN}✓ 目录创建完成${NC}"
    echo ""
}

# 检查配置文件
check_config() {
    echo -e "${YELLOW}检查配置文件...${NC}"

    if [ ! -f "config.yaml" ]; then
        echo -e "${RED}错误: 未找到 config.yaml 文件${NC}"
        echo "请先创建配置文件"
        exit 1
    fi

    echo -e "${GREEN}✓ 配置文件检查通过${NC}"
    echo ""
}

# 构建镜像
build_image() {
    echo -e "${YELLOW}构建 Docker 镜像...${NC}"

    docker-compose build

    echo -e "${GREEN}✓ 镜像构建完成${NC}"
    echo ""
}

# 启动服务
start_service() {
    echo -e "${YELLOW}启动服务...${NC}"

    docker-compose up -d

    echo -e "${GREEN}✓ 服务启动成功${NC}"
    echo ""
}

# 显示状态
show_status() {
    echo -e "${YELLOW}服务状态:${NC}"
    docker-compose ps
    echo ""

    echo -e "${YELLOW}访问地址:${NC}"
    echo -e "${GREEN}  http://localhost:5000${NC}"
    echo ""

    echo -e "${YELLOW}查看日志:${NC}"
    echo "  docker-compose logs -f"
    echo ""

    echo -e "${YELLOW}停止服务:${NC}"
    echo "  docker-compose down"
    echo ""
}

# 主函数
main() {
    case "$1" in
        start|up)
            check_docker
            create_directories
            check_config
            build_image
            start_service
            show_status
            ;;
        stop|down)
            echo -e "${YELLOW}停止服务...${NC}"
            docker-compose down
            echo -e "${GREEN}✓ 服务已停止${NC}"
            ;;
        restart)
            echo -e "${YELLOW}重启服务...${NC}"
            docker-compose restart
            echo -e "${GREEN}✓ 服务已重启${NC}"
            ;;
        logs)
            docker-compose logs -f
            ;;
        status)
            docker-compose ps
            ;;
        rebuild)
            echo -e "${YELLOW}重新构建并启动...${NC}"
            docker-compose down
            docker-compose build --no-cache
            docker-compose up -d
            show_status
            ;;
        update)
            echo -e "${YELLOW}更新服务...${NC}"
            docker-compose pull
            docker-compose up -d --build
            echo -e "${GREEN}✓ 服务已更新${NC}"
            ;;
        *)
            echo "用法: $0 {start|stop|restart|logs|status|rebuild|update}"
            echo ""
            echo "命令说明:"
            echo "  start    - 首次部署并启动服务"
            echo "  stop     - 停止服务"
            echo "  restart  - 重启服务"
            echo "  logs     - 查看实时日志"
            echo "  status   - 查看服务状态"
            echo "  rebuild  - 清除缓存重新构建"
            echo "  update   - 更新镜像并重启"
            echo ""
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"
