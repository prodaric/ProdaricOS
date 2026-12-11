#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_DIR="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}"
KS_SRC="$ROOT/kickstart/workstation.ks"
RES="$COMPOSE_DIR/results"
TMP="$COMPOSE_DIR/tmp"
OUT_DIR="$ROOT/out"
# Repo DNF visible desde el guest qemu (10.0.2.2 = host). Por defecto canal público;
# PRODARIC_LOCAL_REPO apunta a un árbol pages/45/x86_64 con RPM ya construidos.
PRODARIC_LOCAL_REPO="${PRODARIC_LOCAL_REPO:-}"
PRODARIC_HTTP_PORT="${PRODARIC_HTTP_PORT:-8767}"
HTTP_PID=""
cleanup() {
  if [[ -n "$HTTP_PID" ]] && kill -0 "$HTTP_PID" 2>/dev/null; then
    kill "$HTTP_PID" 2>/dev/null || true
    wait "$HTTP_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT
mkdir -p "$TMP" "$OUT_DIR"
# livemedia-creator deja results/tmp con dueño root/nobody; limpia con sudo.
if [[ -e "$RES" ]] || [[ -e "$TMP" ]]; then
  sudo rm -rf "$RES" "$TMP"
fi
mkdir -p "$TMP"
KS="$KS_SRC"
if [[ -n "$PRODARIC_LOCAL_REPO" ]]; then
  if [[ ! -d "$PRODARIC_LOCAL_REPO" ]]; then
    echo "PRODARIC_LOCAL_REPO no existe: $PRODARIC_LOCAL_REPO" >&2
    exit 1
  fi
  python3 -m http.server "$PRODARIC_HTTP_PORT" --directory "$PRODARIC_LOCAL_REPO" --bind 0.0.0.0 &
  HTTP_PID=$!
  KS="$TMP/workstation-local.ks"
  sed "s|https://prodaric.github.io/prodaric-packages/45/\$basearch/|http://10.0.2.2:${PRODARIC_HTTP_PORT}/|g" \
    "$KS_SRC" > "$KS"
  echo "Usando repo local prodaric en http://10.0.2.2:${PRODARIC_HTTP_PORT}/"
fi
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
  --iso-name=ProdaricOS-Workstation-45.iso \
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
ISO="$(find "$RES" -name 'ProdaricOS-Workstation-45.iso' -o -name 'boot.iso' 2>/dev/null | head -1 || true)"
if [[ -z "$ISO" ]]; then
  echo "No se generó ISO. Ver $COMPOSE_DIR/livemedia-creator.log" >&2
  exit 1
fi
OUT_ISO="$OUT_DIR/ProdaricOS-Workstation-45.iso"
cp -a "$ISO" "$OUT_ISO"
sha256sum "$OUT_ISO" | tee "$OUT_DIR/SHA256SUMS"
echo "ISO: $OUT_ISO"
