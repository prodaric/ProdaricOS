#!/usr/bin/env bash
# Instala ProdaricOS a un qcow2 con Anaconda (netinst + kickstart) y verifica.
# Anaconda no admite kickstart desde ISO live; se usa el netinst de Fedora.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_DIR="${COMPOSE_DIR:-/var/tmp/prodaricos-compose}"
OUT_DIR="$ROOT/out"
BOOT_ISO="${BOOT_ISO:-/var/tmp/fedora-45-netinst.iso}"
QCOW="${QCOW:-$OUT_DIR/ProdaricOS-dev.qcow2}"
KS_SRC="$ROOT/kickstart/install-disk.ks"
WORK="$COMPOSE_DIR/qemu-install"
HTTP_PORT="${HTTP_PORT:-8765}"
PRODARIC_LOCAL_REPO="${PRODARIC_LOCAL_REPO:-}"
PRODARIC_HTTP_PORT="${PRODARIC_HTTP_PORT:-8767}"
DISK_GB="${DISK_GB:-25}"
RAM_MB="${RAM_MB:-4096}"
CPUS="${CPUS:-2}"
EXPECT_NAME="${EXPECT_NAME:-ProdaricOS}"
EXPECT_ID="${EXPECT_ID:-prodaric}"
if [[ ! -f "$BOOT_ISO" ]]; then
  echo "Falta netinst: $BOOT_ISO" >&2
  exit 1
fi
if [[ ! -f "$KS_SRC" ]]; then
  echo "Falta kickstart: $KS_SRC" >&2
  exit 1
fi
command -v qemu-system-x86_64 >/dev/null
command -v qemu-img >/dev/null
command -v qemu-nbd >/dev/null
rm -rf "$WORK"
mkdir -p "$WORK" "$OUT_DIR" "$COMPOSE_DIR"
KS_HTTP_PID=""
REPO_HTTP_PID=""
NBD_DEV=""
cleanup() {
  if [[ -n "$KS_HTTP_PID" ]] && kill -0 "$KS_HTTP_PID" 2>/dev/null; then
    kill "$KS_HTTP_PID" 2>/dev/null || true
    wait "$KS_HTTP_PID" 2>/dev/null || true
  fi
  if [[ -n "$REPO_HTTP_PID" ]] && kill -0 "$REPO_HTTP_PID" 2>/dev/null; then
    kill "$REPO_HTTP_PID" 2>/dev/null || true
    wait "$REPO_HTTP_PID" 2>/dev/null || true
  fi
  if [[ -n "$NBD_DEV" ]]; then
    sudo umount "$WORK/root" 2>/dev/null || true
    sudo qemu-nbd --disconnect "$NBD_DEV" 2>/dev/null || true
  fi
}
trap cleanup EXIT
KS_FILE="$WORK/install-disk.ks"
if [[ -n "$PRODARIC_LOCAL_REPO" ]]; then
  if [[ ! -d "$PRODARIC_LOCAL_REPO" ]]; then
    echo "PRODARIC_LOCAL_REPO no existe: $PRODARIC_LOCAL_REPO" >&2
    exit 1
  fi
  python3 -m http.server "$PRODARIC_HTTP_PORT" --directory "$PRODARIC_LOCAL_REPO" --bind 0.0.0.0 &
  REPO_HTTP_PID=$!
  sed "s|https://prodaric.github.io/prodaric-packages/45/\$basearch/|http://10.0.2.2:${PRODARIC_HTTP_PORT}/|g" \
    "$KS_SRC" > "$KS_FILE"
  echo "Usando repo local prodaric en http://10.0.2.2:${PRODARIC_HTTP_PORT}/"
else
  cp -a "$KS_SRC" "$KS_FILE"
fi
ksvalidator "$KS_FILE"
MNT="$(mktemp -d)"
cleanup_mnt() { sudo umount "$MNT" 2>/dev/null || true; rmdir "$MNT" 2>/dev/null || true; }
sudo mount -o loop,ro "$BOOT_ISO" "$MNT"
cp -a "$MNT/images/pxeboot/vmlinuz" "$WORK/vmlinuz"
cp -a "$MNT/images/pxeboot/initrd.img" "$WORK/initrd.img"
LABEL="$(blkid -o value -s LABEL "$BOOT_ISO" 2>/dev/null || true)"
if [[ -z "$LABEL" ]]; then
  LABEL="$(isoinfo -d -i "$BOOT_ISO" 2>/dev/null | sed -n 's/^Volume id: //p' | head -1)"
