# Security Policy

## Supported versions

Only the latest ZeroWrt release is supported with security fixes. Tags mirror
the OpenWrt version (e.g. `v25.12.6`); always flash the newest release.

| Version | Supported |
| --- | --- |
| Latest release | ✅ |
| Older releases | ❌ |

## Default credentials

The firmware ships with LAN address `10.0.0.1` and root password `password`
so first login works out of the box. **Change the password immediately after
flashing** (LuCI → System → Administration, or `passwd` over SSH), especially
before exposing any service to the WAN.

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Use GitHub's private vulnerability reporting instead:
**Security → Report a vulnerability** on this repository. Include:

- A description of the issue and its impact
- The firmware version (release tag) affected
- Steps to reproduce, without real credentials or private keys
