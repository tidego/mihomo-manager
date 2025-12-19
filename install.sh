#!/bin/bash

# Mihomo Manager 安装脚本
# 自动安装 Mihomo 及其管理工具

set -e

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

MIHOMO_VERSION="1.19.17"
INSTALL_DIR="/usr/local/bin"
CONFIG_DIR="/etc/mihomo"
SERVICE_FILE="/etc/systemd/system/mihomo.service"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Mihomo Manager 安装脚本${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# 检查是否为 root 或有 sudo 权限
if [ "$EUID" -ne 0 ]; then
    if ! command -v sudo &> /dev/null; then
        echo -e "${RED}错误: 需要 root 权限或 sudo 命令${NC}"
        exit 1
    fi
    SUDO="sudo"
else
    SUDO=""
fi

# 检测系统架构
detect_arch() {
    ARCH=$(uname -m)
    case $ARCH in
        x86_64)
            MIHOMO_ARCH="amd64"
            ;;
        aarch64|arm64)
            MIHOMO_ARCH="arm64"
            ;;
        armv7l)
            MIHOMO_ARCH="armv7"
            ;;
        *)
            echo -e "${RED}不支持的架构: $ARCH${NC}"
            exit 1
            ;;
    esac
    echo -e "${GREEN}检测到系统架构: $ARCH (mihomo: $MIHOMO_ARCH)${NC}"
}

# 下载 Mihomo
download_mihomo() {
    echo -e "${YELLOW}正在下载 Mihomo v${MIHOMO_VERSION}...${NC}"

    DOWNLOAD_URL="https://github.com/MetaCubeX/mihomo/releases/download/v${MIHOMO_VERSION}/mihomo-linux-${MIHOMO_ARCH}-v${MIHOMO_VERSION}.gz"

    cd /tmp
    if command -v wget &> /dev/null; then
        wget -O mihomo.gz "$DOWNLOAD_URL"
    elif command -v curl &> /dev/null; then
        curl -L -o mihomo.gz "$DOWNLOAD_URL"
    else
        echo -e "${RED}错误: 需要 wget 或 curl 命令${NC}"
        exit 1
    fi

    gunzip -f mihomo.gz
    chmod +x mihomo
    $SUDO mv mihomo $INSTALL_DIR/mihomo

    echo -e "${GREEN}✓ Mihomo 安装成功${NC}"
    $INSTALL_DIR/mihomo -v
}

# 安装 VPN 管理脚本
install_vpn_script() {
    echo -e "${YELLOW}正在安装 VPN 管理脚本...${NC}"

    if [ -f "./bin/vpn" ]; then
        $SUDO cp ./bin/vpn $INSTALL_DIR/vpn
        $SUDO chmod +x $INSTALL_DIR/vpn
        echo -e "${GREEN}✓ VPN 管理脚本安装成功${NC}"
    else
        echo -e "${RED}错误: 找不到 vpn 脚本文件${NC}"
        exit 1
    fi
}

# 安装 Shell 函数
install_shell_functions() {
    echo -e "${YELLOW}正在安装 Shell 函数...${NC}"

    $SUDO tee /etc/profile.d/vpn-functions.sh > /dev/null << 'EOF'
# VPN 便捷函数

VPN_CMD="/usr/local/bin/vpn"

vpn() {
    case "$1" in
        proxy)
            if ! systemctl is-active --quiet mihomo 2>/dev/null; then
                echo -e '\033[0;31m✗ VPN 服务未运行，请先执行: vpn on\033[0m'
                return 1
            fi

            export http_proxy=http://127.0.0.1:7890
            export https_proxy=http://127.0.0.1:7890
            export HTTP_PROXY=http://127.0.0.1:7890
            export HTTPS_PROXY=http://127.0.0.1:7890
            export all_proxy=socks5://127.0.0.1:7890
            export ALL_PROXY=socks5://127.0.0.1:7890
            echo -e '\033[0;32m✓ 代理环境变量已设置\033[0m'
            ;;
        unproxy)
            unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
            echo -e '\033[0;32m✓ 代理环境变量已取消\033[0m'
            ;;
        *)
            $VPN_CMD "$@"
            ;;
    esac
}
EOF

    $SUDO chmod +x /etc/profile.d/vpn-functions.sh
    echo -e "${GREEN}✓ Shell 函数安装成功${NC}"
}

# 创建配置目录
create_config_dir() {
    echo -e "${YELLOW}正在创建配置目录...${NC}"
    $SUDO mkdir -p $CONFIG_DIR
    echo -e "${GREEN}✓ 配置目录创建成功: $CONFIG_DIR${NC}"
}

# 安装配置文件
install_config() {
    if [ -f "$CONFIG_DIR/config.yaml" ]; then
        echo -e "${YELLOW}配置文件已存在，跳过${NC}"
        return
    fi

    if [ -f "./config/config.yaml.template" ]; then
        echo -e "${YELLOW}请提供订阅链接（或按回车跳过，后续手动配置）：${NC}"
        read -r SUBSCRIPTION_URL

        if [ -n "$SUBSCRIPTION_URL" ]; then
            echo -e "${YELLOW}正在下载配置文件...${NC}"
            $SUDO wget -O $CONFIG_DIR/config.yaml "$SUBSCRIPTION_URL" || {
                echo -e "${RED}下载失败，使用模板文件${NC}"
                $SUDO cp ./config/config.yaml.template $CONFIG_DIR/config.yaml
            }
        else
            $SUDO cp ./config/config.yaml.template $CONFIG_DIR/config.yaml
        fi

        echo -e "${GREEN}✓ 配置文件安装成功${NC}"
    fi
}

# 下载 GeoIP 数据库
download_geoip() {
    echo -e "${YELLOW}正在下载 GeoIP 数据库...${NC}"

    cd $CONFIG_DIR
    $SUDO wget -O Country.mmdb https://github.com/Dreamacro/maxmind-geoip/releases/latest/download/Country.mmdb 2>&1 | tail -5 || {
        echo -e "${YELLOW}警告: GeoIP 数据库下载失败，服务启动时会自动下载${NC}"
    }

    if [ -f "Country.mmdb" ]; then
        echo -e "${GREEN}✓ GeoIP 数据库下载成功${NC}"
    fi
}

# 创建 Systemd 服务
create_service() {
    echo -e "${YELLOW}正在创建 Systemd 服务...${NC}"

    $SUDO tee $SERVICE_FILE > /dev/null << EOF
[Unit]
Description=Mihomo Proxy Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=$INSTALL_DIR/mihomo -d $CONFIG_DIR
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

    $SUDO systemctl daemon-reload
    echo -e "${GREEN}✓ Systemd 服务创建成功${NC}"
}

# 主安装流程
main() {
    echo -e "${YELLOW}开始安装...${NC}"
    echo ""

    detect_arch
    download_mihomo
    install_vpn_script
    install_shell_functions
    create_config_dir
    install_config
    download_geoip
    create_service

    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}   安装完成！${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}使用方法：${NC}"
    echo "  1. 配置订阅: 编辑 $CONFIG_DIR/config.yaml"
    echo "  2. 启动服务: vpn on"
    echo "  3. 设置代理: vpn proxy"
    echo ""
    echo -e "${BLUE}重新加载 Shell 函数：${NC}"
    echo "  source /etc/profile.d/vpn-functions.sh"
    echo ""
    echo -e "${BLUE}更多信息：${NC}"
    echo "  vpn help"
    echo ""
}

main
