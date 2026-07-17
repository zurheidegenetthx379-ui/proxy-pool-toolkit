.PHONY: help zu1k proxycat aggregator status clean

# 一键启停
# 用法:
#   make zu1k        # 进入 zu1k 目录
#   make start       # 启动默认项目(zu1k)
#   make all-start   # 三个都起(改端口)
#   make status      # 看所有容器

SHELL := /bin/bash

.DEFAULT_GOAL := help

help:
	@echo "代理池一键工具箱 - 命令"
	@echo ""
	@echo "  make zu1k         → 进 zu1k 目录"
	@echo "  make proxycat     → 进 proxycat 目录"
	@echo "  make aggregator   → 进 aggregator 目录"
	@echo ""
	@echo "  make start        → 启动 zu1k(docker-compose up -d)"
	@echo "  make stop         → 停止 zu1k"
	@echo "  make restart      → 重启 zu1k"
	@echo "  make logs         → 看 zu1k 实时日志"
	@echo "  make status       → 看各子系统状态"
	@echo "  make clean        ⚠ 清所有数据"
	@echo ""

zu1k:
	cd zu1k-proxypool && $$SHELL -i

proxycat:
	cd proxycat && $$SHELL -i

aggregator:
	cd aggregator && $$SHELL -i

start:
	cd zu1k-proxypool && docker-compose up -d
	@echo "[+] zu1k-proxypool 启动了: http://localhost:12580"

stop:
	cd zu1k-proxypool && docker-compose down

restart:
	cd zu1k-proxypool && docker-compose restart

logs:
	cd zu1k-proxypool && docker-compose logs -f

status:
	@echo "=== 容器状态 ==="
	docker ps --filter "name=zu1k\|name=proxycat\|name=aggregator" \
		--format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}"
	@echo ""
	@echo "=== 端口监听 ==="
	for p in 12580 8080 8081 7890; do \
		if curl -s -o /dev/null -w "%{http_code}" "http://localhost:$$p" | grep -q "[23]"; then \
			echo "  [+] port $$p: UP"; \
		else \
			echo "  [-] port $$p: DOWN"; \
		fi; \
	done

clean:
	"!! 这将删掉所有节点数据 !!"
	read -p "确认(y/n)? " ans && [ "$$ans" = "y" ] && \
		(cd zu1k-proxypool && docker-compose down -v) && \
		(cd proxycat && docker-compose down -v) && \
		(cd aggregator && docker-compose down -v)
