# zu1k/proxypool 使用说明

## Quick Start (5分钟)

```bash
# 1. 编辑订阅源
notepad config/sources.txt

# 2. 启动
docker-compose up -d

# 3. 看日志等配置生效
docker-compose logs -f
# 过30秒看到 "fetch ok" 就成功了

# 4. 订阅地址
# Web UI:        http://localhost:12580/
# Clash:         http://localhost:12580/clash/config.yaml
# 全协议:         http://localhost:12580/sub
# Tunnel入口:    http://localhost:12580/tunnel
```

## 浏览器看到什么

打开 `http://localhost:12580/`:
- 左侧导航:节点列表 / 健康状态 / 配置
- 中间:所有节点名/IP/协议/延迟
- 顶部:订阅地址列表,复制直接贴进客户端

## GPT 注册场景最佳实践

### 策略A:直接用 Clash 订阅(简单)
1. Clash Verge / Mihomo 客户端
2. 粘贴 `http://localhost:12580/clash/config.yaml`
3. 每次注册前在 Clash 里点"重新订阅"
4. 手动切换不同地区的节点(每个号换一个节点注册)

### 策略B:固定隧道地址(最稳,推荐)
1. `http://localhost:12580/tunnel` 填入浏览器/程序代理
2. 后端自动负载均衡,哪个活用哪个
3. 配合身份验证(Proxifier 按进程切换规则,每个浏览器窗口走不同节点)

### 策略C:按进程分流(专业)
- 用 Proxifier + 规则集
- GoLogin Profile 1 → 指定 US 节点
- GoLogin Profile 2 → 指定 GB 节点
- zu1k 的 Tunnel 模式 + URL 参数指定地区: `http://localhost:12580/tunnel?region=US`

## 常见问题

**Q:连不上,日志报 fetch error**
A:机场订阅可能过期了,检查 url 是否失效。HTTPS 链接要确认机场没墙。

**Q:节点很多但延迟巨高(5000ms+)**
A:默认健康检查 url 是 gstatic(国外),如果 VPS 在国内需要换 config.yaml 的 health_check.url:
```yaml
health_check:
  url: https://www.gstatic.com/generate_204       # 国外 VPS
  url: https://connect.rom.miui.com/generate_204   # 国内 VPS
```

**Q:想要更多公开代理(不靠机场)**
A:把 `cron_enabled: true` 打开,定期爬公开源。但公开源质量良莠不齐,注册用不推荐。

**Q:想让 Web UI 需要密码**
A:把 `docker-compose.yml` 的 PROXY_USER/PROXY_PASS 填上:
```yaml
environment:
  PROXY_USER: admin
  PROXY_PASS: your_strong_password
```

**Q:数据存哪了**
A:SQLite 在 `data/proxypool.db`,容器删了数据就没了。持久化用已挂载 volume(当前 docker-compose 已配好)。

---

更多信息看官方 Wiki: https://github.com/zu1k/proxypool/wiki
