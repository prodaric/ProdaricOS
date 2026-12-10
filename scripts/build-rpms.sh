#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOP="$ROOT/rpm"
OUT="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}/rpms"
LOGOS_SRC="$ROOT/rpm/SOURCES/prodaric-logos"
mkdir -p "$TOP"/{BUILD,BUILDROOT,RPMS,SRPMS,SOURCES} "$OUT"
rm -rf "$OUT"/* "$TOP/RPMS"/*
cp -a "$ROOT/rpm/SOURCES/prodaric-release/os-release" "$TOP/SOURCES/os-release"
cp -a "$ROOT/rpm/SOURCES/prodaric-repos/prodaric.repo" "$TOP/SOURCES/prodaric.repo"
cp -a "$LOGOS_SRC/mock/wallpaper.png" "$TOP/SOURCES/wallpaper.png"
cp -a "$LOGOS_SRC/mock/wallpaper.svg" "$TOP/SOURCES/wallpaper.svg"
cp -a "$LOGOS_SRC/mock/logo-gdm.png" "$TOP/SOURCES/logo-gdm.png"
cp -a "$LOGOS_SRC/mock/logo-gdm.svg" "$TOP/SOURCES/logo-gdm.svg"
cp -a "$LOGOS_SRC/mock/logo-login.png" "$TOP/SOURCES/logo-login.png"
cp -a "$LOGOS_SRC/mock/logo-login.svg" "$TOP/SOURCES/logo-login.svg"
cp -a "$LOGOS_SRC/mock/logo-grub.png" "$TOP/SOURCES/logo-grub.png"
cp -a "$LOGOS_SRC/gnome-background-properties/prodaricos.xml" "$TOP/SOURCES/prodaricos.xml"
cp -a "$LOGOS_SRC/grub-theme/theme.txt" "$TOP/SOURCES/theme.txt"
cp -a "$LOGOS_SRC/grub-theme/logo.png" "$TOP/SOURCES/grub-logo.png"
cp -a "$LOGOS_SRC/grub-theme/background.png" "$TOP/SOURCES/grub-background.png"
cp -a "$LOGOS_SRC/zz-prodaricos-background.gschema.override" \
  "$TOP/SOURCES/zz-prodaricos-background.gschema.override"
rpmbuild -ba \
  --define "_topdir $TOP" \
  "$TOP/SPECS/prodaric-release.spec"
rpmbuild -ba \
  --define "_topdir $TOP" \
  "$TOP/SPECS/prodaric-repos.spec"
rpmbuild -ba \
  --define "_topdir $TOP" \
  "$TOP/SPECS/prodaric-logos.spec"
find "$TOP/RPMS" -name '*.rpm' -exec cp -a {} "$OUT/" \;
echo "RPMs en $OUT"
ls -la "$OUT"
