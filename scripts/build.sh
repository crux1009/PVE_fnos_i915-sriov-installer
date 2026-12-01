#!/usr/bin/env bash
set -euo pipefail

# 从 strongtz/i915-sriov-dkms 上游源码重建飞牛 FPK
# 依赖：curl、tar、飞牛 fnpack（需在 PATH 中）

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="2026.11.26"
UPSTREAM_URL="https://codeload.github.com/strongtz/i915-sriov-dkms/tar.gz/refs/tags/${VERSION}"
WORK_DIR="${ROOT}/.build"
APP_DIR="${ROOT}/installer"
SRC_DIR="${WORK_DIR}/src"
SOURCE_TAR="${APP_DIR}/app/bin/i915-sriov-dkms-${VERSION}.tar.gz"

if ! command -v curl >/dev/null 2>&1; then
    echo "缺少 curl，请先安装。" >&2
    exit 1
fi
if ! command -v tar >/dev/null 2>&1; then
    echo "缺少 tar，请先安装。" >&2
    exit 1
fi
if ! command -v fnpack >/dev/null 2>&1; then
    echo "缺少 fnpack，请将飞牛应用打包工具加入 PATH。" >&2
    exit 1
fi

echo "==> 下载上游源码 ${VERSION}"
mkdir -p "${WORK_DIR}" "${APP_DIR}/app/bin"
curl -L --fail --retry 3 -o "${WORK_DIR}/upstream.tar.gz" "${UPSTREAM_URL}"

echo "==> 解压并去掉 GitHub 顶层目录"
rm -rf "${SRC_DIR}"
mkdir -p "${SRC_DIR}"
tar xzf "${WORK_DIR}/upstream.tar.gz" -C "${SRC_DIR}" --strip-components=1

echo "==> 生成 DKMS 源码包"
rm -f "${SOURCE_TAR}"
tar czf "${SOURCE_TAR}" -C "${SRC_DIR}" .

echo "==> 使用 fnpack 打包"
cd "${ROOT}"
fnpack build -d "${APP_DIR}"

echo "完成：${ROOT}/i915-sriov-installer.fpk"
