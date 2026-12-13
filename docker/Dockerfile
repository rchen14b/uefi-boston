# UEFI build environment for uefi-boston (Mu-Silicium).
# Debian bookworm arm64 (native on Apple Silicon — no Rosetta, no emulation
# crashes). Mu-Basetools ships Linux-ARM-64 binaries, and apt installs
# mono-devel + aarch64-targeted toolchain natively on this arch.
FROM --platform=linux/arm64 debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV CI_BUILD=true

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates curl gnupg apt-transport-https \
      mono-devel \
      git build-essential lld uuid-dev nasm \
      gcc-aarch64-linux-gnu \
      python3 python3-git python3-pip python3-venv \
      gettext locales clang llvm cpio libdrm-dev \
      device-tree-compiler; \
    cert-sync /etc/ssl/certs/ca-certificates.crt; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /work
