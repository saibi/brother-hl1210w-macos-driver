#!/bin/bash
# Install compiled brlaser driver to SIP-safe paths and register Brother HL-1210W (Wi-Fi or USB).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DEST="/Library/Printers/BrotherHL1210W"
PPD_DIR="/Library/Printers/PPDs/Contents/Resources"
QUEUE="Brother_HL_1210W"

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo $0 [printer-uri]" >&2
  exit 1
fi

if [[ ! -x "$ROOT/dist/rastertobrlaser" || ! -f "$ROOT/dist/Brother-HL-1210W.ppd" ]]; then
  echo "Build artifacts not found. Run ./scripts/build.sh (or ./setup.sh) first." >&2
  exit 1
fi

/usr/bin/codesign --verify --strict "$ROOT/dist/rastertobrlaser"
/usr/bin/cupstestppd -I filters -q "$ROOT/dist/Brother-HL-1210W.ppd"

# 1. Install driver filter and PPD to SIP-safe paths
/usr/bin/install -d -o root -g wheel -m 755 "$DEST" "$DEST/filter" "$PPD_DIR"
/usr/bin/install -o root -g wheel -m 755 "$ROOT/dist/rastertobrlaser" "$DEST/filter/rastertobrlaser"
/usr/bin/install -o root -g wheel -m 644 "$ROOT/dist/Brother-HL-1210W.ppd" "$DEST/Brother-HL-1210W.ppd"
/usr/bin/install -o root -g wheel -m 644 "$ROOT/vendor/brlaser/COPYING" "$DEST/COPYING"
/usr/bin/install -o root -g wheel -m 644 "$ROOT/UPSTREAM.md" "$DEST/UPSTREAM.md"
/usr/bin/install -o root -g wheel -m 755 "$ROOT/scripts/uninstall.sh" "$DEST/uninstall.sh"

# 2. Register compressed PPD in macOS global PPDs directory for System Settings UI
/usr/bin/gzip -n -c "$ROOT/dist/Brother-HL-1210W.ppd" > "$PPD_DIR/Brother-HL-1210W-brlaser.ppd.gz"
/usr/sbin/chown root:wheel "$PPD_DIR/Brother-HL-1210W-brlaser.ppd.gz"
/bin/chmod 644 "$PPD_DIR/Brother-HL-1210W-brlaser.ppd.gz"

/usr/bin/cupstestppd -q "$DEST/Brother-HL-1210W.ppd"
echo "Driver files installed to $DEST and $PPD_DIR."

# 3. Resolve printer URI (argument -> Wi-Fi dnssd -> USB)
URI="${1:-}"
LOCATION="Wi-Fi"

if [[ -z "$URI" ]]; then
  echo "Searching for Brother HL-1210W on Wi-Fi (mDNS/dnssd)..."
  URI="$(/usr/sbin/lpinfo -v 2>/dev/null | /usr/bin/awk '$2 ~ /^dnssd:\/\/Brother.*1210W/ {print $2; exit}')"
fi

if [[ -z "$URI" ]]; then
  echo "Not found on Wi-Fi. Checking USB..."
  URI="$(/usr/libexec/cups/backend/usb 2>/dev/null | /usr/bin/awk '$2 ~ /^usb:\/\/Brother\/HL-1210W/ {print $2; exit}')"
  if [[ -n "$URI" ]]; then
    LOCATION="USB"
  fi
elif [[ "$URI" == usb://* ]]; then
  LOCATION="USB"
fi

if [[ -z "$URI" ]]; then
  echo ""
  echo "Driver installation succeeded, but no HL-1210W printer was detected automatically."
  echo "You can register the printer in one of two ways:"
  echo "  1) System Settings > Printers & Scanners > Add Printer > Use: Select Software... > Brother HL-1210W"
  echo "  2) Turn on the printer and run: sudo $0 [URI]"
  echo "     (Example with IP: sudo $0 socket://<PRINTER_IP>:9100)"
  exit 0
fi

echo "Registering printer queue '$QUEUE' with URI: $URI"
/usr/sbin/lpadmin -p "$QUEUE" -E -v "$URI" \
  -P "$DEST/Brother-HL-1210W.ppd" \
  -D "Brother HL-1210W" -L "$LOCATION" \
  -o printer-is-shared=false -o printer-error-policy=stop-printer \
  -o PageSize=A4 -o Resolution=600dpi

/usr/bin/lpstat -p "$QUEUE" -v "$QUEUE"
echo "Done! 'Brother HL-1210W' is installed and ready to print."
