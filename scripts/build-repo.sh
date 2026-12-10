#!/usr/bin/env bash
set -euo pipefail
COMPOSE_DIR="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}"
RPM_DIR="$COMPOSE_DIR/rpms"
REPO_DIR="$COMPOSE_DIR/repo"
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
