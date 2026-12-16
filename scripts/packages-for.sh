#!/usr/bin/env bash
set -euo pipefail

# Usage: packages-for.sh <series> <arch>
# Prints the package set for one build target, one package per line.
# config/packages.txt is written for 25.12 / x86-64; the apk-only entries
# do not exist on 24.10 (opkg) and autocore is per-architecture, so both
# are adjusted here instead of forking the list.
series="${1:?series required}"
arch="${2:?arch required}"
cd "$(dirname "$0")/.."

grep -v '^#' config/packages.txt | grep -v '^$' | while IFS= read -r pkg; do
    if [[ "${series}" == "24.10" ]]; then
        case "${pkg}" in
        apk-openssl | luci-i18n-package-manager-zh-cn) continue ;;
        esac
    fi
    if [[ "${arch}" == "rockchip-armv8" && "${pkg}" == "autocore-x86" ]]; then
        pkg="autocore-arm"
    fi
    echo "${pkg}"
done
