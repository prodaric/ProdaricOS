#!/usr/bin/env bash
set -euo pipefail
PORT="$(ss -ltn | awk '/127\.0\.0\.1:590[0-9]/ {print $4}' | sed 's/.*://' | head -1)"
if [[ -z "${PORT:-}" ]]; then
  echo "No hay VNC de qemu escuchando en 127.0.0.1:590x" >&2
  exit 1
fi
URI="vnc://127.0.0.1:${PORT}"
echo "Abriendo $URI"
exec remote-viewer --title="Compose qemu (${URI})" "$URI"
