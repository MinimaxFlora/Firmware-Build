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

# manifest assertion: complete list passes, missing package fails
grep -v '^#' config/packages.txt | grep -v '^$' | sed 's/$/ 1.0-r1/' >"${tmp}/full.manifest"
check "assert-manifest accepts complete manifest" 0 \
    bash scripts/assert-manifest.sh "${tmp}/full.manifest" config/packages.txt
grep -v '^luci-app-nikki ' "${tmp}/full.manifest" >"${tmp}/missing.manifest"
check "assert-manifest rejects missing package" 1 \
    bash scripts/assert-manifest.sh "${tmp}/missing.manifest" config/packages.txt
{
    cat "${tmp}/full.manifest"
    echo "dnsmasq 2.90-r1"
} >"${tmp}/both.manifest"
check "assert-manifest rejects dnsmasq coexistence" 1 \
    bash scripts/assert-manifest.sh "${tmp}/both.manifest" config/packages.txt

# release notes carry version, address and checksums
echo "abc123  ZeroWrt-25.12.6-x86-64-generic-squashfs-combined.img.gz" >"${tmp}/sums"
notes="$(bash scripts/release-notes.sh 25.12.6 "${tmp}/sums")"
for needle in "ZeroWrt v25.12.6" "10.0.0.1" "abc123"; do
    if grep -qF "${needle}" <<<"${notes}"; then
        echo "ok - release notes contain ${needle}"
    else
        echo "FAIL - release notes missing ${needle}"
        fail=1
    fi
done

# package list hygiene: no duplicates, no stray whitespace
dupes="$(grep -v '^#' config/packages.txt | grep -v '^$' | sort | uniq -d)"
if [[ -z "${dupes}" ]]; then
    echo "ok - package list has no duplicates"
else
    echo "FAIL - duplicate packages: ${dupes}"
    fail=1
fi

# per-target package set: 24.10 drops apk-only, rockchip swaps autocore
pkgs24="$(bash scripts/packages-for.sh 24.10 rockchip-armv8)"
if grep -qx "autocore-arm" <<<"${pkgs24}" && ! grep -qE "^(apk-openssl|autocore-x86)$" <<<"${pkgs24}"; then
    echo "ok - packages-for 24.10/rockchip adjusts set"
else
    echo "FAIL - packages-for 24.10/rockchip"
    fail=1
fi

exit "${fail}"
