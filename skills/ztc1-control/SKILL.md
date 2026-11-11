---
name: ztc1-control
description: "Install, configure, and control zTC1 Wi-Fi power strips on OpenWrt/LuCI (luci-app-ztc1control). Use when installing the ipk/apk, enabling the HTTP API, toggling plugs, setting timers/countdowns, querying device status, or troubleshooting port 8091 and service problems. 触发词：zTC1、排插、OpenWrt 插件、luci-app-ztc1control、8091、排插控制。"
metadata: {"openclaw":{"requires":{"bins":["curl","ssh","scp"]},"source":"https://github.com/dqsq2e2/luci-app-zTC1Control","license":"MIT"}}
---
# zTC1 Control (OpenWrt / LuCI)

`luci-app-ztc1control` 通过局域网 UDP 控制 zTC1 排插，并在 LuCI 的
**Control → zTC1** 提供设备页；可选启用 HTTP API（默认关闭，默认端口 8091）。

本 skill 提供安装、诊断和 API 调用脚本。`{SKILL_DIR}` 指本文件所在目录。

## 安全规则

- 任何会**断电/上电**的操作（插口开关、定时任务、倒计时）先向用户确认目标 MAC 和插口。
- 不要在日志、聊天或提交中输出完整 API Key；只显示长度或让用户自己读取。
- API 只应在局域网使用；不要建议把 8091 暴露到公网。
- 先只读诊断，再改配置；改 UCI 前说明将改动什么。

## 安装本 skill

```sh
sh {SKILL_DIR}/install.sh              # ~/.agents/skills/ztc1-control
sh {SKILL_DIR}/install.sh --claude     # ~/.claude/skills/ztc1-control
sh {SKILL_DIR}/install.sh --project    # ./.agents/skills/ztc1-control
sh {SKILL_DIR}/install.sh --target /path/to/ztc1-control
```

## 安装/更新插件

从 [Releases](https://github.com/dqsq2e2/luci-app-zTC1Control/releases/tag/latest)
下载对应格式的包：

- OpenWrt 24.10：`luci-app-ztc1control_*_all.ipk`
- OpenWrt 25.12：`luci-app-ztc1control-*.apk`

然后通过 SSH 安装（使用 ssh key/agent，不要在脚本里写密码）：

```sh
sh {SKILL_DIR}/scripts/install-package.sh root@192.168.1.1 ./luci-app-ztc1control_*.ipk
```

脚本会自动识别 `opkg` / `apk`，安装后 enable + restart。

### 作为 feed 编译

```sh
echo "src-git ztc1control https://github.com/dqsq2e2/luci-app-zTC1Control.git" >> feeds.conf.default
./scripts/feeds update ztc1control
./scripts/feeds install -a -p ztc1control
make package/luci-app-ztc1control/compile V=s
```

## 启用 HTTP API（默认关闭）

```sh
uci set ztc1control.main.api_enabled='1'
uci set ztc1control.main.api_port='8091'
uci commit ztc1control
/etc/init.d/ztc1control restart
uci get ztc1control.main.api_key   # 只给用户看，不要写进日志
```

保存设置时 LuCI 会检查端口冲突；如果 8091 被其他服务占用，请换端口。

## 调用 API

在本机执行（需要 curl）：

```sh
export ZTC1_HOST=192.168.1.1
export ZTC1_KEY="$(ssh root@192.168.1.1 'uci get ztc1control.main.api_key')"

sh {SKILL_DIR}/scripts/ztc1-api.sh info
sh {SKILL_DIR}/scripts/ztc1-api.sh devices
sh {SKILL_DIR}/scripts/ztc1-api.sh plug d0bae463b44a 0 on
```

API 使用 `Authorization: Bearer <key>`；不带 key 返回 401。8091 是 JSON API，
不是网页；浏览器直接打开 `/` 会 404/401，请用 `/api/info`。

## 诊断（只读）

```sh
sh {SKILL_DIR}/scripts/diagnose.sh root@192.168.1.1
```

检查包、UCI、服务、监听端口和日志。详细排查见
`{SKILL_DIR}/references/troubleshooting.md`，接口见
`{SKILL_DIR}/references/api.md`。
