#!/bin/bash
# ============================================
#  代理池一键工具箱 - Linux/Mac 管理脚本
#  海鸥出品 | 废物也能用
# ============================================

set -e
cd "$(dirname "$0")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

banner() {
    echo -e "${CYAN}"
    echo "  ╔══════════════════════════════════════╗"
    echo  "  ║    代理池一键工具箱 - Linux/Mac      ║"
    echo  "  ║    海鸥出品 | 废物也能用             ║"
    echo  "  ╚══════════════════════════════════════╝"
    echo -e "${NC}"
}

start_zu1k() {
    echo -e "${YELLOW}[*] 启动 zu1k-proxypool ...${NC}"
    cd zu1k-proxypool
    docker-compose up -d
    cd ..
    echo -e "${GREEN}[+] 启动完成!${NC}"
    echo -e "    Web UI:       ${CYAN}http://localhost:12580${NC}"
    echo -e "    Clash 订阅:    ${CYAN}http://localhost:12580/clash/config.yaml${NC}"
    echo -e "    全协议订阅:    ${CYAN}http://localhost:12580/sub${NC}"
    echo -e "    隧道代理:      ${CYAN}http://localhost:12580/tunnel${NC}"
}

start_proxycat() {
    echo -e "${YELLOW}[*] 启动 ProxyCat ...${NC}"
    cd proxycat
    docker-compose up -d
    cd ..
    echo -e "${GREEN}[+] 启动完成!${NC}"
    echo -e "    Web UI:       ${CYAN}http://localhost:8081${NC} (admin/proxyadmin)"
    echo -e "    隧道代理:      ${CYAN}http://localhost:8080${NC}"
}

start_aggregator() {
    echo -e "${YELLOW}[*] 启动 aggregator ...${NC}"
    cd aggregator
    docker-compose up -d
    cd ..
    echo -e "${GREEN}[+] 启动完成!${NC}"
    echo -e "    Web UI + API: ${CYAN}http://localhost:7890${NC}"
    echo -e "    Clash 订阅:    ${CYAN}http://localhost:7890/clash${NC}"
    echo -e "    Surge 订阅:    ${CYAN}http://localhost:7890/surge${NC}"
}

status() {
    echo -e "\n${CYAN}=== 容器状态 ===${NC}"
    docker ps --filter "name=zu1k\|name=proxycat\|name=aggregator" \
        --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null \
        || echo "  (无运行中的容器)"

    echo -e "\n${CYAN}=== 端口检测 ===${NC}"
    for p in 12580 8080 8081 7890; do
        code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$p" 2>/dev/null || echo "000")
        if [[ "$code" =~ ^[23] ]]; then
            echo -e "  ${GREEN}[+]${NC} port $p: UP (HTTP $code)"
        else
            echo -e "  ${RED}[-]${NC} port $p: DOWN"
        fi
    done
    echo ""
}

stop_all() {
    echo -e "${YELLOW}[*] 停止所有 ...${NC}"
    (cd zu1k-proxypool && docker-compose down 2>/dev/null || true)
    (cd proxycat && docker-compose down 2>/dev/null || true)
    (cd aggregator && docker-compose down 2>/dev/null || true)
    echo -e "${GREEN}[+] 已停止${NC}"
}

edit_subs() {
    echo -e "\n${CYAN}=== 编辑订阅 ===${NC}"
    echo "  [1] zu1k-proxypool 订阅源 (sources.txt)"
    echo "  [2] ProxyCat 配置 (config.yaml)"
    echo "  [3] aggregator 配置 (config.yaml)"
    read -rp "选一个: " subchoice
    case $subchoice in
        1) ${EDITOR:-nano} zu1k-proxypool/config/sources.txt ;;
        2) ${EDITOR:-nano} proxycat/config/config.yaml ;;
        3) ${EDITOR:-nano} aggregator/config/config.yaml ;;
    esac
}

logs_menu() {
    echo -e "\n${CYAN}=== 查看日志 ===${NC}"
    echo "  [1] zu1k-proxypool"
    echo "  [2] ProxyCat"
    echo "  [3] aggregator"
    read -rp "选一个: " logchoice
    case $logchoice in
        1) cd zu1k-proxypool && docker-compose logs -f ; cd .. ;;
        2) cd proxycat && docker-compose logs -f ; cd .. ;;
        3) cd aggregator && docker-compose logs -f ; cd .. ;;
    esac
}

# 命令行模式(直接执行)
case "${1:-}" in
    zu1k)      start_zu1k ;;
    proxycat)  start_proxycat ;;
    aggregator) start_aggregator ;;
    status)    status ;;
    stop)      stop_all ;;
    edit)      edit_subs ;;
    logs)      logs_menu ;;
    *)
        # 交互模式
        while true; do
            banner
            echo "  [1] 启动 zu1k-proxypool (推荐,Clash 订阅)"
            echo "  [2] 启动 ProxyCat (隧道代理,中文)"
            echo "  [3] 启动 aggregator (一站式聚合)"
            echo "  [4] 查看状态"
            echo "  [5] 停止所有"
            echo "  [6] 编辑订阅源"
            echo "  [7] 查看日志"
            echo "  [0] 退出"
            echo ""
            read -rp "选一个: " choice
            case $choice in
                1) start_zu1k ;;
                2) start_proxycat ;;
                3) start_aggregator ;;
                4) status ;;
                5) stop_all ;;
                6) edit_subs ;;
                7) logs_menu ;;
                0) exit 0 ;;
            esac
            echo ""
            read -rp "按回车继续..."
        done
        ;;
esac
