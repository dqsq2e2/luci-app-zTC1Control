# zTC1 API 速查

完整文档见仓库根目录 [API.md](../../../API.md)。

## 基础

```text
http://<路由器地址>:8091/api
Authorization: Bearer <api_key>
```

- API 默认关闭；在 LuCI 的 **Control → zTC1 → 设置** 中启用。
- 默认端口 8091；Key 为空时服务启动会自动生成。
- 8091 是 JSON API，不是网页；浏览器直接打开 `/` 会 401/404。

## 端点

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/info` | 服务信息 |
| GET | `/api/devices` | 设备列表 |
| GET | `/api/devices/<mac>` | 单个设备 |
| POST | `/api/scan` | 扫描设备 |
| POST | `/api/devices/<mac>/query` | 查询最新状态 |
| POST | `/api/devices/<mac>/control` | 开关插口、童锁、夜间模式、激活 |
| POST | `/api/devices/<mac>/rename` | 重命名设备和插口 |
| POST | `/api/devices/<mac>/countdown` | 本地倒计时 |
| POST | `/api/devices/<mac>/timer` | 设备原生定时任务 |
| GET | `/api/countdowns` | 倒计时列表 |
| DELETE | `/api/countdowns/<id>` | 取消倒计时 |

## 示例

```sh
KEY=$(ssh root@192.168.1.1 'uci get ztc1control.main.api_key')
HOST=192.168.1.1

curl -s -H "Authorization: Bearer $KEY" "http://$HOST:8091/api/info"
curl -s -H "Authorization: Bearer $KEY" "http://$HOST:8091/api/devices"

curl -s -X POST "http://$HOST:8091/api/devices/d0bae463b44a/control" \
  -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
  -d '{"plug_0":{"on":1}}'
```

设备对象包含 `mac`、`device_name`、`ip`、`version`、`power`、`total_time`、
`child_lock`、`led_lock`、`lock_state`（是否已激活）、`online` 和 `plugs`。

插口 `on`：`1` 开、`0` 关、`-1` 未知。

## 错误

| 状态码 | 含义 |
| --- | --- |
| 200 | 成功 |
| 400 | 参数/JSON 错误 |
| 401 | Key 缺失或错误 |
| 404 | 设备或任务不存在 |
| 502 | 命令发送失败 |
| 503 | API Key 未配置 |

返回体失败时包含 `"ok": false` 和 `"error"`。
