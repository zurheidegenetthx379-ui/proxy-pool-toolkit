# ProxyCat 使用说明

## Quick Start (5分钟)

```bash
# 1. 快速生成配置(推荐)
python setup.py
# 它会问你有几个机场,填名字和 URL 就行

# 或者手动编辑:
notepad config/config.yaml

# 2. 启动
docker-compose up -d

# 3. 看日志
docker-compose logs -f

# 4. Web 管理面板
#    地址: http://your-VPS-IP:8081
#    账号: admin
#    密码: proxyadmin

# 5. 隧道入口(给浏览器/GoLogin 用)
#    地址: http://your-VPS-IP:8080
#    协议: HTTP/SOCKS5
```

## Web UI 能干啥

打开 `http://your-host:8081` 后看到:
- **仪表盘**: 节点总数 / 在线 / 平均延迟 / 累计请求数
- **节点列表**: 按国家色块,点节点可禁启用 / 测延迟
- **订阅管理**: 随时加新的机场 URL,点'应用'自动拉新节点
- **流量统计**: 哪个机场用了多少,一目了然
- **规则设置**: 地区分流(美国节点只响应美国注册脚本之类)

## GPT 注册最佳实践

### 场景1:简单模式
1. Windows 装 Proxifier
2. 创建规则:GoLogin.exe → 走 http://your-VPS:8080(隧道)
3. ProxyCat 后端自己调度最优节点,你不用管

### 场景2:按国家分流
- 配置 ProxyCat 规则:
  - GoLogin Profile 1 → 强制 US 节点
  - GoLogin Profile 2 → 强制 GB 节点
- URL 加参数:`http://your-VPS:8080?region=US&session=profile1`

### 场景3:Clash + ProxyCat 联用
- ProxyCat 做入口(固定地址)
- Clash 做客户端(规则分流国内/国外)
- Proxifier 导 GoLogin 流量 → ProxyCat tunnel
- 剩下的直连

## 隐私/安全

远程推荐开启 Web UI 和 tunnel 的账号密码:
```json
"tunnel": {
    "username": "regbot",
    "password": "Very$ecret2025!"
}
```
```yaml
web:
  username: admin
  password: Very$ecret2025!
```

## 故障排查

```bash
# 看节点是否拉到了
docker-compose logs proxycat | grep "fetched\|node\|订阅"

# 测隧道是否通的
curl -x http://localhost:8080 https://api.ipify.org
# 输出的 IP = 你的机场 IP 就是通的

# 测 Web UI
curl -u admin:proxyadmin http://localhost:8081/api/status
```

---

官方 Wiki: https://github.com/honmashironeko/ProxyCat/wiki
