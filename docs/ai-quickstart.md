# AI quickstart (5 minutes)

> Goal: an AI or newcomer with no context can read this and then safely change
> this repository. Facts and constraints only, no vision statement.

## 1. What this is

**Firmware-Build** builds the **ZeroWrt** firmware: a ready-to-flash OpenWrt
image for **x86-64 (generic profile)**, produced by GitHub Actions from the
official ImageBuilder via
[gh-action-imagebuilder](https://github.com/MinimaxFlora/gh-action-imagebuilder)
(pinned `@v8.2`). No Docker, no full source compile.

- Series is pinned to **25.12 (apk)**; the latest point release is detected
  automatically (25.12.6 at the time of writing).
- Release tag = OpenWrt version: `v25.12.6`.
- Defaults: LAN `10.0.0.1`, root / `password`, nginx + LuCI + Argon,
  rootfs 1024 MB.

## 2. Build chain (the only correct order)

```
detect latest 25.12.x (scripts/detect-version.sh)
→ release v<version> already exists? stop (unless force)
→ read config/packages.txt
→ gh-action-imagebuilder builds firmware (official IB + two signed feeds)
→ assert every package in manifest (scripts/assert-manifest.sh)
→ rename assets ZeroWrt-<version>-…, sha256sums, manifest attached
→ gh release create v<version> --latest (notes: scripts/release-notes.sh)
```

Details: [`architecture.md`](architecture.md), [`release.md`](release.md).

## 3. Repository map

| Path | Role |
| --- | --- |
| `config/packages.txt` | Single source of truth for the package set (36 packages) |
| `.github/workflows/build.yml` | Detect → build → assert → release |
| `.github/workflows/qc.yml` | ShellCheck / shfmt / YAML / unit tests |
| `.github/workflows/cleanup-runs.yml` | Weekly pruning of old workflow runs |
| `scripts/detect-version.sh` | Latest 25.12.x from downloads.openwrt.org |
| `scripts/assert-manifest.sh` | Fails if any expected package is missing |
| `scripts/release-notes.sh` | Release body in the house template |
| `tests/run.sh` | Unit tests for the scripts and package-list hygiene |
| `README*.md` + `assets/banner*.jpg` | Five languages; banner text matches README language |
| `docs/` | This documentation set (English) |

## 4. Hard constraints

1. **Tag = OpenWrt version.** Never invent `v1.0`-style firmware versions.
2. **Package must exist** for x86_64 / 25.12 in the official feed or the two
   signed feeds (`opkg.tatalvpai.vip`, `package.tatalvpai.vip`); apk
   hard-fails on unselectable packages. Check the feed `index.json` first.
3. **Manifest assertion is not optional.** A silently dropped package must
   fail the build, never ship.
4. **Defaults are a contract** (IP, password, nginx, Argon, rootfs, target).
   The password is a documented default, embedded as a hash only; never add
   other plaintext secrets.
5. **Series stays 25.12** until deliberately adopted; `detect-version.sh`
   takes the series as an argument for that day.
6. **Five READMEs move together** on user-visible changes; banner language
   follows its README.
7. **No empty commits.** Batch, test, push once.
8. **Clean Code comments**: why, not what.

## 5. Verify

```bash
bash tests/run.sh
shellcheck scripts/*.sh tests/*.sh
shfmt -i 4 -d scripts tests
bash scripts/detect-version.sh   # prints e.g. 25.12.6
```

Full firmware verification is the build workflow itself; see
[`build.md`](build.md).

## 6. Failure ownership

| Symptom | Owner |
| --- | --- |
| Package not found / unselectable | Feed repos or `config/packages.txt` — see [`feeds.md`](feeds.md) |
| ImageBuilder download / GetABISuffix / mkndx | gh-action-imagebuilder |
| No new release | Upstream has no new 25.12.x yet — see [`release.md`](release.md) |
| Manifest assertion failure | Package dropped during build; do not weaken the assertion |
