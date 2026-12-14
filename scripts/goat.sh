#!/usr/bin/env bash
# Runs a pinned goat, installing it into .bin/ on first use.
set -euo pipefail

GOAT_VERSION="v0.2.10"

bin_dir="$(cd "$(dirname "$0")/.." && pwd)/.bin"

# The version is in the file name, so bumping it triggers a fresh
# install instead of reusing a stale binary.
goat_bin="$bin_dir/goat-$GOAT_VERSION"

_install_goat() {
  if ! command -v go > /dev/null; then
    echo "error: installing goat needs Go: https://go.dev/dl/" >&2
    exit 1
  fi

  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  echo "Installing goat ${GOAT_VERSION}…" >&2
  GOBIN="$tmp_dir" go install \
    "github.com/bluesky-social/goat@$GOAT_VERSION"
  mv "$tmp_dir/goat" "$goat_bin"

  # `exec` below skips EXIT traps, so clean up here on success.
  rm -rf "$tmp_dir"
  trap - EXIT
}

if [ ! -x "$goat_bin" ]; then
  mkdir -p "$bin_dir"
  _install_goat
fi

exec "$goat_bin" "$@"
