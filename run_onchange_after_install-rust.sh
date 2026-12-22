#!/bin/bash
# Installs the stable Rust toolchain and rust-analyzer through rustup (from the
# Brewfile). nvim needs both: cargo builds blink.cmp's fuzzy matcher.
set -euo pipefail

# Homebrew's rustup is keg-only; an existing rustup.rs install goes first.
export PATH="$HOME/.cargo/bin:$PATH:/opt/homebrew/opt/rustup/bin"

if ! command -v rustup >/dev/null; then
  echo "rustup not found, skipping the Rust toolchain (it comes from the Brewfile)" >&2
  exit 0
fi

# Leave the toolchains alone on a machine that already has some.
if [[ "$(rustup toolchain list)" == "no installed toolchains"* ]]; then
  rustup default stable
fi
rustup component add rust-analyzer rust-src
