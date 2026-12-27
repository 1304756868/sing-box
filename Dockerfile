# 构建阶段
FROM alpine:3.22 AS builder
ARG TARGETARCH
ENV ARCH=$TARGETARCH

# 安装构建依赖
RUN set -ex &&\
  apk add --no-cache wget xz

# 下载并解压 s6-overlay
RUN set -ex &&\
  case "$ARCH" in \
    amd64) S6_ARCH=x86_64 ;; \
    arm64) S6_ARCH=aarch64 ;; \
    armv7) S6_ARCH=armhf ;; \
    *) S6_ARCH=x86_64 ;; \
  esac &&\
  S6_VERSION=v3.2.3.2 &&\
  case "$S6_ARCH" in \
    x86_64) S6_SHA256=e6befcc96a437a3831386ecfc51808c5d3e939dc5fe3c02ae9284599e8aa2408 ;; \
    aarch64) S6_SHA256=b17f17a82e7a515c682a91edaf2ffdabb73f891981b6c1fd712115693a2f8b4c ;; \
    armhf) S6_SHA256=64fc0a4d8917658e6da5f5878e2e410e92b60faf3d39a9bef1452dabe031dd40 ;; \
  esac &&\
  wget -qO /tmp/s6-noarch.tar.xz https://github.com/just-containers/s6-overlay/releases/download/$S6_VERSION/s6-overlay-noarch.tar.xz &&\
  echo "5379750ed30a84bbd2e2dd74847ba6b5bd29cd0b2e3ea2ec58049b57eb2eda12  /tmp/s6-noarch.tar.xz" | sha256sum -c - &&\
  tar -C / -Jx -f /tmp/s6-noarch.tar.xz &&\
  wget -qO /tmp/s6-arch.tar.xz https://github.com/just-containers/s6-overlay/releases/download/$S6_VERSION/s6-overlay-$S6_ARCH.tar.xz &&\
  echo "$S6_SHA256  /tmp/s6-arch.tar.xz" | sha256sum -c - &&\
  tar -C / -Jx -f /tmp/s6-arch.tar.xz &&\
  rm -f /tmp/s6-noarch.tar.xz /tmp/s6-arch.tar.xz

# 运行阶段
FROM alpine:3.22
ARG TARGETARCH
ENV ARCH=$TARGETARCH

# 设置工作目录
WORKDIR /sing-box

# 从构建阶段复制 s6-overlay 文件
COPY --from=builder / /

# 复制初始化脚本
COPY docker_init.sh /sing-box/init.sh

# 安装运行时依赖并生成证书
RUN set -ex &&\
  apk add --no-cache wget nginx bash openssl qrencode coreutils &&\
  mkdir -p /sing-box/cert /sing-box/conf /sing-box/subscribe /sing-box/logs &&\
  chmod +x /sing-box/init.sh &&\
  rm -rf /var/cache/apk/*

CMD [ "./init.sh" ]