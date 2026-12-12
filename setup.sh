#!/bin/sh
# Download the cleansnap repo and run ./cleansnap.
#   curl -fsSL https://raw.githubusercontent.com/mcneely/cleansnap/master/setup.sh | sh
set -eu

repo="https://github.com/mcneely/cleansnap.git"
branch="master"
archive="https://github.com/mcneely/cleansnap/archive/refs/heads/${branch}.tar.gz"

# When this file is `curl | sh`, stdin is the script. Children (git, apt via
# ./cleansnap) must not inherit that pipe or they consume the rest of this file.
# [ -r /dev/tty ] is not enough: the node can be readable while open() fails
# with ENXIO when this process has no controlling terminal.
if (: < /dev/tty) >/dev/null 2>&1; then
  IN=/dev/tty
else
  echo "setup.sh: no controlling terminal; prompts will not work" >&2
  IN=/dev/null
fi

dest="$(pwd)/cleansnap"
if [ -e "$dest" ]; then
  echo "setup.sh: $dest already exists; remove it or run ./cleansnap from there" >&2
  exit 1
fi

tmp=
cleanup() {
  if [ -n "$tmp" ] && [ -d "$tmp" ]; then
    rm -rf "$tmp"
  fi
}
trap cleanup EXIT

echo "Downloading ${repo} (${branch}) into ${dest}"

if command -v git >/dev/null 2>&1; then
  git clone --depth 1 --branch "$branch" "$repo" "$dest" < "$IN"
else
  if ! command -v curl >/dev/null 2>&1; then
    echo "setup.sh: need git or curl to download the repo" >&2
    exit 1
  fi
  tmp="$(mktemp -d "$(pwd)/cleansnap-download.XXXXXX")"
  curl -fsSL "$archive" -o "$tmp/src.tar.gz" < "$IN"
  tar -xzf "$tmp/src.tar.gz" -C "$tmp"
  if [ ! -d "$tmp/cleansnap-${branch}" ]; then
    echo "setup.sh: archive did not contain cleansnap-${branch}" >&2
    exit 1
  fi
  mv "$tmp/cleansnap-${branch}" "$dest"
fi

cd "$dest"
chmod +x ./cleansnap
echo "Running ./cleansnap"
./cleansnap < "$IN"
echo "setup.sh: done"