fi
cleanup_mnt
if [[ -z "$LABEL" ]]; then
  echo "No se pudo leer la etiqueta del netinst" >&2
  exit 1
fi
qemu-img create -f qcow2 "$QCOW" "${DISK_GB}G"
python3 -m http.server "$HTTP_PORT" --directory "$WORK" --bind 127.0.0.1 &
KS_HTTP_PID=$!
APPEND="inst.ks=http://10.0.2.2:${HTTP_PORT}/install-disk.ks inst.stage2=hd:LABEL=${LABEL} inst.text inst.cmdline console=ttyS0,115200n8"
LOG="$COMPOSE_DIR/qemu-install.log"
echo "Arranque qemu (netinst) → $QCOW (log: $LOG)"
set +e
qemu-system-x86_64 \
  -name prodaric-install \
  -machine q35,accel=kvm:tcg \
  -cpu host \
  -m "$RAM_MB" \
  -smp "$CPUS" \
  -display none \
  -serial file:"$LOG" \
  -no-reboot \
  -boot d \
  -cdrom "$BOOT_ISO" \
  -drive file="$QCOW",if=virtio,format=qcow2,cache=writeback \
  -netdev user,id=net0 \
  -device virtio-net-pci,netdev=net0 \
  -kernel "$WORK/vmlinuz" \
  -initrd "$WORK/initrd.img" \
  -append "$APPEND"
QEMU_RC=$?
set -e
if [[ "$QEMU_RC" -ne 0 ]]; then
  echo "qemu salió con código $QEMU_RC. Ver $LOG" >&2
  exit "$QEMU_RC"
fi
sudo modprobe nbd max_part=8
NBD_DEV=""
for cand in /dev/nbd0 /dev/nbd1 /dev/nbd2 /dev/nbd3; do
  if sudo qemu-nbd --connect="$cand" "$QCOW" 2>/dev/null; then
    NBD_DEV="$cand"
    break
  fi
done
if [[ -z "$NBD_DEV" ]]; then
  echo "No se pudo conectar qemu-nbd al qcow2" >&2
  exit 1
fi
sudo partprobe "$NBD_DEV" 2>/dev/null || true
udevadm settle --timeout=30 2>/dev/null || true
sleep 2
ROOT_PART=""
for part in "${NBD_DEV}p3" "${NBD_DEV}p2" "${NBD_DEV}p1" "${NBD_DEV}p4"; do
  if [[ -b "$part" ]] && sudo blkid -o value -s TYPE "$part" 2>/dev/null | grep -qE 'ext4|xfs|btrfs'; then
    ROOT_PART="$part"
    break
  fi
done
if [[ -z "$ROOT_PART" ]]; then
  echo "No se encontró partición root en $QCOW" >&2
  lsblk "$NBD_DEV" || true
  tail -n 80 "$LOG" || true
  exit 1
fi
mkdir -p "$WORK/root"
sudo mount -o ro "$ROOT_PART" "$WORK/root"
OS="$WORK/root/usr/lib/os-release"
grep -E '^(NAME|ID|VARIANT)=' "$OS"
grep -q "^NAME=\"$EXPECT_NAME\"" "$OS"
grep -q "^ID=$EXPECT_ID" "$OS"
test -f "$WORK/root/etc/yum.repos.d/prodaric.repo"
RPM_ARGS=(--root "$WORK/root")
if [[ -d "$WORK/root/usr/lib/sysimage/rpm" ]]; then
  RPM_ARGS=(--root "$WORK/root" --dbpath /usr/lib/sysimage/rpm)
fi
rpm "${RPM_ARGS[@]}" -q prodaric-release prodaric-repos prodaric-logos
if rpm "${RPM_ARGS[@]}" -q fedora-logos >/dev/null 2>&1; then
  echo "fedora-logos no debe estar instalado" >&2
  exit 1
fi
test -x "$WORK/root/usr/bin/git"
test -x "$WORK/root/usr/bin/podman"
echo "Instalación qcow2 OK: $QCOW"
