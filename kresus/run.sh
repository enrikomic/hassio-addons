#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=/dev/null
source /usr/lib/bashio/bashio.sh

OPTIONS=/data/options.json

# ── Read addon options ────────────────────────────────────────────────────────
SALT=$(jq -r '.salt // ""' "${OPTIONS}")
LOG_LEVEL=$(jq -r '.log_level // "info"' "${OPTIONS}")
URL_PREFIX=$(jq -r '.url_prefix // ""' "${OPTIONS}")

DB_TYPE=$(jq -r '.db_type // "sqlite"' "${OPTIONS}")
DB_HOST=$(jq -r '.db_host // ""' "${OPTIONS}")
DB_PORT=$(jq -r '.db_port // 5432' "${OPTIONS}")
DB_NAME=$(jq -r '.db_name // "kresus"' "${OPTIONS}")
DB_USER=$(jq -r '.db_username // ""' "${OPTIONS}")
DB_PASS=$(jq -r '.db_password // ""' "${OPTIONS}")

SMTP_HOST=$(jq -r '.smtp_host // ""' "${OPTIONS}")
SMTP_PORT=$(jq -r '.smtp_port // 587' "${OPTIONS}")
SMTP_FROM=$(jq -r '.smtp_from // ""' "${OPTIONS}")
SMTP_USER=$(jq -r '.smtp_user // ""' "${OPTIONS}")
SMTP_PASS=$(jq -r '.smtp_password // ""' "${OPTIONS}")
SMTP_FORCE_TLS=$(jq -r '.smtp_force_tls // false' "${OPTIONS}")

# ── Validate required options ─────────────────────────────────────────────────
if [ -z "${SALT}" ] || [ "${#SALT}" -lt 16 ]; then
    bashio::log.fatal "'salt' must be set to a random string of at least 16 characters."
    exit 1
fi

if [ "${DB_TYPE}" = "postgres" ]; then
    if [ -z "${DB_HOST}" ] || [ -z "${DB_USER}" ] || [ -z "${DB_PASS}" ]; then
        bashio::log.fatal "PostgreSQL requires 'db_host', 'db_username', and 'db_password' to be set."
        exit 1
    fi
fi

# ── Prepare data directories ──────────────────────────────────────────────────
mkdir -p /data/kresus

# ── Generate config.ini ───────────────────────────────────────────────────────
CONFIG_FILE=/data/config.ini

{
    echo "[kresus]"
    echo "datadir = /data/kresus"
    echo "port = 9876"
    echo "host = 0.0.0.0"
    echo "python_exec = python3"
    echo "salt = ${SALT}"
    [ -n "${URL_PREFIX}" ] && echo "url_prefix = ${URL_PREFIX}"
    echo ""
    echo "[woob]"
    echo "srcdir ="
    echo ""
    echo "[email]"
    if [ -n "${SMTP_HOST}" ]; then
        echo "transport = smtp"
        echo "host = ${SMTP_HOST}"
        echo "port = ${SMTP_PORT}"
        echo "from = ${SMTP_FROM}"
        echo "user = ${SMTP_USER}"
        echo "password = ${SMTP_PASS}"
        echo "force_tls = ${SMTP_FORCE_TLS}"
    else
        echo "transport ="
    fi
    echo ""
    echo "[logs]"
    echo "log_file ="
    echo ""
    echo "[db]"
    echo "type = ${DB_TYPE}"
    echo "log = error"
    if [ "${DB_TYPE}" = "sqlite" ]; then
        echo "sqlite_path = /data/kresus/db.sqlite"
    else
        echo "host = ${DB_HOST}"
        echo "port = ${DB_PORT}"
        echo "username = ${DB_USER}"
        echo "password = ${DB_PASS}"
        echo "name = ${DB_NAME}"
    fi
} > "${CONFIG_FILE}"

bashio::log.info "Configuration written to ${CONFIG_FILE}"
bashio::log.info "Starting Kresus (log level: ${LOG_LEVEL})..."

exec kresus \
    --config "${CONFIG_FILE}" \
    --log-level "${LOG_LEVEL}"
