# AGENTS.md

**If you are an AI tool or a new contributor, read [`docs/ai-quickstart.md`](docs/ai-quickstart.md) first.**
It gives the repository overview, the build chain and all hard constraints in the
shortest form. The full documentation set lives in [`docs/`](docs/README.md),
structured like [gh-action-imagebuilder's docs](https://github.com/MinimaxFlora/gh-action-imagebuilder/tree/master/docs).

## Rules that apply to every change

- The firmware name is **ZeroWrt**; release tags mirror the OpenWrt version
  (`v25.12.6` = OpenWrt 25.12.6). Never invent a separate version scheme.
- `config/packages.txt` is the single source of truth for the package set.
  Every entry must exist for x86_64 / 25.12 in the official feed or the two
  signed feeds, and the manifest assertion must stay green.
- Defaults are a public contract: LAN `10.0.0.1`, root password `password`
  (hash-only in the image), nginx + Argon, rootfs 1024 MB, x86-64 generic.
  Changing them needs a release note.
- Third-party packages come from `openwrt_helloworld` + `openwrt_package`.
  Fix package problems in those repositories, not by vendoring packages here.
- Comments follow Clean Code: explain *why*, not *what*.
- User-visible behavior changes must update all five READMEs and keep each
  banner's text in its README's language (only ZeroWrt / Firmware-Build and
  proper nouns stay).
- Do not create empty commits. Batch local changes, test, push once.
- Verify before pushing: `bash tests/run.sh`, ShellCheck, `shfmt -i 4`, YAML
  parse. See [`docs/build.md`](docs/build.md).
