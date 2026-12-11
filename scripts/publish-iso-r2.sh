#!/usr/bin/env bash
# Publica ISO + SHA256SUMS en download.coderic.org (R2 coderic-download).
# Copia operativa del script canónico: meta-repo infra/download/publish-iso.sh
set -euo pipefail

DISTRO=""
EDITION="Workstation"
RELEASE="45"
LABEL=""
ISO_PATH=""
SUMS_PATH=""
UPDATE_LATEST=0
DRY_RUN=0

usage() {
  cat <<'EOF'
Uso: publish-iso.sh --distro coderic|prodaric --label <etiqueta> --iso <ruta.iso> [opciones]

Obligatorios:
  --distro     coderic | prodaric
               (prefijo en download.coderic.org; no confundir con ID=codericos/prodaricos de os-release)
  --label      etiqueta de la imagen (p. ej. Workstation)
  --iso        ruta al archivo .iso

Opcionales:
  --edition    edición (default: Workstation)
  --release    versión mayor (default: 45)
  --sums       ruta a SHA256SUMS (si falta, se genera desde la ISO)
  --latest     también publica bajo .../latest/
  --dry-run    muestra claves y comandos sin subir
  -h, --help   esta ayuda

Variables de entorno (o config.env junto a este script):
  CLOUDFLARE_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY
  R2_BUCKET (default: coderic-download)
  R2_ENDPOINT (default: https://$CLOUDFLARE_ACCOUNT_ID.r2.cloudflarestorage.com)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --distro) DISTRO="${2:-}"; shift 2 ;;
    --edition) EDITION="${2:-}"; shift 2 ;;
    --release) RELEASE="${2:-}"; shift 2 ;;
    --label) LABEL="${2:-}"; shift 2 ;;
    --iso) ISO_PATH="${2:-}"; shift 2 ;;
    --sums) SUMS_PATH="${2:-}"; shift 2 ;;
    --latest) UPDATE_LATEST=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -z "$DISTRO" || -z "$LABEL" || -z "$ISO_PATH" ]]; then
  echo "Faltan --distro, --label o --iso." >&2
  usage >&2
  exit 2
fi
case "$DISTRO" in
  coderic|prodaric) ;;
  *) echo "--distro debe ser coderic o prodaric." >&2; exit 2 ;;
esac
if [[ ! -f "$ISO_PATH" ]]; then
  echo "No existe la ISO: $ISO_PATH" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
load_env_file() {
  local file="$1"
  if [[ -f "$file" ]]; then
    # shellcheck disable=SC1090
    set -a
    source "$file"
    set +a
  fi
}
load_env_file "$SCRIPT_DIR/config.env"
if [[ -n "${CODERIC_META_ROOT:-}" ]]; then
  load_env_file "$CODERIC_META_ROOT/infra/download/config.env"
fi
# Desde un metaproyecto de distro dentro del meta-repo: ../../infra/download/config.env
load_env_file "$SCRIPT_DIR/../../infra/download/config.env"

BUCKET="${R2_BUCKET:-coderic-download}"
ACCOUNT_ID="${CLOUDFLARE_ACCOUNT_ID:-}"
ACCESS_KEY="${R2_ACCESS_KEY_ID:-}"
SECRET_KEY="${R2_SECRET_ACCESS_KEY:-}"
ENDPOINT="${R2_ENDPOINT:-}"

if [[ -z "$ENDPOINT" && -n "$ACCOUNT_ID" ]]; then
  ENDPOINT="https://${ACCOUNT_ID}.r2.cloudflarestorage.com"
fi
if [[ -z "$ACCOUNT_ID" || -z "$ACCESS_KEY" || -z "$SECRET_KEY" || -z "$ENDPOINT" ]]; then
  echo "Defina CLOUDFLARE_ACCOUNT_ID, R2_ACCESS_KEY_ID y R2_SECRET_ACCESS_KEY." >&2
  exit 1
fi
if ! command -v aws >/dev/null 2>&1; then
  echo "Se necesita aws CLI (S3-compatible) para multipart de ISO grandes." >&2
  exit 1
fi

ISO_NAME="$(basename "$ISO_PATH")"
PREFIX="${DISTRO}/${RELEASE}/${EDITION}/${LABEL}"
LATEST_PREFIX="${DISTRO}/${RELEASE}/${EDITION}/latest"
TMP_SUMS=""
cleanup() {
  if [[ -n "$TMP_SUMS" && -f "$TMP_SUMS" ]]; then
    rm -f "$TMP_SUMS"
  fi
}
trap cleanup EXIT

if [[ -z "$SUMS_PATH" ]]; then
  TMP_SUMS="$(mktemp)"
  SUMS_PATH="$TMP_SUMS"
  (
    cd "$(dirname "$ISO_PATH")"
    sha256sum "$(basename "$ISO_PATH")"
  ) >"$SUMS_PATH"
elif [[ ! -f "$SUMS_PATH" ]]; then
  echo "No existe SHA256SUMS: $SUMS_PATH" >&2
  exit 1
fi

put_object() {
  local local_path="$1"
  local key="$2"
  local content_type="$3"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] s3://$BUCKET/$key  ($local_path, $content_type)"
    return 0
  fi
  AWS_ACCESS_KEY_ID="$ACCESS_KEY" \
  AWS_SECRET_ACCESS_KEY="$SECRET_KEY" \
  aws s3 cp "$local_path" "s3://${BUCKET}/${key}" \
    --endpoint-url "$ENDPOINT" \
    --content-type "$content_type" \
    --only-show-errors
  echo "OK https://download.coderic.org/${key}"
}

put_object "$ISO_PATH" "${PREFIX}/${ISO_NAME}" "application/x-cd-image"
put_object "$SUMS_PATH" "${PREFIX}/SHA256SUMS" "text/plain; charset=utf-8"

if [[ "$UPDATE_LATEST" -eq 1 ]]; then
  put_object "$ISO_PATH" "${LATEST_PREFIX}/${ISO_NAME}" "application/x-cd-image"
  put_object "$SUMS_PATH" "${LATEST_PREFIX}/SHA256SUMS" "text/plain; charset=utf-8"
fi
