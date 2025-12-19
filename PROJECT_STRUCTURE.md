# 项目结构

```
mihomo-manager/
├── bin/
│   └── vpn                      # VPN 管理脚本
├── config/
│   └── config.yaml.template     # 配置文件模板
├── docs/                        # 文档目录（预留）
├── .gitignore                   # Git 忽略文件
├── CHANGELOG.md                 # 更新日志
├── CONTRIBUTING.md              # 贡献指南
├── LICENSE                      # MIT 许可证
├── README.md                    # 项目说明文档
└── install.sh                   # 安装脚本
```

## 文件说明

### bin/vpn
核心命令行工具，提供以下功能：
- 服务管理（启动/停止/重启/状态）
- 代理环境变量管理
- 模式切换（全局/规则/直连）

### config/config.yaml.template
Mihomo 配置文件模板，包含：
- 基础代理配置示例
- 自动选择最优节点配置
- 开发工具分流规则
- 国内直连规则

### install.sh
一键安装脚本，自动完成：
- Mihomo 下载和安装
- 配置文件部署
- Systemd 服务创建
- Shell 函数注册
- GeoIP 数据库下载

## 安装后的文件位置

安装后文件会部署到以下位置：

```
/usr/local/bin/
├── mihomo                       # Mihomo 核心程序
└── vpn                          # VPN 管理脚本

/etc/
├── mihomo/
│   ├── config.yaml              # 配置文件
│   └── Country.mmdb             # GeoIP 数据库
├── profile.d/
│   └── vpn-functions.sh         # Shell 函数
└── systemd/system/
    └── mihomo.service           # Systemd 服务文件
```
