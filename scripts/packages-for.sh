#!/usr/bin/env bash
set -euo pipefail

# Usage: packages-for.sh <series> <arch>
# Series-specific lists keep packages that exist in only one series
# (for example ddns-scripts-aliyun on 25.12) out of the other series.
series="${1:?series required}"
arch="${2:?arch required}"
cd "$(dirname "$0")/.."

case "${series}" in
24.10) prefix="24" ;;
25.12) prefix="25" ;;
*)
    echo "unknown series: ${series}" >&2
    exit 1
    ;;
esac

case "${arch}" in
x86-64) list="config/${prefix}-config-musl-x86_64" ;;
rockchip-armv8) list="config/${prefix}-config-musl-rockchip" ;;
*)
    echo "unknown arch: ${arch}" >&2
    exit 1
    ;;
esac

grep -hEv '^(#|$)' "config/${prefix}-config-common" "${list}"
