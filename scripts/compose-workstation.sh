#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_DIR="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}"
KS="$ROOT/kickstart/workstation.ks"
RES="$COMPOSE_DIR/results"
TMP="$COMPOSE_DIR/tmp"
OUT_DIR="$ROOT/out"
mkdir -p "$TMP" "$OUT_DIR"
rm -rf "$RES"
ksvalidator "$KS"
BOOT_ISO="${BOOT_ISO:-/var/tmp/fedora-45-netinst.iso}"
if [[ ! -f "$BOOT_ISO" ]]; then
  echo "Falta ISO de arranque: $BOOT_ISO" >&2
  echo "Descargue Fedora Everything netinst 45 en esa ruta." >&2
  exit 1
fi
# qemu (virt) evita el IndexError de anaconda --dirinstall/--no-virt en F45.
if ! sudo livemedia-creator \
  --make-iso \
  --iso="$BOOT_ISO" \
  --ks="$KS" \
  --iso-name=ProdaricOS-Workstation-45-HelloWorld.iso \
  --project="ProdaricOS" \
  --releasever=45 \
  --ram=8192 \
  --vcpus=4 \
  --resultdir="$RES" \
  --tmp="$TMP" \
  --logfile="$COMPOSE_DIR/livemedia-creator.log"
then
  echo "livemedia-creator falló. Ver $COMPOSE_DIR/livemedia-creator.log" >&2
  exit 1
fi
ISO="$(find "$RES" -name 'ProdaricOS-Workstation-45-HelloWorld.iso' -o -name 'boot.iso' 2>/dev/null | head -1 || true)"
if [[ -z "$ISO" ]]; then
  echo "No se generó ISO. Ver $COMPOSE_DIR/livemedia-creator.log" >&2
  exit 1
fi
OUT_ISO="$OUT_DIR/ProdaricOS-Workstation-45-HelloWorld.iso"
cp -a "$ISO" "$OUT_ISO"
sha256sum "$OUT_ISO" | tee "$OUT_DIR/SHA256SUMS"
echo "ISO: $OUT_ISO"
