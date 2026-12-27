#!/bin/bash
# One-step build, verify, and install script for Brother HL-1210W on Apple Silicon macOS.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if [[ $EUID -eq 0 ]]; then
  echo "Do not run setup.sh with sudo. Run './setup.sh' directly (sudo will be requested only for installation)." >&2
  exit 1
fi

if ! command -v cmake >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing cmake via Homebrew..."
    brew install cmake
  else
    echo "Error: cmake is not installed and Homebrew was not found." >&2
    echo "Install Homebrew (https://brew.sh) or install cmake manually, then re-run ./setup.sh." >&2
    exit 1
  fi
fi

echo "==> 1/3 Building native arm64 brlaser driver..."
./scripts/build.sh

echo "==> 2/3 Verifying PDF -> raster -> Brother print data pipeline..."
./scripts/verify.sh

echo "==> 3/3 Installing driver and registering printer (sudo password required)..."
if [[ -t 0 ]]; then
  sudo "$ROOT/install-wifi.sh" "$@"
else
  sudo "$ROOT/install-wifi.sh" "$@" < /dev/tty
fi
