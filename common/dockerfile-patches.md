# Dockerfile 补丁库
# 有些项目 Docker 镜像不存在或过时,可以用这些自带 Dockerfile 二次构建
#
# zu1k/proxypool 官方没有 Dockerfile,需要自建:

# zu1k-proxypool/Dockerfile
# 基于 golang alpine 构建二进制 → 扔进 alpine
# 用法: docker build -t zu1k-proxypool:local .

# ========================================
# zu1k-proxypool/Dockerfile
# ========================================
# FROM golang:1.21-alpine AS builder
#
# RUN apk add --no-cache git make
# WORKDIR /build
# RUN git clone --depth 1 https://github.com/zu1k/proxypool.git .
# RUN CGO_ENABLED=0 go build -o proxypool -trimpath -ldflags '-s -w' .
#
# FROM alpine:3.19
# RUN apk add --no-cache ca-certificates tzdata
# WORKDIR /app
# COPY --from=builder /build/proxypool .
# COPY config.yaml ./config.yaml
# COPY sources.txt  ./config/sources.txt
# VOLUME ["/app/data","/app/config"]
# EXPOSE 12580 8080
# ENTRYPOINT ["./proxypool"]
# CMD ["-c", "config.yaml"]
# ========================================

# ========================================
# proxycat/Dockerfile (同上自建版本)
# ========================================
# FROM golang:1.21-alpine AS builder
#
# RUN apk add --no-cache git
# WORKDIR /build
# RUN git clone --deep 1 https://github.com/honmashironeko/ProxyCat.git .
# RUN CGO_ENABLED=0 go build -o proxycat .
#
# FROM alpine:3.19
# RUN apk add --no-cache ca-certificates tzdata
# WORKDIR /app
# COPY --from=builder /build/proxycat .
# VOLUME ["/app/config","/app/data","/app/logs"]
# EXPOSE 8080 8081
# ENTRYPOINT ["./proxycat"]

# 说明:
#   如果 docker-compose.yml 的 image 拉不下来(官方镜像不存在),
#   就把上面 Dockerfile 存成 Dockerfile,在 docker-compose.yml 里
#   image 改 成 build: . 即可
