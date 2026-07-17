#!/usr/bin/env python3
"""
ProxyCat 配置生成器
运行: python setup.py
它会问你机场订阅 URL,生成 config.yaml
"""

import yaml
import sys
import os

CONFIG_TEMPLATE = {
    "server": {
        "host": "0.0.0.0",
        "port": 8080,
        "tunnel": {
            "enabled": True,
            "username": "",
            "password": "",
            "protocol": "http",
        },
    },
    "web": {
        "host": "0.0.0.0",
        "port": 8081,
        "username": "admin",
        "password": "proxyadmin",
        "theme": "dark",
    },
    "subscriptions": [],
    "scheduler": {
        "min_nodes": 3,
        "mode": "least_ping",
        "max_latency": 5000,
        "health_check_interval": 60,
    },
    "filter": {"include": [], "exclude": ["倍率", "测试", "过期"]},
    "logging": {
        "level": "info",
        "file": "/app/logs/proxycat.log",
        "max_size_mb": 100,
    },
}

print("=== ProxyCat 配置生成器 ===\n")

airports = []
n = int(input("你有几个机场订阅? ").strip() or "1")

for i in range(n):
    name = input(f"[{i+1}] 机场名称(随意,比如 美国机场): ").strip()
    url = input(f"[{i+1}] 订阅 URL: ").strip()
    if not url:
        print(f"  [-] 跳过 {name}: URL 为空")
        continue
    airports.append({"name": name, "url": url, "type": "auto"})

if not airports:
    print("[-] 你没填任何机场,退出")
    sys.exit(1)

CONFIG_TEMPLATE["subscriptions"] = airports

with open("config/config.yaml", "w", encoding="utf-8") as f:
    yaml.dump(CONFIG_TEMPLATE, f, allow_unicode=True, sort_keys=False)

print(f"\n[+] 生成了 {len(airports)} 个机场配置到 config/config.yaml")
print("[+] 现在运行: docker-compose up -d")
print("[+] Web UI: http://your-host:8081")
print("[+] 隧道入口: http://your-host:8080")
