# Mihomo Manager

<div align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Linux](https://img.shields.io/badge/platform-Linux-blue.svg)](https://www.linux.org/)
[![Shell Script](https://img.shields.io/badge/language-Shell-green.svg)](https://www.gnu.org/software/bash/)

一个简单易用的 Mihomo 代理服务管理工具，专为 Linux 服务器和开发者设计。

[特性](#特性) • [安装](#安装) • [使用](#使用) • [配置](#配置) • [贡献](#贡献)

</div>

---

## 特性

✨ **简单易用**
- 一键安装，自动配置
- 友好的命令行界面
- 智能的环境变量管理

🚀 **开发者友好**
- 自动选择最优节点
- Git/NPM/PyPI/Docker 等开发工具自动走代理
- 支持规则模式和全局模式切换

🔧 **功能完善**
- Systemd 服务管理
- 自动重启和故障恢复
- 详细的日志输出
- 支持多架构（x86_64/ARM64/ARMv7）

## 系统要求

- **操作系统**: Linux (支持 Debian/Ubuntu/CentOS/RHEL/Arch 等)
- **架构**: x86_64 / ARM64 / ARMv7
- **权限**: root 或 sudo 权限
- **依赖**: systemd, wget/curl

## 快速开始

### 安装

```bash
# 克隆仓库
git clone https://github.com/yourusername/mihomo-manager.git
cd mihomo-manager

# 运行安装脚本
chmod +x install.sh
sudo ./install.sh
```

安装脚本会自动：
1. 下载并安装 Mihomo
2. 安装 VPN 管理脚本
3. 配置 Shell 函数
4. 创建 Systemd 服务
5. 下载 GeoIP 数据库

### 配置订阅

如果你有订阅链接，可以在安装时输入，或者手动配置：

```bash
# 方法1: 使用订阅链接
sudo wget -O /etc/mihomo/config.yaml "你的订阅链接"

# 方法2: 手动编辑配置文件
sudo vim /etc/mihomo/config.yaml
```

### 启动服务

```bash
# 重新加载 Shell 函数（首次安装需要）
source /etc/profile.d/vpn-functions.sh

# 启动 VPN
vpn on

# 设置代理环境变量
vpn proxy

# 测试代理
curl https://www.google.com
```

## 使用

### 基本命令

| 命令 | 说明 |
|------|------|
| `vpn on` | 启动 VPN 服务 |
| `vpn off` | 停止 VPN 服务 |
| `vpn restart` | 重启 VPN 服务 |
| `vpn status` | 查看服务状态 |
| `vpn proxy` | 设置代理环境变量 |
| `vpn unproxy` | 取消代理环境变量 |
| `vpn global` | 切换到全局代理模式 |
| `vpn rule` | 切换到规则模式（默认） |
| `vpn direct` | 切换到全局直连模式 |
| `vpn version` | 显示版本信息 |
| `vpn help` | 显示帮助信息 |

### 使用示例

#### 1. 启动并配置代理

```bash
# 启动 VPN
vpn on

# 设置代理环境变量
vpn proxy

# 现在所有命令行工具都会走代理
git clone https://github.com/username/repo.git
npm install
pip install package
docker pull image
```

#### 2. 切换代理模式

```bash
# 规则模式（默认）- 根据规则智能分流
vpn rule

# 全局模式 - 所有流量走代理
vpn global

# 直连模式 - 所有流量不走代理
vpn direct
```

#### 3. 查看服务状态

```bash
vpn status
```

#### 4. 临时取消代理

```bash
vpn unproxy
```

### 自动配置代理

如果想每次打开终端自动设置代理，在 `~/.bashrc` 或 `~/.zshrc` 中添加：

```bash
# 自动加载 VPN 函数
source /etc/profile.d/vpn-functions.sh

# 如果 VPN 服务运行中，自动设置代理
if systemctl is-active --quiet mihomo; then
    vpn proxy > /dev/null 2>&1
fi
```

## 配置

### 配置文件位置

- **主配置文件**: `/etc/mihomo/config.yaml`
- **VPN 脚本**: `/usr/local/bin/vpn`
- **Shell 函数**: `/etc/profile.d/vpn-functions.sh`
- **Systemd 服务**: `/etc/systemd/system/mihomo.service`

### 配置说明

配置文件采用 YAML 格式，主要包含以下部分：

```yaml
# 代理端口
mixed-port: 7890

# 运行模式：rule（规则）/ global（全局）/ direct（直连）
mode: rule

# 代理节点
proxies:
  - name: 节点名称
    server: 服务器地址
    port: 端口
    type: 协议类型
    # ...其他参数

# 代理组（支持自动选择最优节点）
proxy-groups:
  - name: 🌐 全球智能
    type: url-test
    interval: 7200
    url: http://www.gstatic.com/generate_204

# 分流规则
rules:
  - DOMAIN-SUFFIX,github.com,Proxy
  - GEOIP,CN,DIRECT
  - MATCH,🌐 全球智能
```

### 自定义规则

编辑配置文件添加自定义规则：

```bash
sudo vim /etc/mihomo/config.yaml
```

然后重启服务：

```bash
vpn restart
```

## 代理端口

- **HTTP/SOCKS5 混合端口**: 7890
- **Web 控制面板**: http://localhost:9090

可以通过以下方式使用代理：

```bash
# 设置环境变量
export http_proxy=http://127.0.0.1:7890
export https_proxy=http://127.0.0.1:7890

# 或使用 vpn proxy 命令
vpn proxy

# 临时使用
curl -x http://127.0.0.1:7890 https://www.google.com
```

## 故障排查

### 查看服务日志

```bash
# 查看实时日志
sudo journalctl -u mihomo -f

# 查看最近日志
sudo journalctl -u mihomo -n 50
```

### 常见问题

**1. 服务无法启动**
```bash
# 检查配置文件语法
/usr/local/bin/mihomo -t -d /etc/mihomo

# 查看详细错误
sudo journalctl -u mihomo -n 100
```

**2. 无法访问外网**
```bash
# 检查服务状态
vpn status

# 测试代理连接
curl -x http://127.0.0.1:7890 https://www.google.com

# 检查环境变量
echo $http_proxy
```

**3. 代理速度慢**
- 当前配置支持自动选择最优节点
- 等待一段时间让系统自动切换到更快的节点
- 或手动修改配置文件选择特定节点

## 卸载

```bash
# 停止服务
vpn off

# 删除文件
sudo rm -f /usr/local/bin/mihomo
sudo rm -f /usr/local/bin/vpn
sudo rm -f /etc/profile.d/vpn-functions.sh
sudo rm -f /etc/systemd/system/mihomo.service
sudo rm -rf /etc/mihomo

# 重载 systemd
sudo systemctl daemon-reload
```

## 贡献

欢迎提交 Issue 和 Pull Request！

### 开发指南

```bash
# 克隆仓库
git clone https://github.com/yourusername/mihomo-manager.git
cd mihomo-manager

# 修改代码后测试
./install.sh

# 提交更改
git add .
git commit -m "描述你的更改"
git push origin your-branch
```

## 许可证

本项目采用 [MIT License](LICENSE) 开源协议。

## 致谢

- [Mihomo (Clash Meta)](https://github.com/MetaCubeX/mihomo) - 核心代理引擎
- [Clash](https://github.com/Dreamacro/clash) - 原始项目

## 相关链接

- [Mihomo 官方文档](https://wiki.metacubex.one/)
- [Clash 规则集](https://github.com/Loyalsoldier/clash-rules)

---

<div align="center">

如果这个项目对你有帮助，请给一个 ⭐️ Star！

</div>
