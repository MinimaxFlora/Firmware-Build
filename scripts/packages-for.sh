#!/usr/bin/env bash
set -euo pipefail

# Usage: packages-for.sh <series> <arch>
# Merges config/packages.common with the per-arch list; apk-only and
# 25.x-only entries do not exist on 24.10 and are dropped there.
series="${1:?series required}"
arch="${2:?arch required}"
cd "$(dirname "$0")/.."

case "${arch}" in
x86-64) list="config/packages.x86_64" ;;
rockchip-armv8) list="config/packages.rockchip" ;;
*)
    echo "unknown arch: ${arch}" >&2
    exit 1
    ;;
esac

grep -hEv '^(#|$)' config/packages.common "${list}" | while IFS= read -r pkg; do
    if [[ "${series}" == "24.10" ]]; then
        case "${pkg}" in
        apk-openssl | luci-i18n-package-manager-zh-cn | ddns-scripts-aliyun) continue ;;
        esac
    fi
    echo "${pkg}"
done
