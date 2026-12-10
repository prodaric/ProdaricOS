#!/usr/bin/env bash
# Extrae /usr/lib/os-release del squashfs de la ISO live y comprueba identidad.
set -euo pipefail
ISO="${1:?uso: verify-iso.sh ruta.iso}"
EXPECT_NAME="${EXPECT_NAME:-ProdaricOS}"
EXPECT_ID="${EXPECT_ID:-prodaricos}"
MNT="$(mktemp -d)"
SQ="$(mktemp -d)"
cleanup() { sudo umount "$MNT" 2>/dev/null || true; sudo rm -rf "$MNT" "$SQ"; }
trap cleanup EXIT
sudo mount -o loop,ro "$ISO" "$MNT"
SQUASH=""
for cand in "$MNT/LiveOS/squashfs.img" "$MNT/LiveOS/rootfs.img"; do
  if [[ -f "$cand" ]]; then SQUASH="$cand"; break; fi
done
if [[ -z "$SQUASH" ]]; then
  echo "No hay squashfs en la ISO" >&2
  ls -la "$MNT" "$MNT/LiveOS" 2>/dev/null || true
  exit 1
fi
sudo unsquashfs -d "$SQ/root" "$SQUASH" usr/lib/os-release >/dev/null
OS="$SQ/root/usr/lib/os-release"
grep -E '^(NAME|ID|VARIANT)=' "$OS"
grep -q "^NAME=\"$EXPECT_NAME\"" "$OS"
grep -q "^ID=$EXPECT_ID" "$OS"
grep -q '^VARIANT="Workstation"' "$OS"
echo "os-release OK ($EXPECT_NAME / $EXPECT_ID)"
