# cleansnap

Script to clean out snapd and install a package manager versions.

Currently only handles Debian Distro's and the Firefox snap. Can be extended to do more.

To run:

```sh
curl -fsSL https://raw.githubusercontent.com/mcneely/cleansnap/master/setup.sh | sh
```

That downloads the repo into `./cleansnap` and runs `./cleansnap`. From an existing checkout: `./cleansnap`.

## What it does

- Disable snapd services, remove every non-runtime snap (with a per-app `prepare` step and a `replace` install step), purge snapd, and write an apt pin blocking snapd.
- Snaps are **never** replaced with debs: `base`, `core`, `core*`, `snapd`, `gtk-common-themes` (and similar runtime/base snaps) are removed but left unreplaced.
- **Explicit handlers** (by name): `firefox` → distro firefox via MozillaTeam PPA; `snap-store` → `gnome-software`.
- **Generic replacement**: for any other snap on an apt-based distro, tries the same-named deb (alias: `snap-store` → `gnome-software`); installs it only if `apt-cache policy` shows a real candidate, the package is not a transitional dummy, and it is not sourced from snapd. Otherwise logs and skips — fail open.
- On non-apt distros, replacement is skipped with a log line.

## Testing

Syntax checked with `bash -n` / `sh -n` and logic-tested via a stubbed PATH harness (fake `apt-cache`/`sudo`, and for `setup.sh` a fake `git`/`curl` plus a stub `./cleansnap`). A live run on a Debian-family host with snaps installed was **not** performed — run it in a VM first. The curl one-liner targets `master`.
