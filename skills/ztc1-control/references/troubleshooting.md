# 常见问题

## 8091 连接被拒绝

按顺序检查：

1. **API 是否启用**（默认关闭）：
   ```sh
   uci get ztc1control.main.api_enabled
   uci get ztc1control.main.api_port
   ```
   未启用时在 LuCI 的 **Control → zTC1 → 设置** 勾选「启用外部 API」，或：
   ```sh
   uci set ztc1control.main.api_enabled='1'
   uci commit ztc1control
   /etc/init.d/ztc1control restart
   ```

2. **服务是否运行**：
   ```sh
   /etc/init.d/ztc1control status
   netstat -ltn | grep 8091
   ps w | grep uhttpd
   ```

3. **端口是否被其他程序占用**：
   ```sh
   netstat -ltnp | grep 8091
   logread | grep -i ztc1 | tail
   ```
   - 被别的服务占用：在设置里换一个端口。
   - 日志出现 `API port 8091 is already in use`：
     - 1.0.2-r3 之前的版本存在启动瞬间误判；
     - 升级到 r3 或更新，然后重启服务；
     - r3 会先结束自己的旧 API uhttpd，再等待端口释放。

4. **端口冲突检查会拦截保存**：在设置页保存时，如果端口被别的程序占用，
   会弹红色错误并阻止保存。按提示换端口。

## 401 Unauthorized

- 必须带 `Authorization: Bearer <key>`（uhttpd 不转发自定义 `X-API-Key`）。
- 读取当前 Key：
  ```sh
  uci get ztc1control.main.api_key
  ```
- Key 为空时，启用 API 并重启服务会自动生成。
- 不要把 Key 贴到公开日志或仓库。

## 浏览器打开 8091 没反应 / 404

8091 是 JSON API，不是管理页面：

```sh
curl -H "Authorization: Bearer $KEY" http://192.168.1.1:8091/api/info
```

LuCI 管理页面仍在 80 端口：**Control → zTC1**。

## 安装包格式不对

- OpenWrt 24.10：`.ipk`，用 `opkg install`
- OpenWrt 25.12：`.apk`，用 `apk add --allow-untrusted`

`install-package.sh` 会按扩展名选择包管理器；如果系统不匹配会直接报错。

## LuCI 菜单/设置

- 菜单：**Control → zTC1**。
- 设备页右上角「设置」按钮进入设置页。
- 设置页包含启停、UDP 端口、广播地址、API 端口/Key 等。

## 作为 feed 编译

```sh
echo "src-git ztc1control https://github.com/dqsq2e2/luci-app-zTC1Control.git" >> feeds.conf.default
./scripts/feeds update ztc1control
./scripts/feeds install -a -p ztc1control
make package/luci-app-ztc1control/compile V=s
```

软件包是 `all` 架构（apk 为 `noarch`），不依赖目标 CPU 架构。
