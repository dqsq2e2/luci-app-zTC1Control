# ztc1-control skill

一个可安装的 agent skill，用于在 OpenWrt / LuCI 上安装、配置和调用
[luci-app-ztc1control](https://github.com/dqsq2e2/luci-app-zTC1Control)：

- 安装/更新 `ipk` / `apk`（自动识别 opkg / apk）
- 启用 HTTP API（默认关闭，默认端口 8091）
- 通过 Bearer Key 调用设备、插口、定时任务和倒计时接口
- 只读诊断包、服务、端口和日志
- 说明如何把仓库作为 OpenWrt feed 编译

## 安装

```sh
git clone https://github.com/dqsq2e2/luci-app-zTC1Control.git /tmp/ztc1-control
sh /tmp/ztc1-control/skills/ztc1-control/install.sh
```

默认安装到 `~/.agents/skills/ztc1-control`。也支持：

```sh
sh install.sh --claude     # ~/.claude/skills/ztc1-control
sh install.sh --project    # ./.agents/skills/ztc1-control
sh install.sh --target DIR # DIR 必须以 /ztc1-control 结尾
```

安装后重新加载 agent，它会读取 `SKILL.md` 并使用其中的脚本。

## 目录

```text
SKILL.md
install.sh
scripts/install-package.sh   # 通过 SSH 安装 ipk/apk
scripts/ztc1-api.sh          # HTTP API 客户端
scripts/diagnose.sh          # 只读诊断
references/api.md
references/troubleshooting.md
```

## 安全

- 开关插口、定时任务、倒计时会实际通断电，执行前先确认 MAC 和插口。
- API Key 只通过 `Authorization: Bearer` 传递，不要写入日志或公开仓库。
- API 默认关闭，只建议在局域网启用。

## License

MIT，与主仓库相同。
