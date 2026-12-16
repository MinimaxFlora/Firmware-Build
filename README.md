<p align="center">
  <img src="assets/banner.jpg" alt="ZeroWrt" width="100%">
</p>

<p align="center">
  <strong>OpenWrt 25.12 · x86-64 · Automated ZeroWrt firmware builds</strong>
</p>

<p align="center">
  <a href="https://github.com/MinimaxFlora/Firmware-Build/actions/workflows/build.yml"><img alt="Build" src="https://github.com/MinimaxFlora/Firmware-Build/actions/workflows/build.yml/badge.svg"></a>
  <a href="https://github.com/MinimaxFlora/Firmware-Build/actions/workflows/qc.yml"><img alt="QC" src="https://github.com/MinimaxFlora/Firmware-Build/actions/workflows/qc.yml/badge.svg"></a>
  <a href="https://github.com/MinimaxFlora/Firmware-Build/releases"><img alt="Release" src="https://img.shields.io/github/v/release/MinimaxFlora/Firmware-Build?label=release&color=blue"></a>
  <a href="https://github.com/MinimaxFlora/Firmware-Build/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/MinimaxFlora/Firmware-Build?label=stars&color=yellow"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/license-MIT-green"></a>
  <img alt="OpenWrt" src="https://img.shields.io/badge/OpenWrt-25.12-00A98F?logo=openwrt&logoColor=white">
</p>

<p align="center">
  <a href="README_zh.md">简体中文</a> · <a href="README_zh_TW.md">繁體中文</a> · <a href="README.md">English</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a>
</p>

---

**Firmware-Build** builds the **ZeroWrt** firmware: a ready-to-flash OpenWrt image for x86-64, produced entirely by GitHub Actions from the official ImageBuilder. Every release tag mirrors the OpenWrt version it was built from — `v25.12.6` is OpenWrt 25.12.6.

## ✨ Highlights

|  |  |
| --- | --- |
| 🔄 **Auto version detection** | The workflow detects the latest OpenWrt 25.12.x point release daily and builds only when a new one appears |
| 📦 **Official ImageBuilder** | Built with [gh-action-imagebuilder](https://github.com/MinimaxFlora/gh-action-imagebuilder) from the official tarball, sha256-verified — no Docker, no full source compile |
| 🌐 **Signed package feeds** | Third-party packages come from the signed [openwrt_helloworld](https://github.com/MinimaxFlora/openwrt_helloworld) and [openwrt_package](https://github.com/MinimaxFlora/openwrt_package) feeds; the shared signing key is pre-installed |
| 🧾 **Verified contents** | The build fails unless every package in `config/packages.txt` is present in the firmware manifest |
| 🏷️ **Traceable releases** | Tag and release are named after the OpenWrt version, with SHA256 sums and the full package manifest attached |

## ⬇️ Download & flash

Grab the latest image from [Releases](https://github.com/MinimaxFlora/Firmware-Build/releases), verify it against `sha256sums.txt`, then flash the `*-squashfs-combined.img.gz` (BIOS) or `*-squashfs-combined-efi.img.gz` (UEFI) image with your usual tool.

## ⚙️ Defaults

|  |  |
| --- | --- |
| Management address | `10.0.0.1` |
| Username / password | `root` / `password` — **change it right after first login** |
| Web server / theme | nginx + LuCI, Argon theme |
| Rootfs size | 1024 MB |
| Target | x86-64, generic profile |

## 📦 Included packages

The full expected set lives in [`config/packages.txt`](config/packages.txt) and is asserted against the manifest on every build:

- `dnsmasq-full`
- `luci-compat`
- `ip-full`
- `kmod-tun`
- `kmod-inet-diag`
- `kmod-nft-tproxy`
- `kmod-nft-socket`
- `luci-app-ttyd`
- `luci-i18n-ttyd-zh-cn`
- `luci-i18n-base-zh-cn`
- `luci-i18n-firewall-zh-cn`
- `openssh-sftp-server`
- `apk-openssl`
- `libustream-openssl`
- `luci-i18n-package-manager-zh-cn`
- `luci-nginx`
- `luci-theme-argon`
- `luci-app-argon-config`
- `luci-i18n-argon-config-zh-cn`
- `autocore-x86`
- `luci-app-homeproxy`
- `luci-app-nikki`
- `luci-app-mosdns`
- `luci-app-socat`
- `luci-app-ramfree`
- `luci-app-quickfile`
- `luci-app-diskman`
- `luci-app-adguardhome`
- `luci-i18n-homeproxy-zh-cn`
- `luci-i18n-nikki-zh-cn`
- `luci-i18n-mosdns-zh-cn`
- `luci-i18n-socat-zh-cn`
- `luci-i18n-ramfree-zh-cn`
- `luci-i18n-quickfile-zh-cn`
- `luci-i18n-diskman-zh-cn`
- `luci-i18n-adguardhome-zh-cn`

## 🔨 Build it yourself

Fork the repository and run **Actions → Build ZeroWrt firmware → Run workflow**. Tick `force` to rebuild and re-release the current version. To change the package set, edit `config/packages.txt` — packages must exist in the official feed or the two signed feeds for x86_64 / 25.12.

## 🧩 How it works

1. `scripts/detect-version.sh` resolves the latest 25.12.x release from downloads.openwrt.org.
2. If release `v<version>` already exists, the run ends as a no-op.
3. [gh-action-imagebuilder](https://github.com/MinimaxFlora/gh-action-imagebuilder) builds the firmware with the package list, LAN IP `10.0.0.1` and the default password (embedded as a hash only).
4. `scripts/assert-manifest.sh` verifies every expected package is in the manifest.
5. Images are renamed to `ZeroWrt-<version>-…`, checksummed, and published as tag + release `v<version>`.

## ❓ FAQ

**Why is there no new release?**

Upstream has not shipped a new 25.12.x point release since the last build; the daily check is a no-op until then.

**Can I change the IP or password?**

Yes — edit `lan_ip` / `root_password` in `.github/workflows/build.yml` in your fork, or change them on the router after flashing.

**Where do packages come from?**

Official OpenWrt feed plus the two signed self-hosted feeds; their domains and signing key are baked into the firmware so `apk` keeps working after flashing.

## 🙏 Acknowledgements

Built on [OpenWrt](https://openwrt.org), [gh-action-imagebuilder](https://github.com/MinimaxFlora/gh-action-imagebuilder), and the package feeds above. Thanks to all upstream authors.

## 📄 License

[MIT](LICENSE)
