# Build

## Inputs that define the firmware

All in `.github/workflows/build.yml` (step *Build firmware*) plus
`config/24-config-common` / `config/25-config-common` + `config/<24|25>-config-musl-<x86_64|rockchip>`:

| Setting | Value | Notes |
| --- | --- | --- |
| arch / profile | `x86-64` / `generic`, `rockchip-armv8` / `friendlyarm_nanopi-r2s/r4s/r5s/r76s` | Matrix: 24.10 + 25.12 × both targets, one release per version |
| version | detected latest 24.10.x / 25.12.x | Exact version passed to the builder |
| rootfs_partsize | `1024` MB | Raise if the package set outgrows it |
| lan_ip | `10.0.0.1` | First-boot uci-defaults |
| root_password | `password` | Documented default; hash-only in image |
| web_server / theme | `nginx` / `argon` | QuickFile requires nginx anyway |
| packages | `config/24-config-common` / `config/25-config-common` + `config/<24|25>-config-musl-<x86_64|rockchip>` | common + per-arch packages, asserted in manifest |

## Triggers

- `workflow_dispatch` — manual; always rebuilds/re-releases the current
  version (publish deletes the old release + tag first, then recreates
  them; there is no force option to tick).
- `schedule` — daily 11:00 Asia/Shanghai; no-op unless upstream shipped a
  new point release in either series.
- `push` to `master` (docs/assets ignored) — same idempotent path as the
  schedule, so a package-list change only releases with the next version.
  Dispatch manually after changing packages/defaults if users need it now.

## Local verification

```bash
bash tests/run.sh                                  # script unit tests
shellcheck scripts/*.sh tests/*.sh                 # static analysis
shfmt -i 4 -d scripts tests                        # formatting (4-space)
bash scripts/detect-version.sh                     # e.g. 25.12.6
python3 -c "import yaml,glob; [yaml.safe_load(open(f)) for f in glob.glob('.github/**/*.yml', recursive=True)]"
```

The QC workflow runs exactly these on every push/PR. A full local firmware
build is possible by running gh-action-imagebuilder's `entrypoint.sh` with
the same `INPUT_*` environment, but the build workflow is the reference.

## Changing the package set

1. Confirm the package exists for x86_64 + aarch64_generic / 24.10 + 25.12 (official feed or
   `https://package.tatalvpai.vip/openwrt-25.12/x86_64/index.json` /
   `https://opkg.tatalvpai.vip/openwrt-25.12/x86_64/index.json`).
2. Add it (and its `luci-i18n-*-zh-cn` if it has one) to
   `config/24-config-common` / `config/25-config-common` + `config/<24|25>-config-musl-<x86_64|rockchip>`, keeping duplicates out (`tests/run.sh` checks).
3. Update the package list in all five READMEs.
4. Push once; dispatch manually if the current release must include it
   (the old release + tag are deleted and recreated automatically).
