#!/usr/bin/env bash
# Extrae el squashfs de la ISO live y comprueba identidad, repo, logos y RPM.
set -euo pipefail
ISO="${1:?uso: verify-iso.sh ruta.iso}"
EXPECT_NAME="${EXPECT_NAME:-ProdaricOS}"
EXPECT_ID="${EXPECT_ID:-prodaric}"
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
sudo unsquashfs -d "$SQ/root" "$SQUASH" \
  usr/lib/os-release \
  etc/yum.repos.d/prodaric.repo \
  usr/share/backgrounds/prodaricos \
  usr/share/prodaricos/pixmaps \
  usr/share/plymouth/themes/spinner/watermark.png \
  usr/share/glib-2.0/schemas/zz-prodaricos-background.gschema.override \
  usr/lib/sysimage/rpm \
  var/lib/rpm >/dev/null
ROOT="$SQ/root"
OS="$ROOT/usr/lib/os-release"
grep -E '^(NAME|ID|VARIANT)=' "$OS"
grep -q "^NAME=\"$EXPECT_NAME\"" "$OS"
grep -q "^ID=$EXPECT_ID" "$OS"
grep -q '^VARIANT="Workstation"' "$OS"
echo "os-release OK ($EXPECT_NAME / $EXPECT_ID)"
test -f "$ROOT/etc/yum.repos.d/prodaric.repo"
echo "prodaric.repo OK"
test -e "$ROOT/usr/share/backgrounds/prodaricos/prodaricos-default.svg" \
  || test -e "$ROOT/usr/share/backgrounds/prodaricos/prodaricos-default.png"
test -f "$ROOT/usr/share/prodaricos/pixmaps/logo-gdm.svg"
test -f "$ROOT/usr/share/plymouth/themes/spinner/watermark.png"
grep -q logo-gdm.svg \
  "$ROOT/usr/share/glib-2.0/schemas/zz-prodaricos-background.gschema.override"
echo "prodaric-logos OK"
RPM_ROOT_ARGS=(--root "$ROOT")
if [[ -d "$ROOT/usr/lib/sysimage/rpm" ]]; then
  RPM_ROOT_ARGS=(--root "$ROOT" --dbpath /usr/lib/sysimage/rpm)
elif [[ ! -d "$ROOT/var/lib/rpm" ]]; then
  echo "No hay base RPM en el squashfs" >&2
  exit 1
fi
rpm "${RPM_ROOT_ARGS[@]}" -q prodaric-release prodaric-repos prodaric-logos
if rpm "${RPM_ROOT_ARGS[@]}" -q fedora-logos >/dev/null 2>&1; then
  echo "fedora-logos no debe estar instalado" >&2
  exit 1
fi
echo "RPM prodaric-* OK (sin fedora-logos)"
