#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
VENV_DIR="${REPO_ROOT}/.venv"

if [[ -f "${REPO_ROOT}/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${REPO_ROOT}/.env"
  set +a
elif [[ -f "${REPO_ROOT}/deepface/api/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${REPO_ROOT}/deepface/api/.env"
  set +a
fi

HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-4063}"
WORKERS="${WORKERS:-1}"
TIMEOUT="${TIMEOUT:-3600}"

export PYTHONDONTWRITEBYTECODE=1
export PYTHONUNBUFFERED=1

mkdir -p "${REPO_ROOT}/data"
cd "${REPO_ROOT}"
exec "${VENV_DIR}/bin/gunicorn" \
  --workers="${WORKERS}" \
  --timeout="${TIMEOUT}" \
  --bind="${HOST}:${PORT}" \
  --access-logfile=- \
  "deepface.api.src.app:create_app()"
