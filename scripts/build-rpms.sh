#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOP="$ROOT/rpm"
OUT="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}/rpms"
mkdir -p "$TOP"/{BUILD,BUILDROOT,RPMS,SRPMS,SOURCES} "$OUT"
rm -rf "$OUT"/* "$TOP/RPMS"/*
cp -a "$ROOT/rpm/SOURCES/prodaric-release/os-release" "$TOP/SOURCES/os-release"
cp -a "$ROOT/rpm/SOURCES/prodaric-repos/prodaric.repo" "$TOP/SOURCES/prodaric.repo"
rpmbuild -ba \
  --define "_topdir $TOP" \
  "$TOP/SPECS/prodaric-release.spec"
rpmbuild -ba \
  --define "_topdir $TOP" \
  "$TOP/SPECS/prodaric-repos.spec"
find "$TOP/RPMS" -name '*.rpm' -exec cp -a {} "$OUT/" \;
echo "RPMs en $OUT"
ls -la "$OUT"
