#!/bin/bash
# zu1k-proxypool 管理脚本
# 用法: ./manage.sh {start|stop|restart|status|logs|update|clean}

cd "$(dirname "$0")"

case "$1" in
    start)
        echo "[*] 启动 proxypool ..."
        docker-compose up -d
        echo "[+] 启动完成,访问: http://localhost:12580"
        ;;
    stop)
        echo "[*] 停止 proxypool ..."
        docker-compose down
        ;;
    restart)
        echo "[*] 重启(会重新拉订阅) ..."
        docker-compose restart
        sleep 3
        echo "[+] 完成"
        ;;
    status)
        echo "=== 容器状态 ==="
        docker-compose ps
        echo ""
        echo "=== 最近20行日志 ==="
        docker-compose logs --tail=20
        ;;
    logs)
        docker-compose logs -f
        ;;
    update)
        echo "[*] 拉最新镜像 ..."
        docker-compose pull
        docker-compose up -d
        echo "[+] 更新完成,重启中 ..."
        sleep 5
        docker-compose logs --tail=10
        ;;
    clean)
        echo "!! 将删除所有节点数据,确认(y/n)? "
        read ans
        if [ "$ans" = "y" ]; then
            docker-compose down -v
            rm -rf data/proxypool.db
            echo "[+] 已清理,重新启动会自动重建节点池"
        fi
        ;;
    *)
        echo "用法: $0 {start|stop|restart|status|logs|update|clean}"
        exit 1
        ;;
esac
