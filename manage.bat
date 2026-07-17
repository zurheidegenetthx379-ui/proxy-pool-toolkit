@echo off
chcp 65001 >nul
REM ============================================
REM  代理池一键部署 - Windows 管理脚本
REM  海鸥出品 | 废物也能用
REM ============================================

setlocal enabledelayedexpansion

set "ROOT=%~dp0"
cd /d "%ROOT%"

:menu
cls
echo ============================================
echo   代理池一键工具箱 - Windows
echo ============================================
echo.
echo   [1] 启动 zu1k-proxypool (推荐,Clash 订阅)
echo   [2] 启动 ProxyCat (隧道代理,中文)
echo   [3] 启动 aggregator (一站式聚合)
echo   [4] 查看状态
echo   [5] 停止所有
echo   [6] 编辑订阅源
echo   [7] 查看日志
echo   [0] 退出
echo.
echo ============================================
set /p choice="选一个: "

if "%choice%"=="1" goto start_zu1k
if "%choice%"=="2" goto start_proxycat
if "%choice%"=="3" goto start_aggregator
if "%choice%"=="4" goto status
if "%choice%"=="5" goto stop_all
if "%choice%"=="6" goto edit_subs
if "%choice%"=="7" goto logs
if "%choice%"=="0" goto end
goto menu

:start_zu1k
echo.
echo [*] 启动 zu1k-proxypool ...
cd zu1k-proxypool
docker-compose up -d
cd ..
echo.
echo [+] 启动完成!
echo     Web UI:       http://localhost:12580
echo     Clash 订阅:    http://localhost:12580/clash/config.yaml
echo     全协议订阅:    http://localhost:12580/sub
echo     隧道代理:      http://localhost:12580/tunnel
echo.
pause
goto menu

:start_proxycat
echo.
echo [*] 启动 ProxyCat ...
cd proxycat
docker-compose up -d
cd ..
echo.
echo [+] 启动完成!
echo     Web UI:       http://localhost:8081 (admin/proxyadmin)
echo     隧道代理:      http://localhost:8080
echo.
pause
goto menu

:start_aggregator
echo.
echo [*] 启动 aggregator ...
cd aggregator
docker-compose up -d
cd ..
echo.
echo [+] 启动完成!
echo     Web UI + API: http://localhost:7890
echo     Clash 订阅:    http://localhost:7890/clash
echo     Surge 订阅:    http://localhost:7890/surge
echo.
pause
goto menu

:status
echo.
echo === 容器状态 ===
docker ps --filter "name=zu1k^|name=proxycat^|name=aggregator" --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}"
echo.
echo === 端口检测 ===
for %%p in (12580 8080 8081 7890) do (
    curl -s -o nul -w "%%{http_code}" http://localhost:%%p > nul 2>&1
    if !errorlevel! equ 0 (
        echo   [+] port %%p: UP
    ) else (
        echo   [-] port %%p: DOWN
    )
)
echo.
pause
goto menu

:stop_all
echo.
echo [*] 停止所有 ...
cd zu1k-proxypool && docker-compose down 2>nul
cd ..\proxycat && docker-compose down 2>nul
cd ..\aggregator && docker-compose down 2>nul
cd ..
echo [+] 已停止
pause
goto menu

:edit_subs
echo.
echo === 编辑订阅 ===
echo   [1] zu1k-proxypool 订阅源
echo   [2] ProxyCat 配置
echo   [3] aggregator 配置
set /p subchoice="选一个: "
if "%subchoice%"=="1" notepad zu1k-proxypool\config\sources.txt
if "%subchoice%"=="2" notepad proxycat\config\config.yaml
if "%subchoice%"=="3" notepad aggregator\config\config.yaml
goto menu

:logs
echo.
echo === 查看日志 ===
echo   [1] zu1k-proxypool
echo   [2] ProxyCat
echo   [3] aggregator
set /p logchoice="选一个: "
if "%logchoice%"=="1" (
    cd zu1k-proxypool && docker-compose logs -f
)
if "%logchoice%"=="2" (
    cd proxycat && docker-compose logs -f
)
if "%logchoice%"=="3" (
    cd aggregator && docker-compose logs -f
)
cd ..
goto menu

:end
exit /b 0
