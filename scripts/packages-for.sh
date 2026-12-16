#!/usr/bin/env bash
set -euo pipefail

# Usage: packages-for.sh <series> <arch>
# Prints the package set for one build target, one package per line.
# Per-architecture lists live in config/x86_64.config and
# config/rockchip.config (autocore-x86 vs autocore-arm); the apk-only
# entries do not exist on 24.10 (opkg) and are dropped here.
series="${1:?series required}"
arch="${2:?arch required}"
cd "$(dirname "$0")/.."

case "${arch}" in
x86-64) list="config/x86_64.config" ;;
rockchip-armv8) list="config/rockchip.config" ;;
*)
    echo "unknown arch: ${arch}" >&2
    exit 1
    ;;
esac

grep -Ev '^(#|$)' "${list}" | while IFS= read -r pkg; do
    if [[ "${series}" == "24.10" ]]; then
        case "${pkg}" in
        apk-openssl | luci-i18n-package-manager-zh-cn | ddns-scripts-aliyun) continue ;;
        esac
    fi
    echo "${pkg}"
done
