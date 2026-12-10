#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_DIR="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}"
RPM_DIR="$COMPOSE_DIR/rpms"
REPO_DIR="$COMPOSE_DIR/repo"
PAGES_DIR="${PAGES_DIR:-$COMPOSE_DIR/pages}"
FEDORA_RELEASE="${FEDORA_RELEASE:-45}"
BASEARCH="${BASEARCH:-x86_64}"
REPO_FILE="$ROOT/rpm/SOURCES/prodaric-repos/prodaric.repo"
mkdir -p "$REPO_DIR"
shopt -s nullglob
rpms=("$RPM_DIR"/*.rpm)
if ((${#rpms[@]} == 0)); then
  echo "No hay RPM en $RPM_DIR. Ejecute scripts/build-rpms.sh primero." >&2
  exit 1
fi
rm -rf "$REPO_DIR"/*
cp -a "${rpms[@]}" "$REPO_DIR/"
createrepo_c "$REPO_DIR"
echo "Repo en $REPO_DIR"
ls -la "$REPO_DIR"
ARCH_DIR="$PAGES_DIR/$FEDORA_RELEASE/$BASEARCH"
rm -rf "$PAGES_DIR"
mkdir -p "$ARCH_DIR"
cp -a "${rpms[@]}" "$ARCH_DIR/"
createrepo_c "$ARCH_DIR"
touch "$PAGES_DIR/.nojekyll"
cp -a "$REPO_FILE" "$PAGES_DIR/prodaric.repo"
echo "Pages tree en $PAGES_DIR"
find "$PAGES_DIR" -maxdepth 3 -type f | sort
