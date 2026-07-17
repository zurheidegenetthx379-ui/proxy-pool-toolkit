# aggregator 使用说明

## Quick Start

```bash
# 1. 编辑订阅
notepad config/config.yaml

# 2. 启动(纯 aggregator,Caddy 可选)
docker-compose up -d aggregator
# 要加 Caddy: docker-compose up -d

# 3. 看日志(等爬完第一批节点)
docker-compose logs -f

# 4. 访问
#    Web UI + API: http://your-host:7890
#    Clash 订阅:    http://your-host:7890/clash
#    Surge 订阅:    http://your-host:7890/surge
#    (开了 Caddy) Clash: http://your-host/v1/clash/sub
```

## 核心功能

aggregator 之所以强(6707⭐),是因为它**不只是管机场订阅**,还会:

1. **自动爬取公开代理** — 开了以后你不用机场也能跑
2. **全协议支持** — SS/SSR/VMess/Trojan/Socks/HTTPS 全吃
3. **多订阅去重合并** — 两个机场的节点自动去重(按国家/名字/IP)
4. **域名解析节点** — 一个机场域名对应多个 IP 段,自动展开
5. **极速测速 + 排序** — 按延迟排,第一个即最优
6. **规则路由模板生成** — 直接生成带国内直连/广告拦截的完整 Clash 配置

## GPT 注册场景最佳实践

### 高质量池(推荐只开机场订阅)
```yaml
crawl:
  enabled: false        # 关闭公开爬取,只用机场
```

### 纯公开免费 (穷,不推荐开)
```yaml
crawl:
  enabled: true
  # 开上面挑的公开源,做兜底池
```

然后注册时配合 GoLogin:
- GoLogin Profile 配置走 `http://your-host:7890/clash`
- 每个 Profile 选一个不同国家的节点
- 同一机场的多地域节点互相隔离

## API 调用

```bash
# 拿到 Clash 配置
curl http://localhost:7890/clash -o clash.yaml

# 拿 Surge 订阅
curl http://localhost:7890/surge

# 看节点 JSON(所有协议)
curl http://localhost:7890/sub?target=base64 | base64 -d

# 按地区过滤
curl "http://localhost:7890/clash?regex=US|United"
curl "http://localhost:7890/surge?regex=HK|Hong"
```

## 与 zu1k/ProxyCat 的区别

| | aggregator | zu1k | ProxyCat |
|--|-----------|------|----------|
| 爬公开源 | ✅核心功能 | 有但弱 | ❌ |
| 隧道入口(固定地址) | ❌ | ✅ | ✅ |
| 专业 Clash 配置生成 | ✅顶级 | 有 | 基础 |
| 节点测速排序 | ✅ | ✅ | ✅ |
| 中文版友好 | 中 | 弱 | 强 |
| 上手难度 | 中 | 低 | 低 |
| **最适合** | 需要大量公开代理的场景 | 注册/Clash生态友好 | 纯隧道运维 |

---

官方 Wiki: https://github.com/wzdnzd/aggregator/wiki
