#!/bin/bash
# One-line remote installer for Brother HL-1210W native Apple Silicon macOS driver.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/saibi/brother-hl1210w-macos-driver/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/saibi/brother-hl1210w-macos-driver/main/install.sh | bash -s -- socket://<PRINTER_IP>:9100
set -euo pipefail

REPO="saibi/brother-hl1210w-macos-driver"
BRANCH="main"
TARBALL_URL="https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz"

TMPDIR="$(mktemp -d /tmp/brother-hl1210w.XXXXXX)"
cleanup() {
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "==> Downloading ${REPO} (${BRANCH})..."
curl -fsSL "$TARBALL_URL" | tar -xz --strip-components=1 -C "$TMPDIR"

exec "$TMPDIR/setup.sh" "$@"
