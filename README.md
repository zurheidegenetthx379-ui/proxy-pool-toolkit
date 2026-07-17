# 代理池一键部署工具箱

> 2026-07-17 | 海鸥出品 | 直接 `docker-compose up` 废物也能用

针对 **GPT 账号注册 / 需要管理机场订阅并对外提供代理/订阅** 的场景,整合了 GitHub 上最活跃、最接近需求的三个项目。

---

## 30 秒部署

### Windows 用户

```bash
# 双击 manage.bat,选 1 就行
manage.bat
```

### Linux/Mac 用户

```bash
chmod +x manage.sh
./manage.sh
# 选 1 (zu1k-proxypool)
```

### 或者手动

```bash
cd zu1k-proxypool
docker-compose up -d
# 浏览器打开 http://localhost:12580
```

---

## 目录结构

```
proxy-pool-toolkit/
├── zu1k-proxypool/       ⭐ 推荐 #1 | Go | 隧道代理 + Clash 订阅生成 | 4025⭐
├── proxycat/              ⭐ 推荐 #2 | 隧道代理中间件 + Web UI        | 2551⭐
├── aggregator/            ⭐ 推荐 #3 | 一站式聚合 + 爬取 + 测速       | 6707⭐
├── common/
│   ├── Makefile           一键命令
│   └── dockerfile-patches.md  镜像不存在时的自建 Dockerfile
├── manage.sh             Linux/Mac 管理脚本
├── manage.bat            Windows 管理脚本
└── README.md             <- 你在这
```

---

## 项目对比(帮你选型)

| 特性 | zu1k | ProxyCat | aggregator |
|------|------|----------|------------|
| **隧道代理**(固定地址,客户端不动) | ✅ | ✅ | ❌ |
| Clash 订阅生成 | ✅ | ✅ | ✅ |
| Web UI 看节点 | ✅ | ✅ | ✅ |
| 自动爬取公开源 | ✅ | ❌ | ✅ |
| 机场订阅导入 | ✅ | ✅ | ✅ |
| Go 单二进制 | ✅ | ✅ | Python |
| **星数** | 4025 | 2551 | 6707 |
| **中文配置支持** | 部分 | 🌟全中文 | 中文社区 |

**选 zu1k** → 通用、多格式、顶配 Clash 生态。  
**选 ProxyCat** → 纯隧道、中文友好、中小规模够用。  
**选 aggregator** → 想爬公开代理充量、不依赖机场订阅也能活。

---

## 各子系统快速开始

### zu1k-proxypool (推荐)

```bash
cd zu1k-proxypool
# 编辑订阅源
notepad config/sources.txt     # Windows
nano config/sources.txt        # Linux/Mac
# 启动
docker-compose up -d
# 访问
#   Web UI:       http://localhost:12580/
#   Clash 订阅:    http://localhost:12580/clash/config.yaml
#   全协议订阅:    http://localhost:12580/sub
#   隧道代理:      http://localhost:12580/tunnel
```

Clash 客户端粘贴 `http://你的IP:12580/clash/config.yaml` 就完事,节点自动调度。

### ProxyCat

```bash
cd proxycat
# 快速生成配置(推荐)
python setup.py
# 或手动编辑
notepad config/config.yaml
# 启动
docker-compose up -d
# 访问
#   Web UI:       http://localhost:8081 (admin/proxyadmin)
#   隧道代理:      http://localhost:8080
```

### aggregator

```bash
cd aggregator
notepad config/config.yaml
docker-compose up -d
# 访问
#   Web UI + API: http://localhost:7890
#   Clash 订阅:    http://localhost:7890/clash
#   Surge 订阅:    http://localhost:7890/surge
```

---

## 切换不同项目

想换? 停一个起另一个:

```bash
# 当前用 zu1k,换成 ProxyCat:
cd zu1k-proxypool && docker-compose down
cd ../proxycat && docker-compose up -d

# 或者同时跑(改端口就行,看各自 README)
```

---

## 注意事项

1. **机场订阅 url** 建议用带流量信息的那个,不会浪费请求。
2. **数据库**: SQLite 默认走容器内,重启就清。要持久化挂载 `data/` 文件夹(已在 docker-compose 配好)。
3. **外网访问**: 部署在 VPS 上记得开防火墙 12580 / 8080 端口。
4. **注册 GPT 用**: 在 `my-subscriptions.txt` 里加多个机场,节点越多存活率越高。

---

## 故障排查

```bash
# 看订阅是否拉到了
curl -s http://localhost:12580/clash/config.yaml | head -30

# 测延迟
curl -o /dev/null -w "%{time_total}\n" --proxy http://localhost:12580 https://www.google.com

# 重启(刷订阅)
docker-compose restart

# 彻底重来(清节点缓存)
docker-compose down -v && docker-compose up -d
```

---

## 进阶:同时跑多个(改端口)

```yaml
# 在对应 docker-compose.yml 里改 ports 映射
# zu1k:     12580:12580 → 12580:12580
# ProxyCat: 8080:8080   → 8082:8080
# aggregator: 7890:7890 → 7891:7890
```

---

以上,部署完直接浏览器打开复制订阅链接就行。废物也能 10 分钟搞定。

有问题看各子目录的 README.md,里面有详细文档。
