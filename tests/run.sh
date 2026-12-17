#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
check() { # name, expected-exit, command...
    local name="$1" want="$2"
    shift 2
    local got=0
    "$@" >/dev/null 2>&1 || got=$?
    if [[ "${got}" == "${want}" ]]; then
        echo "ok - ${name}"
    else
        echo "FAIL - ${name} (exit ${got}, want ${want})"
        fail=1
    fi
}

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

bash scripts/packages-for.sh 25.12 x86-64 >"${tmp}/packages.txt"
grep -Ev '^-' "${tmp}/packages.txt" | sed 's/$/ 1.0-r1/' >"${tmp}/full.manifest"
check "assert-manifest accepts complete manifest" 0 \
    bash scripts/assert-manifest.sh "${tmp}/full.manifest" "${tmp}/packages.txt"
grep -v '^luci-app-nikki ' "${tmp}/full.manifest" >"${tmp}/missing.manifest"
check "assert-manifest rejects missing package" 1 \
    bash scripts/assert-manifest.sh "${tmp}/missing.manifest" "${tmp}/packages.txt"
{
    cat "${tmp}/full.manifest"
    echo "dnsmasq 2.90-r1"
} >"${tmp}/both.manifest"
check "assert-manifest rejects dnsmasq coexistence" 1 \
    bash scripts/assert-manifest.sh "${tmp}/both.manifest" "${tmp}/packages.txt"

echo "abc123  zerowrt-25.12.6-x86-64-generic-squashfs-combined.img.gz" >"${tmp}/sums"
notes="$(bash scripts/release-notes.sh 25.12.6 "${tmp}/sums")"
for needle in "ZeroWrt v25.12.6" "10.0.0.1" "abc123"; do
    if grep -qF "${needle}" <<<"${notes}"; then
        echo "ok - release notes contain ${needle}"
    else
        echo "FAIL - release notes missing ${needle}"
        fail=1
    fi
done

dupes=""
for arch in x86-64 rockchip-armv8; do
    d="$(bash scripts/packages-for.sh 25.12 "${arch}" | sort | uniq -d)"
    [[ -z "${d}" ]] || dupes="${dupes} ${arch}:${d}"
done
if [[ -z "${dupes}" ]]; then
    echo "ok - package list has no duplicates"
else
    echo "FAIL - duplicate packages: ${dupes}"
    fail=1
fi

pkgs24="$(bash scripts/packages-for.sh 24.10 rockchip-armv8)"
pkgs_x86="$(bash scripts/packages-for.sh 25.12 x86-64)"
if grep -qx "kmod-hwmon-pwmfan" <<<"${pkgs24}" && ! grep -qE "^(ddns-scripts-aliyun|kmod-tcp-bbr3|kmod-igc)$" <<<"${pkgs24}" \
    && grep -qx "kmod-tcp-bbr3" <<<"${pkgs_x86}" && grep -qx "kmod-igc" <<<"${pkgs_x86}"; then
    echo "ok - packages-for 24.10/rockchip adjusts set"
else
    echo "FAIL - packages-for 24.10/rockchip"
    fail=1
fi

exit "${fail}"
